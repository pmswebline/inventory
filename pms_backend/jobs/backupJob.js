const cron = require("node-cron");
const fs = require("fs");
const path = require("path");
const { processBackup } = require("../modules/backupService");
const { uploadBackupViaScript, cleanOldBackups } = require("../modules/driveService");
const { retry } = require("../utils/retry");

function getReadableTimestamp() {
    const now = new Date();
    return now.toISOString().replace(/T/, '_').replace(/:/g, '-').split('.')[0];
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

            // 1. Rename file locally to keep history
            const backupDir = path.dirname(tempFile);
            const fileName = `backup_${getReadableTimestamp()}.enc`;
            const localFilePath = path.join(backupDir, fileName);

            fs.renameSync(tempFile, localFilePath);

            // 2. Upload to Cloud
            await uploadBackupViaScript(localFilePath, fileName, client.folderId);

            // 3. Remote Cleanup
            await cleanOldBackups(client.folderId);
            console.log("☁️ Old cloud backups cleaned.");

            // 4. Local Cleanup (Keep 5)
            cleanOldLocalBackups(backupDir, 5);

            console.log("✅ Hourly backup job completed successfully.");

        } catch (err) {
            console.log("❌ Backup FAILED: " + err.message);
        }
    });
}
module.exports = { startBackupJob };