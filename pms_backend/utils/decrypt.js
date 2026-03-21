const crypto = require("crypto");
const fs = require("fs");
const path = require("path");
const { spawn } = require("child_process");

const ALGORITHM = "aes-256-cbc";
const SECRET = process.env.BACKUP_SECRET || "my_super_secret_key";

// Same key generation as your backup
function getKey() {
    return crypto.createHash("sha256").update(SECRET).digest();
}

/**
 * Reads the prepended IV, decrypts the file, and extracts the ZIP
 */
function decryptAndUnzip(encFilePath, zipFilePath) {
    return new Promise((resolve, reject) => {
        console.log("🔓 Decrypting backup file...");

        const key = getKey();
        const readStream = fs.createReadStream(encFilePath);

        // Wait for the stream to open so we can grab exactly 16 bytes
        readStream.once('readable', () => {
            // 1. Extract the 16-byte IV from the very beginning of the file
            const iv = readStream.read(16);
            if (!iv) {
                return reject(new Error("File is too small or corrupted; no IV found."));
            }

            // 2. Initialize the Decipher with the key and extracted IV
            const decipher = crypto.createDecipheriv(ALGORITHM, key, iv);
            const writeStream = fs.createWriteStream(zipFilePath);

            // 3. Pipe the REST of the file through the decipher
            readStream
                .pipe(decipher)
                .pipe(writeStream)
                .on("finish", () => {
                    console.log("✅ File decrypted to ZIP successfully!");

                    // 4. Extract the ZIP using tar (Windows 10/11 native)
                    console.log("📂 Extracting ZIP...");
                    const extract = spawn("tar", ["-xf", zipFilePath]);

                    extract.on("close", (code) => {
                        if (code === 0) {
                            console.log("✅ SQL file extracted successfully.");
                            resolve("backup.sql"); // The name of the file inside your zip
                        } else {
                            reject(new Error("Failed to extract zip file. Code: " + code));
                        }
                    });
                })
                .on("error", reject);
        });
    });
}

module.exports = { decryptAndUnzip };