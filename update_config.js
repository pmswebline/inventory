const crypto = require("crypto");
const fs = require("fs");
const path = require("path");

const SECRET = "PMS_INTERNAL_SECRET";

const [,, host, port, database, user, password] = process.argv;

if (!database || !user) {
    console.error("Usage: node update_config.js <host> <port> <database> <user> <password>");
    process.exit(1);
}

// Generate JWT Secret
const chars = 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
let jwtSecret = '';
for (let i = 0; i < 64; i++) {
    jwtSecret += chars[Math.floor(Math.random() * chars.length)];
}

const config = {
    db_host: host || "127.0.0.1",
    db_port: Number(port || 5432),
    db_database: database,
    db_user: user,
    db_password: password || "",
    JWT_SECRET: jwtSecret
};

// Encrypt AES-256-CBC
const key = crypto.createHash("sha256").update(SECRET).digest();
const iv = Buffer.alloc(16, 0);
const cipher = crypto.createCipheriv("aes-256-cbc", key, iv);
let encrypted = cipher.update(JSON.stringify(config));
encrypted = Buffer.concat([encrypted, cipher.final()]);

const targetPath = fs.existsSync(path.join("C:", "Inventory")) 
    ? path.join("C:", "Inventory", "config.enc") 
    : path.join(__dirname, "config.enc");

fs.writeFileSync(targetPath, encrypted);
console.log("SUCCESS: config.enc successfully updated for database: " + database + ", user: " + user + ", port: " + (port || 5432));
