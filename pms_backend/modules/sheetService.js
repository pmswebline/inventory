const fs = require("fs");
const path = require("path");
const CLIENT_FILE = path.join(process.cwd(), "client.json");
const { upsertClient } = require("./driveService");

async function touchClient(outletCode) {
    if (!outletCode) {
        console.error("[TOUCH] Missing outletCode parameter.");
        return;
    }

    try {
        if (!fs.existsSync(CLIENT_FILE)) {
            return;
        }

        const fileData = fs.readFileSync(CLIENT_FILE, "utf8");
        let clients = JSON.parse(fileData);

        if (!Array.isArray(clients)) {
            clients = [clients];
        }

        const targetClient = clients.find(c => c && c.outlet_code === outletCode);

        if (targetClient) {
            await upsertClient(targetClient);
        } else {
            console.warn(`[TOUCH] Outlet configuration for ${outletCode} not found.`);
        }
    } catch (err) {
        console.error(`[TOUCH] Client sync failed: ${err.message}`);
    }
}

module.exports = { touchClient };