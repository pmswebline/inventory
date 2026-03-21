const fs = require("fs");
const path = require("path");
const { sendToGoogleScript } = require("../modules/driveService");
const CLIENT_FILE = path.join(process.cwd(), "client.json");

async function checkLicense() {

    let existing = null;
    if (fs.existsSync(CLIENT_FILE)) {
        existing = JSON.parse(fs.readFileSync(CLIENT_FILE));
    }
    try {
        console.log("🔍 Verifying license with server...");

        const res = await sendToGoogleScript({
            action: 'check_license',
            sheetId: SHEET_ID,
            clientId: existing.client_id
        });

        if (res.licenseStatus === "NOT_FOUND") {
            console.log("❌ License not found in database. Please register client.");
            process.exit(1);
        }

        if (res.licenseStatus !== "ACTIVE") {
            console.log(`❌ License expired or revoked. Current status: ${res.licenseStatus}`);
            // Exit the application to prevent usage
            process.exit(1);
        }

        console.log("✅ License is valid and ACTIVE.");

    } catch (error) {
        console.error("❌ License check failed:", error.message);
        // It is generally good practice to exit if we can't verify the license due to network errors, 
        // but you can change this to allow offline mode if you prefer!
        process.exit(1);
    }
}