const express = require('express');
const cors = require('cors');
const path = require('path');
const fs = require('fs');
const http = require('http');
const { apiLimiter } = require('./middlewares/rateLimit.middleware');
const app = express();
const loadConfig = require("./utils/decryptConfig");
require('pg');
const waitForPostgres = require('./utils/waitForPostgres');
const { Sequelize } = require('sequelize');
const propertyDb = require('./db/models');

const { getBackupStatus } = require("./utils/backupTracker");
const { startBackupJob } = require("./jobs/backupJob");
// body limits
app.use(express.json({ limit: '10mb' }));
app.use(express.urlencoded({ extended: true, limit: '10mb' }));
const dbMiddleware = require('./middlewares/db.middleware');
const ensureDatabase = require("./utils/ensureDatabase");
const runMigrations = require('./utils/migrationRunner');
const rootDir = process.pkg ? path.dirname(process.execPath) : process.cwd();
const isLocalInstalledServer = process.env.WEBLINE_LOCAL_SERVER === '1';
const serverPortFile = path.join(rootDir, 'server_port.txt');


const CLIENT_FILE = path.join(rootDir, "client.json");

require('dotenv').config({
    path: require('path').join(rootDir, '.env')
});
// cors (local + optional online)
// app.use(cors({
//     origin: ['http://localhost', 'http://127.0.0.1'],
//     credentials: true
// }));

app.use(cors({
    origin: function (origin, callback) {
        // Allow requests with no origin (like mobile apps or curl requests)
        if (!origin) return callback(null, true);
        callback(null, true);
    },
    credentials: true
}));

// health
app.get('/health', async (req, res) => {
    try {

        const licensePath = path.join(rootDir, 'license.key');
        if (!fs.existsSync(licensePath)) {
            return res.json({ success: false, action: 'LICENSE_ERROR', message: "License key is missing." });
        }
        try {
            const license = JSON.parse(fs.readFileSync(licensePath, 'utf8'));
            if (new Date() > new Date(license.valid_till)) {
                return res.json({ success: false, action: 'LICENSE_ERROR', message: "License has expired." });
            }
        } catch (e) {
            return res.json({ success: false, action: 'LICENSE_ERROR', message: "License file is corrupted." });
        }


        const configPath = path.join(rootDir, 'config.enc');
        const sysConfigPath = path.join(rootDir, 'sysConfig.enc');

        if (!fs.existsSync(configPath)) {
            return res.json({ success: false, action: 'RECOVER_CONFIG', message: "Configuration missing." });
        }

        try {
            const config = loadConfig();
            const testDb = new Sequelize(config.db_database, config.db_user, config.db_password, {
                host: config.db_host || "127.0.0.1",
                port: Number(config.db_port || 5432),
                dialect: "postgres",
                logging: false
            });

            await testDb.authenticate();
            //  console.log(`PostgreSQL ready on ${db_host}:${db_port}`);
            await testDb.close();
        } catch (dbError) {
            console.log(dbError)
            return res.json({ success: false, action: 'FULL_RECOVERY', message: "Database connection failed." });
        }

        if (!fs.existsSync(sysConfigPath)) {
            return res.json({ success: false, action: 'AUTO_REINSTALL', message: "System files missing." });
        }


        res.json({ success: true, action: 'OK', status: 'RUNNING', time: new Date() });

    } catch (error) {
        res.status(500).json({ success: false, action: 'ERROR', message: "Fatal health check error." });
    }
});

app.use(dbMiddleware);
app.use('/api', apiLimiter);

// license boot check
const licensePath = path.join(rootDir, 'license.key');
let license = { allowed_mode: 'OFFLINE' }; // Fallback dummy license to keep server alive

if (!fs.existsSync(licensePath)) {
    console.error('⚠️ [SYSTEM] LICENSE FILE MISSING. Booting in limited Recovery Mode.');
} else {
    try {
        const parsedLicense = JSON.parse(fs.readFileSync(licensePath, 'utf8'));
        if (new Date() > new Date(parsedLicense.valid_till)) {
            console.error('⚠️ [SYSTEM] LICENSE EXPIRED. Booting in limited Recovery Mode.');
        } else {
            license = parsedLicense;
        }
    } catch (e) {
        console.error('⚠️ [SYSTEM] INVALID LICENSE FILE FORMAT. Booting in limited Recovery Mode.');
    }
}

(async () => {
    try {
        const configPath = path.join(rootDir, 'config.enc');

        if (!fs.existsSync(configPath)) {
            console.log('⚠️ [SYSTEM] config.enc is missing. Skipping database boot.');
            console.log('🛡️ [SYSTEM] Server entering Recovery Mode.');
            return;
        }

        const config = loadConfig();
        console.log('✅ Database connected');
        await waitForPostgres(config);
        console.log('✅ Database connected');
        await ensureDatabase(config);
        console.log('✅ Database connected');
        await propertyDb.authenticate();

        console.log('✅ Database connected');
        await propertyDb.sync({ alter: false });
        console.log('✅ Models synced');

        await runMigrations(propertyDb);
        console.log('✅ Database migrations complete');
        await initializeAllBackups();
    } catch (err) {
        console.error('❌ Database connection failed', err);
        process.exit(1);
    }
})();

// routes

app.use('/api/auth', require('./routes/auth.routes'));
app.use('/api/public', require('./routes/public.routes'));
app.use('/api/inventory', require('./routes/inventory.routes'));
app.use('/api/hrms', require('./routes/hrms.routes'));
app.use('/api/purchase-orders', require('./routes/purchase.routes'));
app.use('/api/receiving', require('./routes/receiving.routes'));
app.use('/api/suppliers', require('./routes/supplier.routes'));
app.use('/api/users', require('./routes/user.routes'));
app.use('/api/reports', require('./routes/reports.routes'));
app.use('/api/audit', require('./routes/audit.routes'));
app.use('/api/notifications', require('./routes/notification.routes'));

// not found
app.use((req, res) => {
    res.status(404).json({ success: false, message: 'API not found' });
});

// error
app.use((err, req, res, next) => {
    console.error(err);
    res.status(500).json({ success: false, message: 'Server error' });
});

// Helper: automatically persist active port to server_config.json so frontend connects seamlessly
function updateServerConfigPort(assignedPort) {
    if (!isLocalInstalledServer) return;

    try {
        const configPath = path.join(rootDir, 'server_config.json');
        let configData = {};
        if (fs.existsSync(configPath)) {
            try {
                configData = JSON.parse(fs.readFileSync(configPath, 'utf8'));
            } catch (e) {
                configData = {};
            }
        }
        const newBaseUrl = `http://127.0.0.1:${assignedPort}`;
        if (configData.baseUrl === newBaseUrl) {
            return;
        }
        configData.baseUrl = newBaseUrl;
        fs.writeFileSync(configPath, JSON.stringify(configData, null, 2), 'utf8');
        console.log(`✅ [SYSTEM] server_config.json updated to: ${configData.baseUrl}`);
    } catch (err) {
        console.error('⚠️ [SYSTEM] Could not update server_config.json:', err.message);
    }
}

function readSavedServerPort() {
    if (!isLocalInstalledServer || !fs.existsSync(serverPortFile)) return null;
    try {
        const value = fs.readFileSync(serverPortFile, 'utf8').trim();
        if (!/^\d{1,5}$/.test(value)) return null;
        const port = Number(value);
        return port >= 1 && port <= 65535 ? port : null;
    } catch (err) {
        console.error('⚠️ [SYSTEM] Could not read server_port.txt:', err.message);
        return null;
    }
}

function saveServerPort(assignedPort) {
    if (!isLocalInstalledServer) return;
    try {
        fs.writeFileSync(serverPortFile, `${assignedPort}\n`, 'utf8');
        console.log(`✅ [SYSTEM] Local backend port saved to server_port.txt: ${assignedPort}`);
    } catch (err) {
        console.error('⚠️ [SYSTEM] Could not save server_port.txt:', err.message);
    }
}

// Server port auto-detection & collision fallback
const configuredPort = parseInt(process.env.PORT, 10);
const DEFAULT_PORT = (configuredPort >= 1 && configuredPort <= 65535)
    ? configuredPort
    : (readSavedServerPort() || 3000);
const HOST = license.allowed_mode === 'ONLINE' ? '0.0.0.0' : '0.0.0.0';

function startListening(portToTry, maxPort) {
    const serverInstance = http.createServer(app);

    serverInstance.on('error', (err) => {
        if (err.code === 'EADDRINUSE') {
            console.warn(`⚠️ [PORT CONFLICT] Port ${portToTry} is already in use by another program.`);
            if (portToTry < maxPort) {
                console.log(`🔄 Attempting next port ${portToTry + 1}...`);
                startListening(portToTry + 1, maxPort);
            } else {
                console.error(`❌ [PORT CONFLICT] All ports from ${DEFAULT_PORT} to ${maxPort} are in use.`);
                process.exit(1);
            }
        } else {
            console.error('❌ Server startup error:', err);
            process.exit(1);
        }
    });

    serverInstance.listen(portToTry, HOST, () => {
        console.log(`🚀 PMS API running on http://${HOST}:${portToTry}`);
        saveServerPort(portToTry);
        updateServerConfigPort(portToTry);
    });
}

startListening(DEFAULT_PORT, DEFAULT_PORT + 20);

function initializeAllBackups() {
    console.log("🔄 Initializing background backups for all registered outlets...");

    if (!fs.existsSync(CLIENT_FILE)) {
        console.log("⚠️ Client file not found. Bypassing backup initialization.");
        return;
    }

    const config = loadConfig();

    try {
        const fileData = fs.readFileSync(CLIENT_FILE, "utf8");
        let clients = JSON.parse(fileData);

        if (!Array.isArray(clients)) {
            clients = [clients];
        }

        if (clients.length === 0) {
            console.log("⚠️ No outlets found in client file. Bypassing backups.");
            return;
        }

        clients.forEach(client => {
            if (client && client.outlet_code) {
                const status = getBackupStatus(client.outlet_code);

                console.log(`▶️ Scheduling backups for outlet: [${client.outlet_code}] | Cloud Sync: ${status.isCloudEnabled ? 'ON' : 'OFF'}`);

                startBackupJob(client, config);
            }
        });

    } catch (error) {
        console.error(`❌ Failed to initialize backups: ${error.message}`);
    }
}
