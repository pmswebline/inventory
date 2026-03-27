const express = require('express');
const cors = require('cors');
const path = require('path');
const fs = require('fs');
const { apiLimiter } = require('./middlewares/rateLimit.middleware');
const app = express();
const loadConfig = require("./utils/decryptConfig");

const waitForPostgres = require('./utils/waitForPostgres');

const propertyDb = require('./db/models');


// body limits
app.use(express.json({ limit: '10mb' }));
app.use(express.urlencoded({ extended: true, limit: '10mb' }));
const dbMiddleware = require('./middlewares/db.middleware');
const ensureDatabase = require("./utils/ensureDatabase");
const runMigrations = require('./utils/migrationRunner');


require('dotenv').config({
    path: require('path').join(process.cwd(), '.env')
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
app.get('/health', (req, res) => {
    res.json({ success: true, status: 'RUNNING', time: new Date() });
});

app.use(dbMiddleware);
app.use('/api', apiLimiter);

// license boot check
const licensePath = path.join(process.cwd(), 'license.key');
if (!fs.existsSync(licensePath)) {
    console.error('LICENSE FILE MISSING');
    process.exit(1);
}

let license;
try {
    license = JSON.parse(fs.readFileSync(licensePath, 'utf8'));
} catch (e) {
    console.error('INVALID LICENSE FILE FORMAT');
    process.exit(1);
}


if (new Date() > new Date(license.valid_till)) {
    console.error('LICENSE EXPIRED');
    process.exit(1);
}

(async () => {
    try {
        const config = loadConfig();
        await waitForPostgres(config);

        await ensureDatabase(config);
        await propertyDb.authenticate();
        console.log('✅ Database connected');
        await runMigrations(propertyDb);

        console.log('✅ Database migrations complete');
        await propertyDb.sync({ alter: false });
        console.log('✅ Models synced');

    } catch (err) {
        console.error('❌ Database connection failed', err);
        process.exit(1);
    }
})();


// routes

app.use('/api/auth', require('./routes/auth.routes'));
app.use('/api/public', require('./routes/public.routes'));
app.use('/api/inventory', require('./routes/inventory.routes'));
app.use('/api/purchase-orders', require('./routes/purchase.routes'));
app.use('/api/receiving', require('./routes/receiving.routes'));
app.use('/api/suppliers', require('./routes/supplier.routes'));
app.use('/api/users', require('./routes/user.routes'));
app.use('/api/reports', require('./routes/reports.routes'));
app.use('/api/notifications', require('./routes/notification.routes'));
// app.use('/api/audit', require('./routes/audit.routes'));

// not found
app.use((req, res) => {
    res.status(404).json({ success: false, message: 'API not found' });
});

// error
app.use((err, req, res, next) => {
    console.error(err);
    res.status(500).json({ success: false, message: 'Server error' });
});

// server
const PORT = process.env.PORT || 3000;
const HOST = license.allowed_mode === 'ONLINE' ? '0.0.0.0' : '0.0.0.0';

app.listen(PORT, HOST, () => {
    console.log(`PMS API running on http://${HOST}:${PORT}`);
});
