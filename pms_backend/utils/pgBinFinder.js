const fs = require("fs");
const path = require("path");

function findPgBinary(binaryName) {
    const versions = ["19", "18", "17", "16", "15", "14", "13", "12", "11", "10"];
    const drives = ["C:", "D:", "E:"];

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
