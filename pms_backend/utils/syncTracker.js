const fs = require("fs");
const path = require("path");

// This is our "notepad" file
const SYNC_FILE = path.join(process.cwd(), "sync_status.json");

// Default checklist when the app runs for the very first time
const DEFAULT_STATE = {
    folder_created: false,
    sheet_synced: false,
    config_synced: false,
    file_created: false,
    backup_synced: false
};

/**
 * Reads the current checklist from the notepad.
 */
function getSyncState() {
    try {
        if (fs.existsSync(SYNC_FILE)) {
            return JSON.parse(fs.readFileSync(SYNC_FILE));
        }
    } catch (err) {
        console.error("⚠️ Could not read sync_status.json, creating a new one.");
    }
    return { ...DEFAULT_STATE };
}

/**
 * Updates a specific task on the checklist (e.g., marking it true) and saves it.
 * @param {string} taskName - The name of the task (e.g., 'sheet_synced')
 * @param {boolean} status - true or false
 */
function updateSyncState(taskName, status) {
    const state = getSyncState();
    state[taskName] = status;

    try {
        // Ensure the runtime folder exists before saving
        const dir = path.dirname(SYNC_FILE);
        if (!fs.existsSync(dir)) fs.mkdirSync(dir, { recursive: true });

        fs.writeFileSync(SYNC_FILE, JSON.stringify(state, null, 2));
    } catch (err) {
        console.error(`❌ Could not save sync state for ${taskName}:`, err.message);
    }
}

module.exports = {
    getSyncState,
    updateSyncState
};