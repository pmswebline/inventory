const os = require("os");
const fs = require("fs");
const path = require("path");
const { v4: uuidv4 } = require("uuid");

// Import your custom modules
const { startBackupJob } = require("../jobs/backupJob");
const { upsertClient, createClientFolder } = require("./driveService");
const { uploadSystemConfigs } = require("./updownconfig");
const { getSyncState, updateSyncState } = require("../utils/syncTracker");

const CLIENT_FILE = path.join(process.cwd(), "client.json");
const DATA_DIR = path.dirname(CLIENT_FILE);

// ⚡ Global flag to prevent starting the backup job multiple times per app lifecycle
let isBackupJobRunning = false;

async function initClient(config, outlet) {
    // 1. Ensure directory exists safely
    if (!fs.existsSync(DATA_DIR)) {
        fs.mkdirSync(DATA_DIR, { recursive: true });
    }

    let existing = null;
    let needsSave = false; // Tracks if we actually need to write to the hard drive

    // 2. Load existing client.json safely
    try {
        if (fs.existsSync(CLIENT_FILE)) {
            existing = JSON.parse(fs.readFileSync(CLIENT_FILE));
        } else {
            needsSave = true; // File doesn't exist, must save it later
        }
    } catch (err) {
        console.error("⚠️ Invalid client.json, starting fresh.");
        existing = null;
        needsSave = true; // File is corrupted, must overwrite it
    }

    // 3. Initialize Client Object
    const client = {
        client_id: existing?.client_id || uuidv4(),
        folderId: existing?.folderId || null,
        outlet_code: outlet.outlet_code,
        outlet_id: outlet.id,
        property_name: outlet.outlet_name,
        machine_id: os.hostname(),
        db_name: config.db_database,
        created_at: existing?.created_at || new Date().toISOString(),
        status: existing?.status || "ACTIVE",
        expiry_date: existing?.expiry_date || ""
    };

    // If it's a brand new client ID, we definitely need to save
    if (!existing?.client_id) {
        needsSave = true;
    }

    // Read the "notepad" to see what tasks we still need to do
    const syncState = getSyncState();

    // ==========================================
    // TASK 1: CREATE GOOGLE DRIVE FOLDER
    // ==========================================
    if (!syncState.folder_created || !client.folderId) {
        try {
            console.log("📁 Creating new cloud folder...");
            const newFolderId = await createClientFolder(client.outlet_code);

            if (newFolderId) {
                client.folderId = newFolderId;
                updateSyncState('folder_created', true);

                // Save immediately so we don't lose the ID if the power cuts out!
                fs.writeFileSync(CLIENT_FILE, JSON.stringify(client, null, 2));
                needsSave = false; // Already saved to disk, so reset the flag for the end

                console.log("✅ Folder created and ID saved:", client.folderId);
            }
        } catch (err) {
            console.error("❌ Drive folder error:", err.message);
            client.folderId = null; // Keep null so it retries on the next login
        }
    }

    // ==========================================
    // TASK 1.5: START THE BACKUP JOB (ONCE)
    // ==========================================
    if (client.folderId && !syncState.backup_synced) {
        try {
            updateSyncState('backup_synced', true);
            isBackupJobRunning = true; // Lock it so it doesn't run again on the next login
            startBackupJob(existing, confignew)
            console.log("⏱️ Backup job scheduled successfully.");
        } catch (err) {
            console.error("❌ Failed to start backup job:", err.message);
        }
    } else if (isBackupJobRunning) {
        // Silently skip if it's already running to avoid console spam
    }

    // ==========================================
    // TASK 2: SYNC WITH GOOGLE SHEETS
    // ==========================================
    if (!syncState.sheet_synced) {
        try {
            console.log("👉 Syncing with Google Sheet...");
            await upsertClient(client);

            // Only mark true if it succeeds without crashing
            updateSyncState('sheet_synced', true);
            console.log("✅ Sheet synced");
        } catch (err) {
            console.error("❌ Sheet error:", err.message);
        }
    }

    // ==========================================
    // TASK 3: UPLOAD CONFIG FILES
    // ==========================================
    if (!syncState.config_synced && client.folderId) {
        try {
            console.log("📤 Uploading system configs to cloud...");
            await uploadSystemConfigs(client.folderId);

            // Only mark true if the upload finishes successfully
            updateSyncState('config_synced', true);
            console.log("✅ Config files uploaded securely.");
        } catch (err) {
            console.error("❌ Config upload failed:", err.message);
        }
    }

    // ==========================================
    // FINAL SAVE: Only run this if something changed!
    // ==========================================
    if (needsSave) {
        try {
            fs.writeFileSync(CLIENT_FILE, JSON.stringify(client, null, 2));
            console.log("💾 client.json updated on disk.");
        } catch (err) {
            console.error("❌ Final save to client.json failed:", err.message);
        }
    }

    return client;
}

module.exports = { initClient };