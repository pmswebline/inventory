const cron = require("node-cron");
const fs = require("fs");
const { processBackup } = require("../modules/backupService");
const { uploadBackupViaScript, cleanOldBackups } = require("../modules/driveService");
const { retry } = require("../utils/retry");

function getReadableTimestamp() {
    const now = new Date();
    return now.toISOString().replace(/T/, '_').replace(/:/g, '-').split('.')[0];
}

async function startBackupJob(client, config) {
    console.log("⏱️ Backup scheduler initialized. It will run automatically every hour.");

    // "0 * * * *" translates to: Run at exactly minute 0 of every hour (e.g., 1:00, 2:00, 3:00)
    cron.schedule("0 * * * *", async () => {
        try {
            console.log("🚀 Hourly backup job started...");

            // 1. Generate the backup
            const file = await retry(() => processBackup(config.db_database));

            // 🔥 SANITY CHECK 1: Did we get a path back?
            if (!file) {
                throw new Error("processBackup did not return a file path!");
            }

            // 🔥 SANITY CHECK 2: Does the file actually exist on the hard drive?
            if (!fs.existsSync(file)) {
                throw new Error(`Backup file is missing from hard drive: ${file}`);
            }

            // 🔥 SANITY CHECK 3: Is the file 0 bytes or too large?
            const stats = fs.statSync(file);
            const fileSizeMB = (stats.size / 1024 / 1024).toFixed(2);
            console.log(`📦 Backup created! File size: ${fileSizeMB} MB`);

            if (stats.size === 0) {
                throw new Error("Backup file is 0 bytes! The database dump or zip process failed locally.");
            }
            if (fileSizeMB > 35) {
                console.log("⚠️ WARNING: File is very large. It might hit the Google Apps Script 50MB Base64 limit!");
            }

            // 2. Upload it
            const fileName = `backup_${getReadableTimestamp()}.enc`;
            await uploadBackupViaScript(file, fileName, client.folderId);

            // 3. Clean up
            await cleanOldBackups(client.folderId);
            console.log("🧹 Old backups cleaned");

            console.log("✅ Hourly backup job completed successfully");

        } catch (err) {
            // Now if ANYTHING fails, it stops and prints the exact reason here!
            console.log("❌ Backup FAILED: " + err.message);
        }
    });
}

module.exports = { startBackupJob };