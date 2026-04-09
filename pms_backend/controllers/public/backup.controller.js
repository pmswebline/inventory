// backend/controllers/backup.controller.js
const { getBackupStatus, toggleCloudBackup } = require("../../utils/backupTracker");

exports.getBackupStatusAlert = (req, res) => {
    try {
        // 1. Grab the outlet ID from the verified JWT token
        const outletCode = req.outlet_code;

        // 2. Fetch the specific status for this store
        const status = getBackupStatus(outletCode);
        let alertType = "NONE";

        // 3. Process the business logic for alerts
        if (!status.isCloudEnabled) {
            alertType = "ENABLE_PROMPT";
        } else {
            const now = new Date().getTime();
            // Check if 24 hours (86,400,000 ms) have passed
            if (!status.lastSyncTime || (now - status.lastSyncTime) > 86400000) {
                alertType = "SYNC_FAILED";
            }
        }

        // 4. Send the standard JSON response
        return res.status(200).json({
            success: true,
            alert: alertType
        });

    } catch (err) {
        console.error("Backup Status Controller Error:", err);
        return res.status(500).json({
            success: false,
            error: "Internal server error while checking backup status."
        });
    }
};

exports.toggleBackup = (req, res) => {
    try {
        const outletCode = req.outlet_code;
        const { enabled } = req.body;


        toggleCloudBackup(outletCode, enabled);

        return res.status(200).json({
            success: true,
            message: enabled ? "Cloud backup enabled" : "Cloud backup disabled"
        });

    } catch (err) {
        console.error("Toggle Backup Error:", err);
        return res.status(500).json({ success: false, error: err.message });
    }
};