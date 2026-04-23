const { Op } = require('sequelize');

const MODULE_CONFIG = {
    PO: { model: 'purchase_orders', dateCol: 'po_date' },
    RECEIVING: { model: 'goods_receipts', dateCol: 'receipt_date' },
    ISSUE: { model: 'issue_headers', dateCol: 'issue_date' },
    DAMAGE: { model: 'damage_headers', dateCol: 'damage_date' },
    REQUEST: { model: 'request_headers', dateCol: 'request_date' }
};

const MODULE_ALIASES = {
    INDENT: 'ISSUE'
};

function normalizeModule(module) {
    const key = String(module || '').trim().toUpperCase();
    return MODULE_ALIASES[key] || key;
}

function getModuleCandidates(module) {
    const normalized = normalizeModule(module);
    if (normalized === 'ISSUE') {
        return ['ISSUE', 'INDENT'];
    }
    return [normalized];
}

function getFixedOutletPrefix(outletCode) {
    const value = String(outletCode || '').trim();
    return value ? `${value}-` : '';
}

async function findNumberingSetting(db, outlet_id, module, date, transaction = null) {
    const candidates = getModuleCandidates(module);
    const targetDate = date ? new Date(date) : new Date();
    targetDate.setHours(0, 0, 0, 0);

    return db.models.numbering_settings.findOne({
        where: {
            outlet_id,
            module: {
                [Op.in]: candidates
            },
            start_date: {
                [Op.lte]: targetDate
            }
        },
        order: [['start_date', 'DESC']],
        transaction
    });
}

async function buildDocumentNumber(db, { outlet_id, outletCode, module, date, transaction = null }) {
    const normalizedModule = normalizeModule(module);
    const config = MODULE_CONFIG[normalizedModule];

    if (!config) {
        throw new Error(`Invalid numbering module: ${module}`);
    }

    const setting = await findNumberingSetting(db, outlet_id, normalizedModule, date, transaction);

    if (!setting) {
        throw new Error(`Numbering not configured for ${normalizedModule}`);
    }

    const countSinceReset = await db.models[config.model].count({
        where: {
            outlet_id,
            [config.dateCol]: {
                [Op.gte]: setting.start_date
            }
        },
        transaction
    });

    const nextNo = Number(setting.start_no) + Number(countSinceReset || 0);
    const prefix = String(setting.prefix || '').trim() || getFixedOutletPrefix(outletCode);
    const postfix = String(setting.postfix || '').trim();
    const number = `${prefix}${nextNo}${postfix}`;

    return {
        number,
        next_no: nextNo,
        setting,
        module: normalizedModule,
        prefix,
        postfix
    };
}

module.exports = {
    MODULE_CONFIG,
    MODULE_ALIASES,
    normalizeModule,
    getModuleCandidates,
    getFixedOutletPrefix,
    findNumberingSetting,
    buildDocumentNumber
};
