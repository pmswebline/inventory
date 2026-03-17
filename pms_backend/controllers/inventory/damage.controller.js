const audit = require('../../services/audit.service');
const { insertLedger } = require('../../services/stockLedger.service');

exports.createDamage = async (req, res) => {
    const t = await req.propertyDb.transaction();
    try {
        const { header, items } = req.body;

        let total = 0;

        const damage = await req.propertyDb.models.damage_headers.create({
            damage_no: header.damage_no,
            damage_date: header.damage_date,
            outlet_id: req.user.outlet_id,
            created_by: req.user.id,
            status: 'OPEN'
        }, { transaction: t });

        for (const row of items) {
            const amount = row.qty * row.rate;
            total += amount;

            await req.propertyDb.models.damage_items.create({
                damage_id: damage.id,
                item_id: row.item_id,
                qty: row.qty,
                rate: row.rate,
                remarks: row.remarks,
                amount
            }, { transaction: t });

            // STOCK LEDGER (OUT)

            await req.propertyDb.models.system_notifications.create({
                outlet_id: req.user.outlet_id,
                module: 'DAMAGE',
                title: 'Damage Item Entry',
                message: `Damage #${damage.id} recorded`,
                type: 'WARNING',
                entity_id: damage.id
            }, { transaction: t });


            await insertLedger({
                db: req.propertyDb,
                outlet_id: req.user.outlet_id,
                item_code: row.item_code,
                txn_date: header.damage_date,
                txn_type: 'DAMAGE',
                ref_no: header.damage_no,
                qty_out: row.qty,
                transaction: t
            });

        }

        await damage.update({ total_value: total }, { transaction: t });

        await audit.log({
            req,
            module: 'DAMAGE_CREATE',
            action: 'damage_headers',
            table: 'damage_headers',
            recordId: damage.id,
            newData: req.body
        });

        await t.commit();
        res.json({ success: true, damage_id: damage.id });
    } catch (e) {
        await t.rollback();
        res.status(500).json({ success: false, error: e.message });
    }
};

exports.updateDamageItem = async (req, res) => {
    const t = await req.propertyDb.transaction();

    try {
        const { qty, rate, remarks } = req.body;
        const item = await req.propertyDb.models.damage_items.findByPk(req.params.id);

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
    const damage = await req.propertyDb.models.damage_headers.findByPk(
        req.params.id,
        {
            include: [
                {
                    model: req.propertyDb.models.damage_items,
                    as: 'items'
                }
            ]
        }
    );

    if (!damage) {
        return res.status(404).json({ success: false });
    }

    res.json({ success: true, data: damage });
};



exports.deleteDamageItem = async (req, res) => {
    const t = await req.propertyDb.transaction();

    try {
        const item = await req.propertyDb.models.damage_items.findByPk(req.params.id);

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

    const last = await req.propertyDb.models.damage_headers.findOne({
        where: { outlet_id },
        order: [['id', 'DESC']]
    });

    const lastNo = last ? last.id : 0;

    res.json({
        success: true,
        data: {
            next_no: lastNo + 1,
            damage_no: `DMG-${String(lastNo + 1).padStart(4, '0')}`
        }
    });
};



