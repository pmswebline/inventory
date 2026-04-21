const { exec, spawn } = require("child_process");
const { zipAndEncrypt } = require("../utils/zip");
const path = require("path");
const fs = require("fs").promises; // Add fs.promises to delete the file
const loadConfig = require("../utils/decryptConfig");

const pgDumpPath = "C:\\Program Files\\PostgreSQL\\18\\bin\\pg_dump.exe";
const isCompiled = typeof process.pkg !== 'undefined';
const baseDir = isCompiled ? path.dirname(process.execPath) : path.join(__dirname, '..');

function createBackup(db_name) {
    const config = loadConfig();
    return new Promise((resolve, reject) => {
        const file = path.join(baseDir, "/backups/backup.sql");

        const env = {
            ...process.env,
            PGPASSWORD: config.db_password
        };

        const args = [
            "-U", config.db_user,
            "-F", "p", // Plain text SQL format
            "-c", //Clean Flag!
            "-f", file, // Plain text SQL format
            db_name
        ];

        const dump = spawn(pgDumpPath, args, { env });

        console.log("🚀 Backup started...");

        dump.stderr.on("data", (data) => {
            console.log(`📦 pg_dump: ${data.toString()}`);
        });

        dump.on("close", (code) => {
            if (code === 0) {
                console.log("✅ Backup completed");
                resolve(file);
            } else {
                reject(new Error("Backup failed with code " + code));
            }
        });

        dump.on("error", (err) => {
            reject(err);
        });
    });
}

async function processBackup(db_name) {
    // 1. Generate the raw SQL dump
    const sql = await createBackup(db_name);

    try {
        // 2. Encrypt and zip the file
        const enc = await zipAndEncrypt(sql);
        return enc;

    } finally {
        // 3. THIS ALWAYS RUNS: Delete the raw .sql file securely
        try {
            await fs.unlink(sql);
            console.log("🗑️ Raw backup.sql securely deleted.");
        } catch (cleanupErr) {
            console.error("⚠️ Warning: Failed to delete raw backup.sql:", cleanupErr.message);
        }
    }
}

module.exports = { processBackup };