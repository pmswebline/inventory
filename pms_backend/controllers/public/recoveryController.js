const fs = require("fs");
const path = require("path");
const bcrypt = require("bcryptjs");
const { sendToGoogleScript } = require("../../modules/driveService");
const { downloadSystemConfigs } = require("../../modules/updownconfig");
const { autoRestoreLatest } = require("../../modules/restore");
const sysConfig = require('../../utils/configManager');


const SHEET_ID = sysConfig.sheetId;
const ROOT_FOLDER_ID = sysConfig.rootFolderId;

const CLIENT_FILE = path.join(process.cwd(), "client.json");
const { sendOtpEmail } = require("../../modules/emailService");
const { sendOutletRecoveryEmail } = require("../../modules/emailService");

const otpStore = new Map();
/**
 * STEP 1: Verifies the Outlet Code AND the Recovery PIN
 */
async function verifyOutletForRecovery(req, res) {
    const { outletCode, pin } = req.body;

    if (!outletCode || !pin) {
        return res.status(400).json({
            success: false,
            message: "Both Outlet Code and Recovery PIN are required."
        });
    }

    try {
        console.log(`[RECOVERY] Requesting cloud verification for: ${outletCode}...`);

        const response = await sendToGoogleScript({
            action: 'verify_and_get_client',
            rootFolderId: ROOT_FOLDER_ID,
            sheetId: SHEET_ID,
            outletCode: outletCode
        });

        // 1. Verify the PIN against the hashed PIN from the cloud
        const storedHash = response.client.recovery_pin_hash;
        if (!storedHash) {
            throw new Error("Security Error: This outlet does not have a valid Recovery PIN configured. Please contact support.");
        }

        const isPinValid = await bcrypt.compare(pin.toString(), storedHash);
        if (!isPinValid) {
            return res.status(401).json({
                success: false,
                message: "Authentication Failed: Incorrect Recovery PIN."
            });
        }

        console.log(`[RECOVERY] PIN verified successfully for ${outletCode}.`);

        // 2. Strip the hash before sending the payload back to the Flutter UI
        delete response.client.recovery_pin_hash;

        return res.json({
            success: true,
            message: `Identity verified. Ready to restore data for ${response.client.property_name}.`,
            folderId: response.folderId,
            clientData: response.client
        });

    } catch (error) {
        console.error(`[RECOVERY] Verification failed: ${error.message}`);
        return res.status(400).json({ success: false, message: error.message });
    }
}

/**
 * STEP 2: Executes the Restore and Saves Extended Config
 */
async function executeFullSystemRecovery(req, res) {
    const { folderId, clientData } = req.body;

    try {
        console.log(`[RECOVERY] Executing system restore for: ${clientData.outlet_code}`);

        // 1. Read existing configuration safely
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

        // 2. Rebuild the restored client object WITH new enterprise fields
        const restoredClientObj = {
            client_id: clientData.client_id,
            folderId: folderId,
            outlet_code: clientData.outlet_code,
            outlet_id: clientData.outlet_id,
            property_name: clientData.property_name,
            db_name: clientData.db_name,
            status: clientData.status,

            // New Identity Fields synced from Google Sheets
            contact_email: clientData.contact_email || "",
            contact_phone: clientData.contact_phone || "",
            tax_id: clientData.tax_id || ""
        };

        // 3. Upsert the restored client into the array
        const clientIndex = clients.findIndex(c => c.outlet_code === restoredClientObj.outlet_code);
        if (clientIndex >= 0) {
            clients[clientIndex] = restoredClientObj;
        } else {
            clients.push(restoredClientObj);
        }

        fs.writeFileSync(CLIENT_FILE, JSON.stringify(clients, null, 2));
        console.log(`[RECOVERY] Local client.json configuration updated.`);

        // 4. Download external dependencies and restore database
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

// ============================================================================
// OTP FALLBACK FUNCTIONS (To support your Flutter UI's "Forgot PIN / ID" flow)
// ============================================================================

async function requestRecoveryOtp(req, res) {
    const { outletCode, contactStr, isResend } = req.body;

    try {
        let targetEmail = "";
        let targetOutletCode = outletCode || "";
        let matchedOutlets = [];
        // Scenario A: User knows Outlet Code, forgot PIN
        if (outletCode) {
            const response = await sendToGoogleScript({
                action: 'verify_and_get_client',
                rootFolderId: ROOT_FOLDER_ID,
                sheetId: SHEET_ID,
                outletCode: outletCode
            });
            targetEmail = response.client.contact_email;
            if (!targetEmail) throw new Error("No recovery email is registered to this outlet.");
        }
        // Scenario B: User forgot Outlet Code, provided Email/Phone
        if (contactStr) {
            const response = await sendToGoogleScript({
                action: 'lookup_outlet_by_contact',
                sheetId: SHEET_ID,
                contact: contactStr
            });
            matchedOutlets = response.outlets;
            targetEmail = matchedOutlets[0].contact_email;
        } else {
            throw new Error("Must provide either Outlet Code or Contact details.");
        }

        const emailKey = targetEmail.toLowerCase();

        // ---------------------------------------------------------
        // SPAM PREVENTION: 3-Minute Cooldown Check
        // ---------------------------------------------------------
        const existingRecord = otpStore.get(emailKey);
        if (existingRecord && isResend) {
            const timeSinceLastSent = Date.now() - existingRecord.lastSentAt;
            const cooldownMs = 3 * 60 * 1000; // 3 minutes in milliseconds

            if (timeSinceLastSent < cooldownMs) {
                const remainingSecs = Math.ceil((cooldownMs - timeSinceLastSent) / 1000);
                throw new Error(`Please wait ${remainingSecs} seconds before requesting a new OTP.`);
            }
        }

        // 1. Generate 6-digit OTP
        const otpCode = Math.floor(100000 + Math.random() * 900000).toString();

        // 2. Save OTP to memory
        otpStore.set(emailKey, {
            otp: otpCode,
            outlets: matchedOutlets,
            expiresAt: Date.now() + 600000, // Valid for 10 minutes
            lastSentAt: Date.now()          // Tracked for 3-minute cooldown
        });

        // 3. Send Email
        await sendOtpEmail(targetEmail, otpCode, "System Recovery Verification");

        res.json({
            success: true,
            message: "OTP sent successfully. Please check your inbox."
        });

    } catch (error) {
        res.status(400).json({ success: false, message: error.message });
    }
}


// ============================================================================
// 2. VERIFY OTP
// ============================================================================
async function verifyRecoveryOtp(req, res) {
    const { otp, contactStr, outletCode } = req.body;

    try {
        if (!otp) throw new Error("OTP code is required.");

        let storedRecord = null;
        let storedEmailKey = "";

        for (const [email, record] of otpStore.entries()) {
            if ((contactStr && email === contactStr.toLowerCase()) ||
                (outletCode && record.outletCode === outletCode)) {
                storedRecord = record;
                storedEmailKey = email;
                break;
            }
        }

        if (!storedRecord) {
            throw new Error("No active OTP request found. Please request a new code.");
        }

        // 1. Check if expired (past 10 minutes)
        if (Date.now() > storedRecord.expiresAt) {
            otpStore.delete(storedEmailKey);
            throw new Error("This OTP has expired. Please request a new one.");
        }

        // 2. Verify Code
        if (storedRecord.otp !== otp.toString().trim()) {
            throw new Error("Invalid OTP code. Please try again.");
        }

        // 3. Success! Delete it so it cannot be reused.
        otpStore.delete(storedEmailKey);

        if (storedRecord.outlets && storedRecord.outlets.length > 0) {

            // 1. Send the email with the list of their outlets
            await sendOutletRecoveryEmail(storedEmailKey, storedRecord.outlets);

            // 2. Return the list to Flutter for the Checkbox UI
            return res.json({
                success: true,
                message: "Outlets found! A backup copy has been sent to your email.",
                data: {
                    outlets: storedRecord.outlets,
                    verified_email: storedEmailKey
                }
            });
        }

        // ====================================================================
        // 4. CRITICAL FIX: Fetch the Folder ID from Google Drive!
        // ====================================================================
        console.log(`[OTP VERIFIED] Fetching cloud folder ID for ${storedRecord.outletCode}...`);

        const response = await sendToGoogleScript({
            action: 'verify_and_get_client',
            rootFolderId: ROOT_FOLDER_ID,
            sheetId: SHEET_ID,
            outletCode: storedRecord.outletCode
        });

        // Strip the pin hash before sending data back to the Flutter UI
        if (response.client && response.client.recovery_pin_hash) {
            delete response.client.recovery_pin_hash;
        }

        // 5. Return everything Flutter needs to execute the restore
        res.json({
            success: true,
            message: "Identity verified successfully.",
            folderId: response.folderId,
            clientData: response.client,
            data: {
                outlet_code: storedRecord.outletCode,
                verified_email: storedEmailKey
            }
        });

    } catch (error) {
        console.error(`[OTP VERIFY ERROR] ${error.message}`);
        res.status(400).json({ success: false, message: error.message });
    }
}

module.exports = {
    verifyRecoveryOtp,
    verifyOutletForRecovery,
    executeFullSystemRecovery,
    requestRecoveryOtp
};