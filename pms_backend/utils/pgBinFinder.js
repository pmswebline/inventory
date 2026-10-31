const fs = require("fs");
const path = require("path");
const { execFileSync } = require("child_process");

function getRegisteredWeblinePgBinDir() {
    if (process.platform !== "win32") return null;

    try {
        const output = execFileSync("reg.exe", [
            "query",
            "HKLM\\SYSTEM\\CurrentControlSet\\Services\\WeblineInventoryPostgreSQL18",
            "/v",
            "ImagePath"
        ], { encoding: "utf8", windowsHide: true, stdio: ["ignore", "pipe", "ignore"] });
        const imagePathLine = output.split(/\r?\n/).find((line) => /\bImagePath\b/i.test(line));
        if (!imagePathLine) return null;

        const value = imagePathLine.replace(/^.*?\bImagePath\b\s+\S+\s+/i, "").trim();
        const expanded = value.replace(/%([^%]+)%/g, (_, name) => process.env[name] || `%${name}%`);
        const match = expanded.match(/"([^"]*pg_ctl\.exe)"|(.+?pg_ctl\.exe)/i);
        const pgCtlPath = match && (match[1] || match[2]);
        return pgCtlPath ? path.dirname(pgCtlPath.replace(/^"|"$/g, "")) : null;
    } catch (_) {
        return null;
    }
}

function findPgBinary(binaryName) {
    const versions = ["19", "18", "17", "16", "15", "14", "13", "12", "11", "10"];
    const drives = ["C:", "D:", "E:"];

    const configuredBinDir = process.env.WEBLINE_PG_BIN;
    if (configuredBinDir) {
        const candidate = path.join(configuredBinDir, binaryName);
        if (fs.existsSync(candidate)) return candidate;
    }

    const serviceBinDir = getRegisteredWeblinePgBinDir();
    if (serviceBinDir) {
        const candidate = path.join(serviceBinDir, binaryName);
        if (fs.existsSync(candidate)) return candidate;
    }

    // The Webline installer keeps its private PostgreSQL installation next
    // to the backend executable rather than under Program Files.
    const appDirs = typeof process.pkg !== "undefined"
        ? [path.dirname(process.execPath)]
        : [path.resolve(__dirname, ".."), path.resolve(__dirname, "..", "..")];
    for (const appDir of appDirs) {
        const appLocalBinary = path.join(appDir, "PostgreSQL18", "bin", binaryName);
        if (fs.existsSync(appLocalBinary)) {
            return appLocalBinary;
        }
    }

    for (const drive of drives) {
        for (const ver of versions) {
            const candidate = path.join(drive, "Program Files", "PostgreSQL", ver, "bin", binaryName);
            if (fs.existsSync(candidate)) {
                return candidate;
            }
            const candidateX86 = path.join(drive, "Program Files (x86)", "PostgreSQL", ver, "bin", binaryName);
            if (fs.existsSync(candidateX86)) {
                return candidateX86;
            }
            const candidateDirect = path.join(drive, "PostgreSQL", ver, "bin", binaryName);
            if (fs.existsSync(candidateDirect)) {
                return candidateDirect;
            }
        }
    }
    return binaryName; // Fallback to PATH resolution
}

module.exports = { findPgBinary };
