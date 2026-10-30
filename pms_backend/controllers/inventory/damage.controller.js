const audit = require('../../services/audit.service');
const { insertLedger } = require('../../services/stockLedger.service');
const { buildDocumentNumber } = require('../../services/numbering.service');

exports.createDamage = async (req, res) => {
    const t = await req.propertyDb.transaction();
    try {
        const { header, items } = req.body;
        const user_id = req.user.user_id || req.user.id;

        let total = 0;
        const damageNumber = await buildDocumentNumber(req.propertyDb, {
            outlet_id: req.user.outlet_id,
            outletCode: req.outlet_code || req.user?.outlet_code,
            module: 'DAMAGE',
            date: header.damage_date,
            transaction: t
        });

        const damage = await req.propertyDb.models.damage_headers.create({
            damage_no: damageNumber.number,
            damage_date: header.damage_date,
            outlet_id: req.user.outlet_id,
            created_by: user_id,
            status: 'OPEN',
            approval_status: 'PENDING'
        }, { transaction: t });

        for (const row of items) {
            const amount = row.qty * row.rate;
            total += amount;

            await req.propertyDb.models.damage_items.create({
                damage_id: damage.id,
                outlet_id: req.user.outlet_id,
                item_id: row.item_id,
                qty: row.qty,
                rate: row.rate,
                remarks: row.remarks,
                amount
            }, { transaction: t });
        }

        await damage.update({ total_value: total }, { transaction: t });

        await req.propertyDb.models.system_notifications.create({
            outlet_id: req.user.outlet_id,
            module: 'DAMAGE',
            title: 'Damage Pending Approval',
            message: `Damage #${damage.id} waiting for approval`,
            type: 'WARNING',
            entity_id: damage.id
        }, { transaction: t });

        await audit.log({
            req,
            module: 'DAMAGE_CREATE',
            action: 'damage_headers',
            table: 'damage_headers',
            recordId: damage.id,
            newData: req.body
        });

        await t.commit();
        res.json({
            success: true,
            damage_id: damage.id,
            data: {
                damage_no: damageNumber.number
            }
        });
    } catch (e) {
        await t.rollback();
        res.status(500).json({ success: false, error: e.message });
    }
};

exports.listDamageForApproval = async (req, res) => {
    try {
        const outlet_id = req.user.outlet_id;
        const { status, from_date, to_date } = req.query;

        const where = { outlet_id };

        if (status) {
            where.approval_status = status.toUpperCase();
        }

        if (from_date && to_date) {
            where.damage_date = {
                [require('sequelize').Op.between]: [from_date, to_date]
            };
        }

        const data = await req.propertyDb.models.damage_headers.findAll({
            where,
            order: [['damage_date', 'DESC']],
            include: [
                {
                    model: req.propertyDb.models.damage_items,
                    as: 'items',
                    include: [{
                        model: req.propertyDb.models.item_master,
                        as: 'item_master',
                        attributes: ['item_name', 'unit']
                    }]
                }
            ]
        });

        res.json({ success: true, data });
    } catch (err) {
        res.status(500).json({ success: false, message: err.message });
    }
};

exports.updateDamageApproval = async (req, res) => {
    const t = await req.propertyDb.transaction();
    try {
        const { id } = req.params;
        const { approval_status } = req.body;
        const outlet_id = req.user.outlet_id;

        const header = await req.propertyDb.models.damage_headers.findOne({
            where: { id, outlet_id },
            include: [
                {
                    model: req.propertyDb.models.damage_items,
                    as: 'items',
                    include: [
                        {
                            model: req.propertyDb.models.item_master,
                            as: 'item',
                            attributes: ['item_code']
                        }
                    ]
                }
            ]
        });

        if (!header) {
            return res.status(404).json({ success: false, message: 'Damage not found' });
        }

        const nextStatus = String(approval_status || '').toUpperCase();
        if (!['APPROVED', 'REJECTED', 'PENDING'].includes(nextStatus)) {
            return res.status(400).json({ success: false, message: 'Invalid approval status' });
        }

        if (nextStatus === 'APPROVED' && header.approval_status !== 'APPROVED') {
            for (const item of header.items || []) {
                const itemCode = item.item?.item_code;
                if (!itemCode) {
                    await t.rollback();
                    return res.status(400).json({
                        success: false,
                        message: 'Item code missing for approval'
                    });
                }

                const [result] = await req.propertyDb.query(`
                    SELECT
                      COALESCE(im.opening_balance, 0)
                      +
                      COALESCE(SUM(sl.qty_in - sl.qty_out), 0)
                      AS qty
                    FROM item_master im
                    LEFT JOIN stock_ledger sl
                      ON sl.item_code = im.item_code
                      AND sl.outlet_id = im.outlet_id
                    WHERE im.outlet_id = :outlet_id
                      AND im.item_code = :itemCode
                    GROUP BY im.opening_balance
                `, {
                    replacements: {
                        outlet_id,
                        itemCode
                    },
                    transaction: t
                });

                const available = result?.length ? Number(result[0].qty) : 0;
                if (available < Number(item.qty || 0)) {
                    await t.rollback();
                    return res.status(400).json({
                        success: false,
                        message: `Insufficient stock for ${itemCode}`
                    });
                }
            }

            for (const item of header.items || []) {
                await insertLedger({
                    db: req.propertyDb,
                    outlet_id,
                    item_code: item.item.item_code,
                    txn_date: header.damage_date,
                    txn_type: 'DAMAGE',
                    ref_no: header.damage_no,
                    qty_out: item.qty,
                    transaction: t
                });
            }
        }

        await header.update({ approval_status: nextStatus }, { transaction: t });

        await req.propertyDb.models.system_notifications.create({
            outlet_id: req.user.outlet_id,
            module: 'DAMAGE',
            title: `Damage ${nextStatus}`,
            message: `Damage #${header.id} ${nextStatus.toLowerCase()}`,
            type: nextStatus === 'APPROVED' ? 'SUCCESS' : 'WARNING',
            entity_id: header.id
        }, { transaction: t });

        await t.commit();
        res.json({ success: true });
    } catch (err) {
        await t.rollback();
        res.status(500).json({ success: false, message: err.message });
    }
};

exports.updateDamageItem = async (req, res) => {
    const t = await req.propertyDb.transaction();

    try {
        const { qty, rate, remarks } = req.body;
        const item = await req.propertyDb.models.damage_items.findOne({
            where: {
                id: req.params.id,
                outlet_id: req.user.outlet_id
            }
        });

        if (!item) {
            return res.status(404).json({ success: false, message: 'Item not found' });
        }

        const oldQty = item.qty;
        const diffQty = qty - oldQty;

        // ---------------- UPDATE DAMAGE ITEM ----------------
        await item.update(
            {
                qty,
                rate,
                remarks,
                amount: qty * rate
            },
            { transaction: t }
        );

        // ---------------- STOCK LEDGER ADJUSTMENT ----------------
        if (diffQty !== 0) {
            if (diffQty > 0) {
                // MORE DAMAGE → STOCK OUT
                await insertLedger({
                    db: req.propertyDb,
                    outlet_id: req.user.outlet_id,
                    item_code: item.item_code,
                    txn_date: new Date(),
                    txn_type: 'DAMAGE_UPDATE',
                    ref_no: `DMG-UPD-${item.damage_id}`,
                    qty_out: diffQty,
                    transaction: t
                });
            } else {
                // LESS DAMAGE → STOCK IN (REVERSAL)
                await insertLedger({
                    db: req.propertyDb,
                    outlet_id: req.user.outlet_id,
                    item_code: item.item_code,
                    txn_date: new Date(),
                    txn_type: 'DAMAGE_REVERSE',
                    ref_no: `DMG-UPD-${item.damage_id}`,
                    qty_in: Math.abs(diffQty),
                    transaction: t
                });
            }
        }

        await t.commit();

        await auditLog(req, {
            module: 'DAMAGE',
            action: 'UPDATE_ITEM',
            entity: 'damage_items',
            entity_id: item.id,
            old_data: { qty: oldQty },
            new_data: { qty }
        });

        res.json({ success: true });

    } catch (e) {
        await t.rollback();
        res.status(500).json({ success: false, error: e.message });
    }
};

exports.getDamage = async (req, res) => {
    const damage = await req.propertyDb.models.damage_headers.findOne({
        where: {
            id: req.params.id,
            outlet_id: req.user.outlet_id
        },
        include: [
            {
                model: req.propertyDb.models.damage_items,
                as: 'items'
            }
        ]
    });

    if (!damage) {
        return res.status(404).json({ success: false });
    }

    res.json({ success: true, data: damage });
};



exports.deleteDamageItem = async (req, res) => {
    const t = await req.propertyDb.transaction();

    try {
        const item = await req.propertyDb.models.damage_items.findOne({
            where: {
                id: req.params.id,
                outlet_id: req.user.outlet_id
            }
        });

        if (!item) {
            return res.status(404).json({ success: false });
        }

        // REVERSE STOCK
        await insertLedger({
            db: req.propertyDb,
            outlet_id: req.user.outlet_id,
            item_code: item.item_code,
            txn_date: new Date(),
            txn_type: 'DAMAGE_DELETE',
            ref_no: `DMG-DEL-${item.damage_id}`,
            qty_in: item.qty,
            transaction: t
        });

        await item.destroy({ transaction: t });

        await t.commit();

        await auditLog(req, {
            module: 'DAMAGE',
            action: 'DELETE_ITEM',
            entity: 'damage_items',
            entity_id: item.id,
            old_data: item.toJSON()
        });

        res.json({ success: true });

    } catch (e) {
        await t.rollback();
        res.status(500).json({ success: false, error: e.message });
    }
};

exports.getNextDamageNo = async (req, res) => {
    const outlet_id = req.user.outlet_id;
    const preview = await buildDocumentNumber(req.propertyDb, {
        outlet_id,
        outletCode: req.outlet_code || req.user?.outlet_code,
        module: 'DAMAGE'
    });

    res.json({
        success: true,
        data: {
            next_no: preview.next_no,
            damage_no: preview.number
        }
    });
};



