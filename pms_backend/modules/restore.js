const fs = require("fs");
const path = require("path");
const { spawn } = require("child_process");
const { sendToGoogleScript } = require("./driveService");
const { decryptAndUnzip } = require("../utils/decrypt");
const loadConfig = require("../utils/decryptConfig");

const psqlPath = "C:\\Program Files\\PostgreSQL\\18\\bin\\psql.exe";

/**
 * Executes the PostgreSQL restore using the plain SQL file
 */
function executeDatabaseRestore(sqlFilePath, db_name, db_user, db_pass) {
    return new Promise((resolve, reject) => {
        const env = { ...process.env, PGPASSWORD: db_pass };
        const args = ["-U", db_user, "-d", db_name, "-f", sqlFilePath];

        console.log(`🚀 Starting database restore for ${db_name}...`);
        const restoreProcess = spawn(psqlPath, args, { env });

        restoreProcess.stderr.on("data", (data) => console.log(`📦 psql: ${data.toString().trim()}`));

        restoreProcess.on("close", (code) => {
            if (code === 0) {
                console.log("✅ Database restored completely!");
                resolve();
            } else {
                reject(new Error("psql failed with code " + code));
            }
        });

        restoreProcess.on("error", reject);
    });
}

/**
 * 💥 MASTER FUNCTION: 1-Click Cloud Restore 💥
 */
async function autoRestoreLatest(folderId) {
    const config = loadConfig();

    // File paths
    const encFile = path.join(process.cwd(), "restore.enc");
    const zipFile = path.join(process.cwd(), "restore.zip");
    const sqlFile = path.join(process.cwd(), "backup.sql");

    try {
        // 1. Download Latest Backup
        console.log("📥 Finding and downloading latest backup from Google Drive...");
        const res = await sendToGoogleScript({
            action: 'download_latest_backup',
            folderId: folderId
        });

        fs.writeFileSync(encFile, Buffer.from(res.base64, 'base64'));
        console.log(`✅ Downloaded: ${res.filename}`);

        // 2. Decrypt & Unzip (Using your exact IV logic)
        await decryptAndUnzip(encFile, zipFile);

        // 3. Restore Database
        await executeDatabaseRestore(sqlFile, config.db_database, config.db_user, config.db_password);

        // 4. Cleanup temporary files to save hard drive space
        console.log("🧹 Cleaning up temporary files...");
        [encFile, zipFile, sqlFile].forEach(file => {
            if (fs.existsSync(file)) fs.unlinkSync(file);
        });

        console.log("🎉 DISASTER RECOVERY COMPLETE! System is ready.");

    } catch (error) {
        console.error("❌ Restore Workflow Failed:", error.message);
    }
}

module.exports = { autoRestoreLatest };