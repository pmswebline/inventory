const audit = require('../../services/audit.service');
const { Op } = require('sequelize');
const {
    MODULE_CONFIG,
    getFixedOutletPrefix,
    normalizeModule,
    buildDocumentNumber
} = require('../../services/numbering.service');

const SUPPORTED_MODULES = Object.keys(MODULE_CONFIG);

function getOutletPrefix(req) {
    return getFixedOutletPrefix(req.outlet_code || req.user?.outlet_code);
}

function normalizeSettingRow(setting, outletCode) {
    if (!setting) return setting;
    const row = typeof setting.toJSON === 'function' ? setting.toJSON() : { ...setting };
    row.module = normalizeModule(row.module);
    row.prefix = String(row.prefix || '').trim() || getFixedOutletPrefix(outletCode);
    return row;
}

exports.getSettings = async (req, res) => {
    try {
        const outlet_id = req.user.outlet_id;
        const outletCode = req.outlet_code || req.user?.outlet_code;

        const settings = await req.propertyDb.models.numbering_settings.findAll({
            where: {
                outlet_id,
                module: {
                    [Op.in]: [...SUPPORTED_MODULES, 'INDENT']
                }
            },
            order: [
                ['module', 'ASC'],
                ['start_date', 'DESC']
            ]
        });

        res.json({
            success: true,
            data: settings.map((setting) => normalizeSettingRow(setting, outletCode))
        });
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
            const normalizedModule = normalizeModule(s.module);
            const prefixValue = String(s.prefix || '').trim();
            const candidates = normalizedModule === 'ISSUE'
                ? ['ISSUE', 'INDENT']
                : [normalizedModule];

            if (!SUPPORTED_MODULES.includes(normalizedModule)) {
                throw new Error(`Invalid module: ${s.module}`);
            }
            if (!prefixValue) {
                throw new Error(`Prefix is required for module: ${normalizedModule}`);
            }

            const duplicatePrefix = await Model.findOne({
                where: {
                    outlet_id: {
                        [Op.ne]: outlet_id
                    },
                    prefix: prefixValue
                },
                transaction: t
            });

            if (duplicatePrefix) {
                throw new Error(`Prefix "${prefixValue}" is already used by another outlet.`);
            }

            const existing = await Model.findOne({
                where: {
                    outlet_id,
                    module: {
                        [Op.in]: candidates
                    },
                    start_date: s.start_date
                },
                transaction: t
            });

            const oldData = existing ? existing.toJSON() : null;
            let record;

            if (existing) {
                record = await existing.update({
                    module: normalizedModule,
                    start_no: s.start_no,
                    prefix: prefixValue,
                    postfix: s.postfix
                }, { transaction: t });
            } else {
                record = await Model.create({
                    outlet_id,
                    module: normalizedModule,
                    start_date: s.start_date,
                    start_no: s.start_no,
                    prefix: prefixValue,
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
        const outletCode = req.outlet_code || req.user?.outlet_code;
        const { module, date } = req.query;

        if (!module) {
            return res.status(400).json({ success: false, message: 'Module is required' });
        }
        const preview = await buildDocumentNumber(req.propertyDb, {
            outlet_id,
            outletCode,
            module,
            date
        });

        res.json({
            success: true,
            data: {
                number: preview.number,
                next_no: preview.next_no
            }
        });

    } catch (error) {
        console.error(`[NUMBERING_GENERATOR_ERROR] ${error.message}`);
        res.status(500).json({ success: false, error: error.message });
    }
};
