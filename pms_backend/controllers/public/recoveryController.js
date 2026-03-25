const fs = require("fs");
const path = require("path");
const { sendToGoogleScript } = require("../../modules/driveService");
const { downloadSystemConfigs } = require("../../modules/updownconfig");
const { autoRestoreLatest } = require("../../modules/restore");

const ROOT_FOLDER_ID = "1IpOJRRkhmAu0WTVww2p5a0xsmMsgp0Ke";
const SHEET_ID = "1hin_3BWT0VUBd0ffFGikStu57FV0iJv095rXUXcdThE";
const CLIENT_FILE = path.join(process.cwd(), "client.json");

async function verifyOutletForRecovery(req, res) {
    const { outletCode } = req.body;

    try {
        console.log(`[RECOVERY] Verifying outlet code: ${outletCode}...`);

        const response = await sendToGoogleScript({
            action: 'verify_and_get_client',
            rootFolderId: ROOT_FOLDER_ID,
            sheetId: SHEET_ID,
            outletCode: outletCode
        });

        return res.json({
            success: true,
            message: `Found backup for ${response.client.property_name}! Ready to restore.`,
            folderId: response.folderId,
            clientData: response.client
        });

    } catch (error) {
        console.error(`[RECOVERY] Verification failed: ${error.message}`);
        return res.status(400).json({ success: false, message: error.message });
    }
}

async function executeFullSystemRecovery(req, res) {
    const { folderId, clientData } = req.body;

    try {
        console.log(`[RECOVERY] Starting recovery sequence for outlet: ${clientData.outlet_code}`);

        // 1. Read existing configuration safely as an array
        let clients = [];
        if (fs.existsSync(CLIENT_FILE)) {
            try {
                const fileData = fs.readFileSync(CLIENT_FILE, "utf8");
                clients = JSON.parse(fileData);
                if (!Array.isArray(clients)) {
                    clients = [clients];
                }
            } catch (err) {
                console.error("[RECOVERY] Existing client.json is corrupted. Rebuilding array.");
                clients = [];
            }
        }

        // 2. Rebuild the restored client object
        const restoredClientObj = {
            client_id: clientData.client_id,
            folderId: folderId,
            outlet_code: clientData.outlet_code,
            outlet_id: clientData.outlet_id,
            property_name: clientData.property_name,
            db_name: clientData.db_name,
            status: clientData.status
        };

        // 3. Upsert the restored client into the array
        const clientIndex = clients.findIndex(c => c.outlet_code === restoredClientObj.outlet_code);
        if (clientIndex >= 0) {
            clients[clientIndex] = restoredClientObj;
        } else {
            clients.push(restoredClientObj);
        }

        fs.writeFileSync(CLIENT_FILE, JSON.stringify(clients, null, 2));
        console.log(`[RECOVERY] Local configuration updated for ${clientData.outlet_code}.`);

        // 4. Download external dependencies
        await downloadSystemConfigs(folderId);
        await autoRestoreLatest(folderId);

        console.log("[RECOVERY] Sequence complete. Awaiting system restart.");

        res.json({
            success: true,
            message: "System recovered successfully!"
        });

    } catch (error) {
        console.error(`[RECOVERY] Critical Failure: ${error.message}`);

        res.status(500).json({
            success: false,
            message: "Restore failed: " + error.message
        });
    }
}

module.exports = { verifyOutletForRecovery, executeFullSystemRecovery };