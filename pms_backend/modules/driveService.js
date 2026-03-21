
const { isOnline } = require("../utils/network");
const fs = require("fs");
const path = require("path");
const crypto = require("crypto");
const { exec } = require("child_process");


const ROOT_FOLDER_ID = "1IpOJRRkhmAu0WTVww2p5a0xsmMsgp0Ke";

const WEB_APP_URL = "https://script.google.com/macros/s/AKfycbylsTMegl1Y06LzyUBOkWxZlG5O8CvnRF0mvTHlz0_6ABMvaRdBOv6UynQBgW7aM3-I/exec";


const SHEET_ID = "1hin_3BWT0VUBd0ffFGikStu57FV0iJv095rXUXcdThE";
const CLIENT_FILE = path.join(process.cwd(), "client.json");

const HEADERS = [
    "client_id", "outlet_code", "outlet_id", "property_name",
    "db_name", "machine_id", "created_at", "expiry_date",
    "status", "last_updated"
];

/**
 * function to communicate with Google Apps Script
 */
async function sendToGoogleScript(payload) {
    const response = await fetch(WEB_APP_URL, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(payload)
    });
    const data = await response.json();
    if (data.status !== 'success') throw new Error(data.message);
    return data;
}

// ---------------------------------------------------------
// GOOGLE SHEETS FUNCTIONS
// ---------------------------------------------------------

async function upsertClient(client) {
    let existing = null;
    if (fs.existsSync(CLIENT_FILE)) {
        existing = JSON.parse(fs.readFileSync(CLIENT_FILE));
    }

    const clientId = existing?.client_id || client.client_id;
    const newRow = [
        clientId,
        String(existing?.outlet_code || client.outlet_code || ""),
        String(client.outlet_id || ""),
        client.property_name || "",
        client.db_name || "",
        client.machine_id || "",
        client.created_at || "",
        client.expiry_date || "",
        client.status || "ACTIVE",
        new Date().toISOString()
    ];

    try {
        await sendToGoogleScript({
            action: 'upsert_client',
            sheetId: SHEET_ID,
            headers: HEADERS,
            newRow: newRow
        });
        console.log("✅ Client upserted in Google Sheets successfully");
    } catch (err) {
        console.error("❌ Sheet upsert failed:", err.message);
    }
}

// ---------------------------------------------------------
// GOOGLE DRIVE FUNCTIONS
// ---------------------------------------------------------

async function createClientFolder(clientId) {
    try {
        const res = await sendToGoogleScript({
            action: 'create_folder',
            rootFolderId: ROOT_FOLDER_ID,
            folderName: String(clientId)
        });
        console.log("📁 Folder created:", res.folderId);
        return res.folderId;
    } catch (err) {
        console.error("❌ Folder creation failed:", err.message);
        throw err;
    }
}

async function uploadBackupViaScript(filePath, fileName, targetFolderId) {
    if (!(await isOnline())) return log("⚠️ No internet, skipping upload");

    try {
        log(`📤 Uploading ${fileName}...`);
        const base64Data = fs.readFileSync(filePath).toString('base64');

        const res = await sendToGoogleScript({
            action: 'upload_backup',
            folderId: targetFolderId,
            filename: fileName,
            mimeType: "application/octet-stream",
            base64: base64Data
        });

        log(`✅ Upload success! File ID: ${res.fileId}`);
    } catch (error) {
        console.error("❌ Upload failed:", error.message);
    }
}

async function cleanOldBackups(folderId) {
    try {
        await sendToGoogleScript({
            action: 'clean_old_backups',
            folderId: folderId
        });
        console.log("🧹 Old backups cleaned successfully");
    } catch (error) {
        console.error("❌ Clean old backups failed:", error.message);
    }
}

// ---------------------------------------------------------
// RESTORE FUNCTION
// ---------------------------------------------------------

async function restoreLatestBackup(folderId, db_name) {
    try {
        console.log("📥 Asking cloud for the latest backup...");

        const res = await sendToGoogleScript({
            action: 'download_latest_backup',
            folderId: folderId // send the folder ID!
        });

        console.log(`✅ Downloading: ${res.filename}`);

        // Convert Base64 back to binary file
        const fileBuffer = Buffer.from(res.base64, 'base64');
        fs.writeFileSync("restore.enc", fileBuffer);

        console.log("✅ File saved. Decrypting and restoring...");

        const decipher = crypto.createDecipher("aes-256-cbc", "SECRET_KEY");

        fs.createReadStream("restore.enc")
            .pipe(decipher)
            .pipe(fs.createWriteStream("restore.zip"))
            .on("finish", () => {
                exec(`tar -xf restore.zip`, (err) => {
                    if (err) return console.error("Extract error:", err);
                    exec(`psql -U postgres ${db_name} < backup.sql`, (dbErr) => {
                        if (dbErr) return console.error("Database restore failed:", dbErr);
                        console.log("🎉 Database successfully restored from the latest backup!");
                    });
                });
            });

    } catch (error) {
        console.error("❌ Restore failed:", error.message);
    }
}

module.exports = {
    sendToGoogleScript,
    upsertClient,
    createClientFolder,
    uploadBackupViaScript,
    cleanOldBackups,
    restoreLatestBackup
};