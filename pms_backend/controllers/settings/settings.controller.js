const audit = require('../../services/audit.service');
exports.getSettings = async (req, res) => {
    try {
        const outlet_id = req.user.outlet_id;

        const settings = await req.propertyDb.models.system_settings.findOne({
            where: { outlet_id }
        });

        // first time → defaults
        if (!settings) {
            console.log(outlet_id);
            return res.json({
                success: true,
                data: {
                    auto_reorder: true,
                    allow_negative_stock: false,
                    damage_approval_required: true,
                    enable_audit_log: true,
                    enable_notifications: true,
                    auto_print_on_save: false,
                    is_cloud_enabled: false
                }
            });

        }
        // console.log(settings);
        res.json({ success: true, data: settings });
    } catch (err) {
        res.status(500).json({ success: false, error: err.message });
    }
};

exports.saveSettings = async (req, res) => {
    const t = await req.propertyDb.transaction();

    try {
        const outlet_id = req.user.outlet_id;
        const user_id = req.user.id;

        const Model = req.propertyDb.models.system_settings;

        const existing = await Model.findOne({
            where: { outlet_id },
            transaction: t
        });

        const oldData = existing ? existing.toJSON() : null;

        const payload = {
            outlet_id,
            auto_reorder: req.body.auto_reorder,
            allow_negative_stock: req.body.allow_negative_stock,
            damage_approval_required: req.body.damage_approval_required,
            enable_audit_log: req.body.enable_audit_log,
            enable_notifications: req.body.enable_notifications ?? true,
            auto_print_on_save: req.body.auto_print_on_save,
            is_cloud_enabled: req.body.is_cloud_enabled
        };

        const [record] = await Model.upsert(payload, {
            transaction: t,
            returning: true
        });

        await audit.log({
            req,
            module: 'SYSTEM_SETTINGS',
            action: existing ? 'UPDATE' : 'CREATE',
            table: 'system_settings',
            recordId: record.id,
            old_data: oldData,
            new_data: record.toJSON(),
            outlet_id: req.user.outlet_id,
            user_id: req.user.id
        });


        await t.commit();
        res.json({ success: true, message: 'Settings saved successfully' });

    } catch (err) {
        await t.rollback();
        res.status(500).json({ success: false, error: err.message });
    }
};
