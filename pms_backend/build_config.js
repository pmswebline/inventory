// build_config.js
const crypto = require('crypto');
const fs = require('fs');
const path = require('path');


const SECRET_PASSPHRASE = 'my-enterprise-inventory-secret-2026';

const SECRET_KEY = crypto.scryptSync(SECRET_PASSPHRASE, 'salt', 32);
const ALGORITHM = 'aes-256-cbc';


const rawConfig = {
    sheetId: "1hin_3BWT0VUBd0ffFGikStu57FV0iJv095rXUXcdThE",
    scriptUrl: "https://script.google.com/macros/s/AKfycbylsTMegl1Y06LzyUBOkWxZlG5O8CvnRF0mvTHlz0_6ABMvaRdBOv6UynQBgW7aM3-I/exec",
    emailId: "pmswebline@gmail.com",
    emailPass: "jntz unwd sjur tvcj",
    rootFolderId: "1IpOJRRkhmAu0WTVww2p5a0xsmMsgp0Ke"
};

function encrypt(data) {

    const iv = crypto.randomBytes(16);
    const cipher = crypto.createCipheriv(ALGORITHM, SECRET_KEY, iv);

    let encrypted = cipher.update(JSON.stringify(data), 'utf8', 'hex');
    encrypted += cipher.final('hex');

    return {
        iv: iv.toString('hex'),
        encryptedData: encrypted
    };
}

try {
    const encryptedPayload = encrypt(rawConfig);
    const outputPath = path.join(process.cwd(), 'sysConfig.enc');

    fs.writeFileSync(outputPath, JSON.stringify(encryptedPayload, null, 2));
    console.log(`✅ Success! Encrypted config generated at: ${outputPath}`);
    console.log(`Ship ONLY config.enc to the client. Do not ship this file.`);
} catch (e) {
    console.error("❌ Encryption failed:", e.message);
}