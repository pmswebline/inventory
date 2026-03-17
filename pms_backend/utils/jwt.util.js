const jwt = require("jsonwebtoken");
const loadConfig = require("../utils/decryptConfig");

const config = loadConfig();

exports.sign = (payload) => {
    return jwt.sign(payload, config.JWT_SECRET, {
        expiresIn: "1d"
    });
};

exports.verify = (token) => {
    return jwt.verify(token, config.JWT_SECRET);
};