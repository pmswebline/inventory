const fs = require('fs');
const path = require('path');

const isCompiled = typeof process.pkg !== 'undefined';
const baseDir = isCompiled ? path.dirname(process.execPath) : path.join(__dirname, '..');
const STATUS_FILE = path.join(baseDir, 'backup_status.json');

// Helper to read the entire file safely
function _readAllStatuses() {
    if (!fs.existsSync(STATUS_FILE)) return {};
    try {
        return JSON.parse(fs.readFileSync(STATUS_FILE, 'utf8'));
    } catch (e) {
        return {};
    }
}

// ✅ 1. Get status for a specific outlet
function getBackupStatus(outletCode) {
    const allData = _readAllStatuses();

    if (!allData[outletCode]) {
        return { lastSyncTime: null, isCloudEnabled: false };
    }
    return allData[outletCode];
}

// ✅ 2. Update the sync time for a specific outlet
function updateSyncSuccess(outletCode, uploadedAt = Date.now()) {
    const allData = _readAllStatuses();

    if (!allData[outletCode]) {
        allData[outletCode] = { lastSyncTime: null, isCloudEnabled: false };
    }

    allData[outletCode].lastSyncTime = uploadedAt;
    fs.writeFileSync(STATUS_FILE, JSON.stringify(allData, null, 2));
}

// ✅ 3. Toggle cloud backup for a specific outlet
function toggleCloudBackup(outletCode, enabled) {
    const allData = _readAllStatuses();

    if (!allData[outletCode]) {
        allData[outletCode] = { lastSyncTime: null, isCloudEnabled: false };
    }

    allData[outletCode].isCloudEnabled = enabled;
    fs.writeFileSync(STATUS_FILE, JSON.stringify(allData, null, 2));
}

module.exports = { getBackupStatus, updateSyncSuccess, toggleCloudBackup };
