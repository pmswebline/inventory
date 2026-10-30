exports.auditReport = async (req, res) => {
    try {
        const outlet_id = Number(req.user?.outlet_id);
        if (!Number.isSafeInteger(outlet_id) || outlet_id <= 0) {
            return res.status(400).json({
                success: false,
                message: 'Missing outlet context'
            });
        }

        const logs = await req.propertyDb.models.audit_logs.findAll({
            where: { outlet_id },
            include: [{
                model: req.propertyDb.models.users,
                as: 'user',
                attributes: ['username', 'full_name']
            }],
            order: [['created_at', 'DESC']],
            limit: 500
        });

        return res.json({ success: true, data: logs });
    } catch (err) {
        return res.status(500).json({ success: false, message: err.message });
    }
};
