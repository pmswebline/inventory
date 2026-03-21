const fs = require("fs");
const path = require("path");
const CLIENT_FILE = path.join(process.cwd(), "client.json");
const { startBackupJob } = require("../jobs/backupJob");
const loadConfig = require("../utils/decryptConfig");
const { upsertClient } = require("../modules/driveService");
const { autoRestoreLatest } = require("./restore");

// const HEADERS = [
//     "client_id",
//     "outlet_code",
//     "outlet_id",
//     "property_name",
//     "db_name",
//     "machine_id",
//     "created_at",
//     "expiry_date",
//     "status",
//     "last_updated"
// ];

// async function upsertClient(client) {
//     let existing = null;

//     if (fs.existsSync(CLIENT_FILE)) {
//         existing = JSON.parse(fs.readFileSync(CLIENT_FILE));
//     }

//     const sheets = google.sheets({ version: "v4", auth });

//     // 🔥 1. GET DATA
//     const res = await sheets.spreadsheets.values.get({
//         spreadsheetId: SHEET_ID,
//         range: "Clients!A:J"
//     });

//     let rows = res.data.values || [];

//     // 🔥 2. CHECK / CREATE HEADER
//     if (rows.length === 0) {
//         // No data at all → add header
//         await sheets.spreadsheets.values.update({
//             spreadsheetId: SHEET_ID,
//             range: "Clients!A1:J1",
//             valueInputOption: "RAW",
//             requestBody: {
//                 values: [HEADERS]
//             }
//         });

//         rows = [HEADERS];
//         console.log("✅ Header created");
//     } else {
//         // Validate header
//         const isHeaderValid = HEADERS.every((h, i) => rows[0][i] === h);

//         if (!isHeaderValid) {
//             await sheets.spreadsheets.values.update({
//                 spreadsheetId: SHEET_ID,
//                 range: "Clients!A1:J1",
//                 valueInputOption: "RAW",
//                 requestBody: {
//                     values: [HEADERS]
//                 }
//             });

//             console.log("🔄 Header corrected");
//         }
//     }

//     // 🔥 3. FIND ROW (skip header row)
//     const clientId = existing?.client_id || client.client_id;

//     const rowIndex = rows.findIndex(
//         (r, i) => i > 0 && r[0] == clientId
//     );

//     const newRow = [
//         existing.client_id,
//         String(existing.outlet_code),
//         String(client.outlet_id),
//         client.property_name,
//         client.db_name,
//         client.machine_id,
//         client.created_at,
//         client.expiry_date || "",
//         client.status || "ACTIVE",
//         new Date().toISOString()
//     ];

//     if (rowIndex === -1) {
//         // ➕ INSERT
//         await sheets.spreadsheets.values.append({
//             spreadsheetId: SHEET_ID,
//             range: "Clients!A:J",
//             valueInputOption: "RAW",
//             requestBody: { values: [newRow] }
//         });

//         console.log("✅ New client added");
//     } else {
//         // 🔄 UPDATE (rowIndex +1 because sheet starts at 1)
//         const updateRow = rowIndex + 1;

//         const updateRange = `Clients!A${updateRow}:J${updateRow}`;

//         await sheets.spreadsheets.values.update({
//             spreadsheetId: SHEET_ID,
//             range: updateRange,
//             valueInputOption: "RAW",
//             requestBody: { values: [newRow] }
//         });

//         console.log("🔄 Client updated");
//     }


// }

async function touchClient() {

    try {
        let existing = null;
        const confignew = loadConfig();
        if (fs.existsSync(CLIENT_FILE)) {
            existing = JSON.parse(fs.readFileSync(CLIENT_FILE));
        }
        // startBackupJob(existing, confignew)
        await upsertClient(
            existing
        );
    } catch (err) {
        console.error("❌ touchClient failed:", err.message);
    }
}

module.exports = { touchClient };