const audit = require('../../services/audit.service');
const { Op } = require('sequelize');

exports.getSettings = async (req, res) => {
    try {
        const outlet_id = req.user.outlet_id;

        const settings = await req.propertyDb.models.numbering_settings.findAll({
            where: { outlet_id }
        });

        res.json({ success: true, data: settings });
    } catch (err) {
        res.status(500).json({ success: false, error: err.message });
    }
};
exports.saveSettings = async (req, res) => {
    const t = await req.propertyDb.transaction();

    try {
        const outlet_id = req.user.outlet_id;
        const settings = req.body;

        const Model = req.propertyDb.models.numbering_settings;

        for (const s of settings) {
            const existing = await Model.findOne({
                where: {
                    outlet_id,
                    module: s.module,
                    start_date: s.start_date
                },
                transaction: t
            });

            const oldData = existing ? existing.toJSON() : null;
            let record;

            if (existing) {
                record = await existing.update({
                    start_no: s.start_no,
                    prefix: s.prefix,
                    postfix: s.postfix
                }, { transaction: t });
            } else {
                record = await Model.create({
                    outlet_id,
                    module: s.module,
                    start_date: s.start_date,
                    start_no: s.start_no,
                    prefix: s.prefix,
                    postfix: s.postfix
                }, { transaction: t });
            }

            await audit.log({
                req,
                module: 'NUMBERING_SETTINGS',
                action: existing ? 'UPDATE' : 'CREATE',
                table: 'numbering_settings',
                recordId: record.id,
                old_data: oldData,
                new_data: record.toJSON(),
                outlet_id: req.user.outlet_id,
                user_id: req.user.id
            });
        }

        await t.commit();

        res.json({ success: true, message: 'Numbering settings saved' });

    } catch (err) {
        await t.rollback();

        // --- ENHANCED VALIDATION DEBUGGING ---
        if (err.name === 'SequelizeValidationError' || err.name === 'SequelizeUniqueConstraintError') {
            // Extract the exact fields and reasons for the failure
            const detailedErrors = err.errors.map(e => ({
                field: e.path,
                message: e.message,
                provided_value: e.value
            }));

            console.error('[DB_VALIDATION_FAILED]', detailedErrors);

            return res.status(400).json({
                success: false,
                error: 'Database validation failed',
                details: detailedErrors // This will show you exactly what broke!
            });
        }

        // Standard error fallback
        res.status(400).json({ success: false, error: err.message });
    }
};

exports.getNextNumber = async (req, res) => {
    try {
        const outlet_id = req.user.outlet_id;
        const { module, date } = req.query;

        if (!module) {
            return res.status(400).json({ success: false, message: 'Module is required' });
        }
        const moduleMap = {
            'PO': { model: 'purchase_orders', dateCol: 'po_date' },
            'ISSUE': { model: 'issue_headers', dateCol: 'issue_date' },
            'REQUEST': { model: 'request_headers', dateCol: 'request_date' },
            'DAMAGE': { model: 'damage_headers', dateCol: 'damage_date' },
            'INDENT': { model: 'issue_headers', dateCol: 'issue_date' }
        };

        const config = moduleMap[module.toUpperCase()];

        if (!config) {
            return res.status(400).json({ success: false, message: `Invalid module: ${module}` });
        }

        const targetDate = date ? new Date(date) : new Date();
        targetDate.setHours(0, 0, 0, 0);

        const setting = await req.propertyDb.models.numbering_settings.findOne({
            where: {
                outlet_id,
                module: module.toUpperCase(),
                start_date: {
                    [Op.lte]: targetDate
                }
            },
            order: [['start_date', 'DESC']]
        });

        if (!setting) {
            return res.status(400).json({
                success: false,
                message: `Numbering setting not configured for ${module} on this date.`
            });
        }

        const countSinceReset = await req.propertyDb.models[config.model].count({
            where: {
                outlet_id,
                [config.dateCol]: {
                    [Op.gte]: setting.start_date
                }
            }
        });


        const nextNo = setting.start_no + countSinceReset;

        const prefix = setting.prefix ? setting.prefix.trim() : '';
        const postfix = setting.postfix ? setting.postfix.trim() : '';

        const number = `${prefix}${nextNo}${postfix}`;

        res.json({
            success: true,
            data: {
                number,
                next_no: nextNo
            }
        });

    } catch (error) {
        console.error(`[NUMBERING_GENERATOR_ERROR] ${error.message}`);
        res.status(500).json({ success: false, error: error.message });
    }
};