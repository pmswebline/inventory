const jwt = require('../utils/jwt.util');

module.exports = (req, res, next) => {
    const token = req.headers.authorization?.split(' ')[1];
    if (!token) return res.status(401).json({ success: false });

    const data = jwt.verify(token);
    req.user = data;
    req.outlet_id = data.outlet_id;
    req.outlet_code = data.outlet_code;
    next();
};
