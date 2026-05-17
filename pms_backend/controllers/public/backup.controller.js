// backend/controllers/backup.controller.js
const { getBackupStatus, toggleCloudBackup } = require("../../utils/backupTracker");
const { spawn } = require("child_process");
const fs = require("fs");
const fsp = require("fs").promises;
const path = require("path");
const loadConfig = require("../../utils/decryptConfig");
const { processBackup } = require("../../modules/backupService");
const { decryptAndUnzip } = require("../../utils/decrypt");

const pgDumpPath = "C:\\Program Files\\PostgreSQL\\18\\bin\\pg_dump.exe";
const psqlPath = "C:\\Program Files\\PostgreSQL\\18\\bin\\psql.exe";
const isCompiled = typeof process.pkg !== "undefined";
const baseDir = isCompiled ? path.dirname(process.execPath) : path.join(__dirname, "..", "..");

exports.getBackupStatusAlert = (req, res) => {
    try {
        // 1. Grab the outlet ID from the verified JWT token
        const outletCode = req.outlet_code;

        // 2. Fetch the specific status for this store
        const status = getBackupStatus(outletCode);
        let alertType = "NONE";

        // 3. Process the business logic for alerts
        if (!status.isCloudEnabled) {
            alertType = "ENABLE_PROMPT";
        } else {
            const now = new Date().getTime();
            // Check if 24 hours (86,400,000 ms) have passed
            if (!status.lastSyncTime || (now - status.lastSyncTime) > 86400000) {
                alertType = "SYNC_FAILED";
            }
        }

        // 4. Send the standard JSON response
        return res.status(200).json({
            success: true,
            alert: alertType
        });

    } catch (err) {
        console.error("Backup Status Controller Error:", err);
        return res.status(500).json({
            success: false,
            error: "Internal server error while checking backup status."
        });
    }
};

exports.toggleBackup = (req, res) => {
    try {
        const outletCode = req.outlet_code;
        const { enabled } = req.body;


        toggleCloudBackup(outletCode, enabled);

        return res.status(200).json({
            success: true,
            message: enabled ? "Cloud backup enabled" : "Cloud backup disabled"
        });

    } catch (err) {
        console.error("Toggle Backup Error:", err);
        return res.status(500).json({ success: false, error: err.message });
    }
};

exports.takeManualBackup = async (req, res) => {
    try {
        const config = loadConfig();
        const encPath = await processBackup(config.db_database);
        const fileName = path.basename(encPath);
        const bytes = await fsp.readFile(encPath);
        const base64 = bytes.toString("base64");

        return res.json({
            success: true,
            message: "Backup created",
            data: { fileName, base64 }
        });
    } catch (err) {
        return res.status(500).json({ success: false, error: err.message });
    }
};

exports.restoreManualBackup = async (req, res) => {
    try {
        const { fileName, base64 } = req.body || {};
        if (!fileName || !base64) {
            return res.status(400).json({
                success: false,
                message: "fileName and base64 are required"
            });
        }

        const safeName = path.basename(String(fileName));
        const lowerName = safeName.toLowerCase();
        if (!lowerName.endsWith(".sql") && !lowerName.endsWith(".enc")) {
            return res.status(400).json({
                success: false,
                message: "Only .enc or .sql backup file is supported"
            });
        }

        const config = loadConfig();
        const restoreDir = path.join(baseDir, "backups", "manual-restore");
        await fsp.mkdir(restoreDir, { recursive: true });
        const inputPath = path.join(restoreDir, `${Date.now()}_${safeName}`);
        await fsp.writeFile(inputPath, Buffer.from(base64, "base64"));

        let sqlPath = inputPath;
        let tempZipPath = null;
        if (lowerName.endsWith(".enc")) {
            tempZipPath = path.join(restoreDir, `${Date.now()}_restore.zip`);
            sqlPath = await decryptAndUnzip(inputPath, tempZipPath, restoreDir);
        }

        await new Promise((resolve, reject) => {
            const env = { ...process.env, PGPASSWORD: config.db_password };
            const args = ["-U", config.db_user, "-d", config.db_database, "-f", sqlPath];
            const restore = spawn(psqlPath, args, { env });
            let errText = "";
            restore.stderr.on("data", (d) => { errText += d.toString(); });
            restore.on("error", reject);
            restore.on("close", (code) => {
                if (code === 0) resolve();
                else reject(new Error(errText || `psql failed with code ${code}`));
            });
        });

        try {
            if (fs.existsSync(inputPath)) await fsp.unlink(inputPath);
            if (sqlPath !== inputPath && fs.existsSync(sqlPath)) await fsp.unlink(sqlPath);
            if (tempZipPath && fs.existsSync(tempZipPath)) await fsp.unlink(tempZipPath);
        } catch (_) { }

        return res.json({
            success: true,
            message: "Backup restored successfully"
        });
    } catch (err) {
        return res.status(500).json({ success: false, error: err.message });
    }
};
