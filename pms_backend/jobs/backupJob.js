const cron = require("node-cron");
const fs = require("fs");
const path = require("path");
const { processBackup } = require("../modules/backupService");
const { uploadBackupViaScript, cleanOldBackups } = require("../modules/driveService");
const { retry } = require("../utils/retry");
const { getBackupStatus, updateSyncSuccess } = require("../utils/backupTracker");
// ✅ Define a strict, permanent backup directory inside your app folder
// This forces the folder to be "backend/backups" no matter how the app is launched.
const isCompiled = typeof process.pkg !== 'undefined';
const baseDir = isCompiled ? path.dirname(process.execPath) : path.join(__dirname, '..');
const BACKUP_DIR = path.join(baseDir, 'backups');
function getReadableTimestamp() {
    const now = new Date();

    return now.getFullYear() + '-' +
        String(now.getMonth() + 1).padStart(2, '0') + '-' +
        String(now.getDate()).padStart(2, '0') + '_' +
        String(now.getHours()).padStart(2, '0') + '-' +
        String(now.getMinutes()).padStart(2, '0') + '-' +
        String(now.getSeconds()).padStart(2, '0');
}

function cleanOldLocalBackups(dir, maxKeep = 5) {
    if (!fs.existsSync(dir)) return;

    const files = fs.readdirSync(dir)
        .filter(f => f.startsWith('backup_') && f.endsWith('.enc'))
        .map(f => ({
            path: path.join(dir, f),
            time: fs.statSync(path.join(dir, f)).mtime.getTime()
        }))
        .sort((a, b) => b.time - a.time); // Newest first

    if (files.length > maxKeep) {
        const filesToDelete = files.slice(maxKeep);
        for (const f of filesToDelete) {
            fs.unlinkSync(f.path);
        }
        console.log(`🧹 Cleaned ${filesToDelete.length} old local backups. Local retention is 5.`);
    }
}

async function startBackupJob(client, config) {
    console.log("⏱️ Backup scheduler initialized. Running hourly.");

    // ✅ Ensure the backups folder actually exists before we start!
    if (!fs.existsSync(BACKUP_DIR)) {
        fs.mkdirSync(BACKUP_DIR, { recursive: true });
        console.log(`📁 Created dedicated backup folder at: ${BACKUP_DIR}`);
    }

    cron.schedule("0 * * * *", async () => {
        try {
            console.log("🚀 Hourly backup job started...");

            const tempFile = await retry(() => processBackup(config.db_database));

            if (!tempFile || !fs.existsSync(tempFile)) {
                throw new Error(`Backup file missing: ${tempFile}`);
            }

            const stats = fs.statSync(tempFile);
            const fileSizeMB = (stats.size / 1024 / 1024).toFixed(2);
            console.log(`📦 Backup created! File size: ${fileSizeMB} MB`);

            if (stats.size === 0) throw new Error("Backup file is 0 bytes!");
            if (fileSizeMB > 35) console.log("⚠️ WARNING: File is very large.");

            // 1. Rename and securely move the file into our dedicated BACKUP_DIR
            const fileName = `backup_${getReadableTimestamp()}.enc`;
            const finalFilePath = path.join(BACKUP_DIR, fileName);

            // Move it from the temp location into the app's backup folder
            fs.renameSync(tempFile, finalFilePath);
            const currentOutlet = client.outlet_code; // Adjust this if your config uses 'outlet_id' instead

            // Pass the specific outlet to the tracker
            const status = getBackupStatus(currentOutlet);

            if (status.isCloudEnabled) {
                console.log(`☁️ Cloud Sync is ON for ${currentOutlet}. Uploading...`);
                await uploadBackupViaScript(finalFilePath, fileName, client.folderId);
                await cleanOldBackups(client.folderId);

                // Mark success for THIS specific outlet!
                updateSyncSuccess(currentOutlet);
                console.log("☁️ Cloud upload complete.");
            } else {
                console.log(`🚫 Cloud Sync is OFF for ${currentOutlet}.`);
            }

            // 4. Local Cleanup inside the dedicated folder (Keep 5)
            cleanOldLocalBackups(BACKUP_DIR, 5);

            console.log("✅ Hourly backup job completed successfully.");

        } catch (err) {
            console.log("❌ Backup FAILED: " + err.message);
        }
    });
}

module.exports = { startBackupJob };