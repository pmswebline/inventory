const fs = require("fs");
const path = require("path");
const { sendToGoogleScript } = require("../../modules/driveService");
const { downloadSystemConfigs } = require("../../modules/updownconfig");
const { autoRestoreLatest } = require("../../modules/restore");

// Constants
const ROOT_FOLDER_ID = "1IpOJRRkhmAu0WTVww2p5a0xsmMsgp0Ke";
const SHEET_ID = "1hin_3BWT0VUBd0ffFGikStu57FV0iJv095rXUXcdThE";
const CLIENT_FILE = path.join(process.cwd(), "client.json");

/**
 * STEP 1: Called when the user types their Outlet Code in Flutter and clicks "Verify"
 */
async function verifyOutletForRecovery(req, res) {
    const { outletCode } = req.body;

    try {
        console.log(`🔍 Verifying outlet code: ${outletCode}...`);

        const response = await sendToGoogleScript({
            action: 'verify_and_get_client',
            rootFolderId: ROOT_FOLDER_ID,
            sheetId: SHEET_ID,
            outletCode: outletCode
        });

        // Send success back to Flutter so it can show the "Found! Click Restore" button
        return res.json({
            success: true,
            message: `Found backup for ${response.client.property_name}! Ready to restore.`,
            folderId: response.folderId,
            clientData: response.client
        });

    } catch (error) {
        console.error("❌ Verification failed:", error.message);
        return res.status(400).json({ success: false, message: error.message });
    }
}

/**
 * STEP 2: Called when the user clicks the "Confirm Restore" button in Flutter
 */
async function executeFullSystemRecovery(req, res) {
    const { folderId, clientData } = req.body;

    try {
        console.log("==========================================");
        console.log(`      STARTING RECOVERY FOR ${clientData.outlet_code}      `);
        console.log("==========================================");

        // 1. Rebuild the missing client.json locally using the data we got from the Sheet!
        const restoredClientObj = {
            client_id: clientData.client_id,
            folderId: folderId,
            outlet_code: clientData.outlet_code,
            outlet_id: clientData.outlet_id,
            property_name: clientData.property_name,
            db_name: clientData.db_name,
            status: clientData.status
        };
        fs.writeFileSync(CLIENT_FILE, JSON.stringify(restoredClientObj, null, 2));
        console.log("✅ client.json successfully rebuilt.");

        // 2. Download config.enc and config.json
        await downloadSystemConfigs(folderId);

        // 3. Download, Decrypt, and Restore the database
        await autoRestoreLatest(folderId);

        console.log("🎉 RECOVERY COMPLETE. RESTARTING SYSTEM...");

        // 🔥 THE FIX: Send success ONLY AFTER everything is 100% finished!
        res.json({
            success: true,
            message: "System recovered successfully!"
        });

        // 4. Force restart the Node.js application 3 seconds after telling Flutter we succeeded
        // setTimeout(() => {
        //     process.exit(0);
        // }, 3000);

    } catch (error) {
        console.error("❌ Critical Recovery Failure:", error.message);

        // 🔥 THE FIX: If it crashes, tell Flutter it failed so the dialog DOES NOT show!
        res.status(500).json({
            success: false,
            message: "Restore failed: " + error.message
        });
    }
}

module.exports = { verifyOutletForRecovery, executeFullSystemRecovery };