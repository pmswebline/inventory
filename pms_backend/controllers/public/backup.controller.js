// backend/controllers/backup.controller.js
const { getBackupStatus, updateSyncSuccess, toggleCloudBackup } = require("../../utils/backupTracker");
const { spawn } = require("child_process");
const fsp = require("fs").promises;
const path = require("path");
const loadConfig = require("../../utils/decryptConfig");
const { processBackup } = require("../../modules/backupService");
const { uploadBackupViaScript, cleanOldBackups } = require("../../modules/driveService");
const { decryptAndUnzip } = require("../../utils/decrypt");
const { findPgBinary } = require("../../utils/pgBinFinder");
const propertyDb = require("../../db/models");
const runMigrations = require("../../utils/migrationRunner");
const { sanitizeRestoreSql } = require("../../utils/sanitizeRestoreSql");

const psqlPath = findPgBinary("psql.exe");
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
            alert: alertType,
            lastSyncTime: status.lastSyncTime || null,
            isCloudEnabled: Boolean(status.isCloudEnabled)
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

exports.uploadBackupNow = async (req, res) => {
    try {
        if (String(req.user?.role || "").toUpperCase() !== "ADMIN") {
            return res.status(403).json({ success: false, message: "Only an admin can upload a cloud backup." });
        }

        const outletCode = req.outlet_code;
        const clientFile = path.join(baseDir, "client.json");
        let clients;
        try {
            clients = JSON.parse(await fsp.readFile(clientFile, "utf8"));
        } catch (error) {
            console.error("Cloud upload client.json read failed:", error.message);
            return res.status(409).json({
                success: false,
                message: "Client configuration is missing or invalid. Please log out and log in again, then retry the cloud upload."
            });
        }

        const clientList = Array.isArray(clients) ? clients : [clients];
        const client = clientList.find((entry) => entry?.outlet_code === outletCode);

        if (!client) {
            return res.status(409).json({
                success: false,
                message: "This outlet is missing from client.json. Please log out and log in again, then retry the cloud upload."
            });
        }

        if (!client.folderId) {
            return res.status(409).json({
                success: false,
                message: "This outlet has no cloud folder in client.json. Please log out and log in again, then retry the cloud upload."
            });
        }

        const config = loadConfig();
        const backupPath = await processBackup(config.db_database);
        const fileName = path.basename(backupPath);
        const stats = await fsp.stat(backupPath);
        if (!stats.size) throw new Error("The generated backup file is empty.");

        await uploadBackupViaScript(backupPath, fileName, client.folderId);
        await cleanOldBackups(client.folderId);

        const uploadedAt = Date.now();
        updateSyncSuccess(outletCode, uploadedAt);

        return res.json({
            success: true,
            message: "Cloud backup uploaded successfully.",
            uploadedAt,
            fileName
        });
    } catch (err) {
        console.error("Manual cloud backup upload failed:", err);
        return res.status(500).json({ success: false, error: err.message });
    }
};

exports.restoreManualBackup = async (req, res) => {
    let restoreDir;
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
        restoreDir = path.join(
            baseDir,
            "backups",
            `manual-restore-${Date.now()}-${Math.random().toString(36).slice(2, 8)}`
        );
        await fsp.mkdir(restoreDir, { recursive: true });
        const inputPath = path.join(restoreDir, safeName);
        await fsp.writeFile(inputPath, Buffer.from(base64, "base64"));

        let sqlPath = inputPath;
        if (lowerName.endsWith(".enc")) {
            const tempZipPath = path.join(restoreDir, "restore.zip");
            sqlPath = await decryptAndUnzip(inputPath, tempZipPath, restoreDir);
        }

        const sanitizedSqlPath = path.join(restoreDir, "backup.restore.sql");
        const sanitized = await sanitizeRestoreSql(sqlPath, sanitizedSqlPath);
        console.log(`[RESTORE] Removed ${sanitized.removedCommands} source ownership/ACL commands; guarded ${sanitized.guardedDropCommands} DROP statements, ${sanitized.guardedAlterDrops} ALTER TABLE drops, and ${sanitized.guardedAlterTables} ALTER TABLE statements.`);

        await new Promise((resolve, reject) => {
            const env = { ...process.env, PGPASSWORD: config.db_password };
            const args = [
                "-v", "ON_ERROR_STOP=1",
                "-h", config.db_host || "127.0.0.1",
                "-p", String(config.db_port || 5432),
                "-U", config.db_user,
                "-d", config.db_database,
                "-f", sanitizedSqlPath
            ];
            console.log(`[RESTORE] Applying ${safeName} to ${config.db_database} using ${psqlPath}`);
            const restore = spawn(psqlPath, args, { env });
            let errText = "";
            restore.stderr.on("data", (d) => { errText += d.toString(); });
            restore.on("error", reject);
            restore.on("close", (code) => {
                if (code === 0) resolve();
                else reject(new Error(errText.trim() || `psql restore failed with code ${code}`));
            });
        });

        console.log("[RESTORE] Checking restored schema and running pending migrations...");
        await propertyDb.authenticate();
        await propertyDb.sync({ alter: false });
        await runMigrations(propertyDb);
        console.log("[RESTORE] Database migrations complete.");

        return res.json({
            success: true,
            message: "Backup restored successfully"
        });
    } catch (err) {
        return res.status(500).json({ success: false, error: err.message });
    } finally {
        if (restoreDir) {
            try {
                await fsp.rm(restoreDir, { recursive: true, force: true });
            } catch (_) { }
        }
    }
};
