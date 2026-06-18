module.exports = async (req, res, next) => {
    // resolved at login time; refuse to continue if the outlet scope is missing
    if (!req.user?.outlet_id) {
        return res.status(400).json({
            success: false,
            message: 'Missing outlet context'
        });
    }

    req.outlet_id = req.user.outlet_id;
    req.propertyDb = getPropertyDb(req.user.property_db);
    next();
};
