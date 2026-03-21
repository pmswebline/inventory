const fs = require("fs");
const path = require("path");
// Make sure to require your fetch wrapper!
const { sendToGoogleScript } = require("./driveService");

// Define exact file paths
const CONFIG_ENC_PATH = path.join(process.cwd(), "config.enc");
const CONFIG_JSON_PATH = path.join(process.cwd(), "client.json");

/**
 * Uploads both config.enc and runtime/config.json to Google Drive.
 * Safely overwrites the previous versions in the cloud.
 */
async function uploadSystemConfigs(folderId) {
    try {
        console.log("📤 Synchronizing system configurations to cloud...");

        // 1. Upload config.enc (from root)
        if (fs.existsSync(CONFIG_ENC_PATH)) {
            const encBase64 = fs.readFileSync(CONFIG_ENC_PATH).toString('base64');
            await sendToGoogleScript({
                action: 'upload_config',
                folderId: folderId,
                filename: "config.enc",
                mimeType: "application/octet-stream",
                base64: encBase64
            });
            console.log("✅ config.enc synced successfully.");
        } else {
            console.log("⚠️ config.enc not found. Skipping.");
        }

        // 2. Upload config.json (from runtime folder)
        if (fs.existsSync(CONFIG_JSON_PATH)) {
            const jsonBase64 = fs.readFileSync(CONFIG_JSON_PATH).toString('base64');
            await sendToGoogleScript({
                action: 'upload_config',
                folderId: folderId,
                filename: "client.json",
                mimeType: "application/json",
                base64: jsonBase64
            });
            console.log("✅ client.json synced successfully.");
        } else {
            console.log("⚠️ client.json not found. Skipping.");
        }

    } catch (error) {
        console.error("❌ Failed to upload client:", error.message);
    }
}

/**
 * Downloads both config files from Google Drive and places them in their correct local folders.
 */
async function downloadSystemConfigs(folderId) {
    try {
        console.log("📥 Restoring system configurations from cloud...");

        // // Ensure the runtime directory actually exists on the new PC before saving to it!
        // const runtimeDir = path.join(process.cwd());
        // if (!fs.existsSync(runtimeDir)) {
        //     fs.mkdirSync(runtimeDir, { recursive: true });
        // }

        // 1. Download config.enc -> save to root
        // try {
        //     const resEnc = await sendToGoogleScript({
        //         action: 'download_config',
        //         folderId: folderId,
        //         filename: "config.enc"
        //     });
        //     fs.writeFileSync(CONFIG_ENC_PATH, Buffer.from(resEnc.base64, 'base64'));
        //     console.log("✅ config.enc restored to root folder.");
        // } catch (e) {
        //     console.log("⚠️ Could not download config.enc (It might not exist in the cloud yet).");
        // }

        // 2. Download config.json -> save to runtime/
        try {
            const resJson = await sendToGoogleScript({
                action: 'download_config',
                folderId: folderId,
                filename: "client.json"
            });
            fs.writeFileSync(CONFIG_JSON_PATH, Buffer.from(resJson.base64, 'base64'));
            console.log("✅ client.json restored to runtime folder.");
        } catch (e) {
            console.log("⚠️ Could not download client.json (It might not exist in the cloud yet).");
        }

    } catch (error) {
        console.error("❌ Failed during client restore process:", error.message);
        throw error;
    }
}

module.exports = {
    uploadSystemConfigs,
    downloadSystemConfigs
};