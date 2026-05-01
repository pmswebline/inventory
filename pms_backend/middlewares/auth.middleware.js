const jwt = require('../utils/jwt.util');

module.exports = (req, res, next) => {

    try {
        const authHeader = req.headers.authorization;
        if (!authHeader || !authHeader.startsWith("Bearer ")) {
            return res.status(401).json({
                error: "MISSING_TOKEN",
                message: "No token provided. Please log in."
            });
        }
        const token = req.headers.authorization?.split(' ')[1];

        const data = jwt.verify(token);
        req.user = data;
        req.outlet_id = data.outlet_id;
        req.outlet_code = data.outlet_code;
        next();

    } catch (error) {
        if (error.name === "TokenExpiredError") {
            return res.status(401).json({
                error: "SESSION_EXPIRED",
                message: "Your session has expired. Please log in again."
            });
        } else if (error.name === "JsonWebTokenError") {
            return res.status(401).json({
                error: "INVALID_TOKEN",
                message: "Invalid session signature. Please log in again."
            });
        } else {
            return res.status(401).json({
                error: "UNAUTHORIZED",
                message: "Authentication failed."
            });
        }
    }
};
