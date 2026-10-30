const audit = require('../../services/audit.service');
const { insertLedger } = require('../../services/stockLedger.service');
const { Op } = require('sequelize');
const { buildDocumentNumber } = require('../../services/numbering.service');

/**
 * Recalculate Weighted Average Rate (WAR) for affected items and store in item_master.rate
 * WAR = (opening_balance x opening_rate + SUM_grn(qty x rate)) / (opening_balance + SUM_grn_qty)
 */
async function updateWeightedAvgRate(db, outlet_id, itemCodes, transaction = null) {
    if (!itemCodes || itemCodes.length === 0) return;
    const uniqueCodes = [...new Set(itemCodes.filter(Boolean))];
    if (uniqueCodes.length === 0) return;

    const placeholders = uniqueCodes.map((_, i) => `:code${i}`).join(', ');
    const replacements = { outlet_id };
    uniqueCodes.forEach((c, i) => { replacements[`code${i}`] = c; });

    const queryOptions = { replacements };
    if (transaction) queryOptions.transaction = transaction;

    await db.query(`
        WITH grn_agg AS (
            SELECT
                im2.item_code,
                COALESCE(SUM(gri.qty), 0)            AS total_qty,
                COALESCE(SUM(gri.qty * gri.rate), 0) AS total_val
            FROM item_master im2
            LEFT JOIN goods_receipt_items gri
                ON gri.item_code = im2.item_code AND gri.outlet_id = im2.outlet_id
            LEFT JOIN goods_receipts gr
                ON gr.id = gri.grn_id AND gr.status != 'CANCELLED'
            WHERE im2.outlet_id = :outlet_id
              AND im2.item_code IN (${placeholders})
            GROUP BY im2.item_code
        )
        UPDATE item_master im
        SET rate = ROUND(
            CASE
                WHEN (COALESCE(im.opening_balance, 0) + ga.total_qty) > 0
                THEN (
                    (COALESCE(im.opening_balance, 0) * COALESCE(im.opening_rate, im.rate, 0))
                    + ga.total_val
                ) / (COALESCE(im.opening_balance, 0) + ga.total_qty)
                ELSE COALESCE(im.opening_rate, im.rate, 0)
            END, 2)
        FROM grn_agg ga
        WHERE im.item_code = ga.item_code
          AND im.outlet_id = :outlet_id;
    `, queryOptions);
}

const normalizeItemStatus = (status, fallback = 'CLOSED') => {
    const value = String(status || fallback).toUpperCase();
    return ['OPEN', 'PARTIAL', 'CLOSED'].includes(value) ? value : fallback;
};

const deriveHeaderStatus = (items = [], fallback = 'OPEN') => {
    if (!items.length) {
        return fallback;
    }

    const statuses = items.map((item) => normalizeItemStatus(item.status, fallback));

    if (statuses.every((itemStatus) => itemStatus === 'CLOSED')) {
        return 'CLOSED';
    }

    if (statuses.every((itemStatus) => itemStatus === 'OPEN')) {
        return 'OPEN';
    }

    return 'PARTIAL';
};

exports.createReceiving = async (req, res) => {
    const t = await req.propertyDb.transaction();

    try {
        const outlet_id = req.user.outlet_id;
        const user_id = req.user.id;

        const {
            grn_no,
            manual_no,
            po_no,
            supplier_id,
            receipt_date,
            supplier_bill_no,
            items
        } = req.body;

        const grnNumber = await buildDocumentNumber(req.propertyDb, {
            outlet_id,
            outletCode: req.outlet_code || req.user?.outlet_code,
            module: 'RECEIVING',
            date: receipt_date,
            transaction: t
        });

        const receiptStatus = deriveHeaderStatus(items, 'CLOSED');

        let total = 0, gst = 0;

        items.forEach(i => {
            total += i.qty * i.rate;
            gst += (i.qty * i.rate) * i.tax / 100;
        });

        const netAmount = total + gst;

        // 1. CREATE GRN
        const grn = await req.propertyDb.models.goods_receipts.create({
            outlet_id,
            grn_no: grnNumber.number,
            manual_no,
            po_no,
            supplier_id,
            receipt_date,
            supplier_bill_no,
            total_amount: total,
            total_gst: gst,
            net_amount: netAmount,
            status: receiptStatus,
            created_by: user_id
        }, { transaction: t });

        // 2. GRN ITEMS + STOCK LEDGER
        for (const i of items) {
            await req.propertyDb.models.goods_receipt_items.create({
                grn_id: grn.id,
                outlet_id,
                item_id: i.item_id,
                item_code: i.code || i.item_code,
                item_name: i.name || i.item_name,
                brand: i.brand,
                unit: i.unit,
                qty: i.qty,
                rate: i.rate,
                tax: i.tax,
                amount: i.qty * i.rate,
                gst_amount: (i.qty * i.rate) * (i.tax || 0) / 100,
                ...(i.expiry_date !== undefined ? { expiry_date: i.expiry_date } : {}),
                status: normalizeItemStatus(i.status, 'CLOSED')
            }, { transaction: t });

            await insertLedger({
                db: req.propertyDb,
                outlet_id,
                item_code: i.code || i.item_code,
                txn_date: receipt_date,
                txn_type: 'IN',
                ref_no: grnNumber.number,
                qty_in: i.qty,
                transaction: t
            });
        }

        // 3. CREATE SUPPLIER BILL (UNPAID)
        await req.propertyDb.models.supplier_bills.create({
            outlet_id,
            supplier_id,
            bill_no: supplier_bill_no,
            bill_date: receipt_date,
            bill_amount: netAmount,
            paid_amount: 0,
            status: 'UNPAID'
        }, { transaction: t });

        if (po_no && po_no.toString().trim() !== '') {
            for (const i of items) {
                await req.propertyDb.models.purchase_order_items.update(
                    { status: normalizeItemStatus(i.status, 'CLOSED') },
                    {
                        where: {
                            po_id: po_no,
                            item_id: i.item_id
                        },
                        transaction: t
                    }
                );
            }

            const poItems = await req.propertyDb.models.purchase_order_items.findAll({
                where: { po_id: po_no },
                attributes: ['status'],
                transaction: t
            });

            const poStatus = deriveHeaderStatus(
                poItems.map((item) => item.toJSON()),
                'OPEN'
            );

            await req.propertyDb.models.purchase_orders.update(
                { status: poStatus },
                {
                    where: {
                        id: po_no,
                        outlet_id
                    },
                    transaction: t
                }
            );
        }

        // 4. AUTO UPDATE WEIGHTED AVERAGE RATE ON ITEM MASTER
        const itemCodes_create = items.map(i => i.code || i.item_code).filter(Boolean);
        await updateWeightedAvgRate(req.propertyDb, outlet_id, itemCodes_create, t);

        await audit.log({
            req,
            module: 'RECEIVING',
            action: 'CREATE',
            table: 'goods_receipts',
            recordId: grn.id,
            newData: req.body
        });

        await t.commit();

        res.json({
            success: true,
            message: 'Stock received & supplier bill created',
            data: {
                grn_no: grnNumber.number
            }
        });

    } catch (err) {
        console.error("FULL ERROR:", err);

        if (err.errors) {
            console.error("VALIDATION DETAILS:");
            err.errors.forEach(e => {
                console.error("Field:", e.path);
                console.error("Message:", e.message);
                console.error("Value:", e.value);
            });
        }

        await t.rollback();

        res.status(500).json({
            success: false,
            error: err.message,
            details: err.errors || null
        });
    }
};

exports.updateReceivingItem = async (req, res) => {
    const t = await req.propertyDb.transaction();

    try {
        const { qty, rate, tax, expiry_date, status } = req.body;

        const item = await req.propertyDb.models.goods_receipt_items.findOne({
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

        await item.update({
            qty,
            rate,
            tax,
            amount: qty * rate,
            gst_amount: (qty * rate) * tax / 100,
            expiry_date,
            status: normalizeItemStatus(status, item.status || 'CLOSED')
        }, { transaction: t });

        // STOCK LEDGER ADJUSTMENT
        if (diffQty !== 0) {
            if (diffQty > 0) {
                // MORE RECEIVED -> STOCK IN
                await req.propertyDb.models.stock_ledger.create({
                    outlet_id: item.outlet_id,
                    item_code: item.item_code,
                    txn_date: new Date(),
                    txn_type: 'GRN_UPDATE',
                    ref_no: `GRN-UPD-${item.grn_id}`,
                    qty_in: diffQty,
                    qty_out: 0
                }, { transaction: t });
            } else {
                // LESS RECEIVED -> STOCK OUT (REVERSAL)
                await req.propertyDb.models.stock_ledger.create({
                    outlet_id: item.outlet_id,
                    item_code: item.item_code,
                    txn_date: new Date(),
                    txn_type: 'GRN_REVERSE',
                    ref_no: `GRN-UPD-${item.grn_id}`,
                    qty_in: 0,
                    qty_out: Math.abs(diffQty)
                }, { transaction: t });
            }
        }

        // AUTO UPDATE WEIGHTED AVERAGE RATE ON ITEM MASTER
        await updateWeightedAvgRate(req.propertyDb, item.outlet_id, [item.item_code], t);

        await t.commit();

        await audit.log({
            req,
            module: 'RECEIVING',
            action: 'UPDATE_ITEM',
            table: 'goods_receipt_items',
            recordId: item.id,
            oldData: { qty: oldQty },
            newData: { qty }
        });

        res.json({ success: true });

    } catch (err) {
        await t.rollback();
        res.status(500).json({ success: false, error: err.message });
    }
};

exports.modifyReceiving = async (req, res) => {
    const t = await req.propertyDb.transaction();

    try {
        const { id } = req.params;
        const { supplier_id, items } = req.body;
        const outlet_id = req.user.outlet_id;

        const grn = await req.propertyDb.models.goods_receipts.findOne({
            where: { id, outlet_id }
        });

        if (!grn) {
            return res.status(404).json({ success: false });
        }

        if (grn.status === 'CANCELLED') {
            return res.status(400).json({
                success: false,
                message: 'GRN cancelled'
            });
        }

        // UPDATE SUPPLIER
        await grn.update(
            { supplier_id },
            { transaction: t }
        );

        let total = 0;
        let gst = 0;

        for (const i of items) {
            const item = await req.propertyDb.models.goods_receipt_items.findOne({
                where: {
                    id: i.id,
                    grn_id: grn.id,
                    outlet_id
                }
            });

            if (!item) continue;

            const oldQty = item.qty;
            const diffQty = i.qty - oldQty;

            // UPDATE ITEM
            await item.update({
                qty: i.qty,
                rate: i.rate,
                amount: i.qty * i.rate,
                gst_amount: (i.qty * i.rate) * (i.tax || 0) / 100,
                ...(i.expiry_date !== undefined ? { expiry_date: i.expiry_date } : {})
            }, { transaction: t });

            // LEDGER ADJUSTMENT
            if (diffQty !== 0) {
                if (diffQty > 0) {
                    await insertLedger({
                        db: req.propertyDb,
                        outlet_id,
                        item_code: item.item_code,
                        txn_date: new Date(),
                        txn_type: 'GRN_MODIFY_IN',
                        ref_no: grn.grn_no,
                        qty_in: diffQty,
                        transaction: t
                    });
                } else {
                    await insertLedger({
                        db: req.propertyDb,
                        outlet_id,
                        item_code: item.item_code,
                        txn_date: new Date(),
                        txn_type: 'GRN_MODIFY_OUT',
                        ref_no: grn.grn_no,
                        qty_out: Math.abs(diffQty),
                        transaction: t
                    });
                }
            }

            total += i.qty * i.rate;
            gst += (i.qty * i.rate) * (i.tax || 0) / 100;
        }

        const netAmount = total + gst;

        // UPDATE GRN TOTAL
        await grn.update({
            total_amount: total,
            total_gst: gst,
            net_amount: netAmount
        }, { transaction: t });

        const Bill = req.propertyDb.models.supplier_bills;
        const bill = await Bill.findOne({
            where: {
                bill_no: grn.supplier_bill_no,
                supplier_id: supplier_id
            },
            transaction: t
        });

        if (bill) {
            const totalPaid = Number(bill.paid_amount || 0);
            const totalBill = Number(netAmount);

            let status = 'UNPAID';
            if (totalPaid >= totalBill) {
                status = 'PAID';
            } else if (totalPaid > 0) {
                status = 'PARTIAL';
            }

            await req.propertyDb.models.supplier_bills.update({
                bill_amount: netAmount,
                status: status
            }, {
                where: {
                    bill_no: grn.supplier_bill_no,
                    supplier_id: supplier_id
                },
                transaction: t
            });
        }

        await req.propertyDb.models.system_notifications.create({
            outlet_id: req.user.outlet_id,
            module: 'RECEIVING',
            title: 'Receiving Modified',
            message: `GRN #${grn.grn_no} was modified`,
            type: 'WARNING',
            entity_id: 0
        }, { transaction: t });

        // AUTO UPDATE WEIGHTED AVERAGE RATE ON ITEM MASTER
        const grnItemsForWar = await req.propertyDb.models.goods_receipt_items.findAll({
            where: { grn_id: grn.id, outlet_id },
            attributes: ['item_code'],
            transaction: t
        });
        const itemCodes_mod = [...new Set(grnItemsForWar.map(x => x.item_code).filter(Boolean))];
        await updateWeightedAvgRate(req.propertyDb, outlet_id, itemCodes_mod, t);

        await t.commit();

        res.json({
            success: true,
            message: 'Receiving modified successfully'
        });

    } catch (err) {
        await t.rollback();
        res.status(500).json({
            success: false,
            error: err.message
        });
    }
};

exports.getReceivingByDate = async (req, res) => {
    try {
        const outlet_id = req.user.outlet_id;
        const { date } = req.query;

        if (!date) {
            return res.status(400).json({
                success: false,
                message: 'Date required'
            });
        }

        const data = await req.propertyDb.models.goods_receipts.findAll({
            where: {
                outlet_id,
                receipt_date: date,
                status: {
                    [require('sequelize').Op.ne]: 'CANCELLED'
                }
            },
            attributes: [
                'id',
                'grn_no',
                'supplier_id',
                'receipt_date'
            ],
            order: [['created_at', 'DESC']]
        });

        res.json({
            success: true,
            data
        });

    } catch (err) {
        res.status(500).json({
            success: false,
            error: err.message
        });
    }
};

exports.getReceivingDetails = async (req, res) => {
    try {
        const outlet_id = req.user.outlet_id;
        const { id } = req.params;

        const grn = await req.propertyDb.models.goods_receipts.findOne({
            where: { id, outlet_id },
            include: [
                {
                    model: req.propertyDb.models.goods_receipt_items,
                    as: 'items',
                    include: [{
                        model: req.propertyDb.models.item_master,
                        as: 'item_master',
                        attributes: ['item_name', 'item_code', 'brand', 'unit']
                    }]
                }
            ]
        });

        if (!grn) {
            return res.status(404).json({
                success: false,
                message: 'GRN not found'
            });
        }

        res.json({
            success: true,
            data: grn
        });

    } catch (err) {
        res.status(500).json({
            success: false,
            error: err.message
        });
    }
};

exports.deleteReceivingItem = async (req, res) => {
    const t = await req.propertyDb.transaction();

    try {
        const item = await req.propertyDb.models.goods_receipt_items.findOne({
            where: {
                id: req.params.id,
                outlet_id: req.user.outlet_id
            }
        });

        if (!item) {
            return res.status(404).json({ success: false });
        }

        // REVERSE STOCK
        await req.propertyDb.models.stock_ledger.create({
            outlet_id: item.outlet_id,
            item_code: item.item_code,
            txn_date: new Date(),
            txn_type: 'GRN_DELETE',
            ref_no: `GRN-DEL-${item.grn_id}`,
            qty_in: 0,
            qty_out: item.qty
        }, { transaction: t });

        await item.destroy({ transaction: t });

        // AUTO UPDATE WEIGHTED AVERAGE RATE ON ITEM MASTER
        await updateWeightedAvgRate(req.propertyDb, item.outlet_id, [item.item_code], t);

        await t.commit();

        await audit.log({
            req,
            module: 'RECEIVING',
            action: 'DELETE_ITEM',
            table: 'goods_receipt_items',
            recordId: item.id,
            oldData: item.toJSON()
        });

        res.json({ success: true });

    } catch (err) {
        await t.rollback();
        res.status(500).json({ success: false, error: err.message });
    }
};

exports.updateReceiving = async (req, res) => {
    const t = await req.propertyDb.transaction();

    try {
        const grn = await req.propertyDb.models.goods_receipts.findOne({
            where: {
                id: req.params.id,
                outlet_id: req.user.outlet_id
            }
        });

        if (!grn) {
            return res.status(404).json({ success: false });
        }

        const oldData = grn.toJSON();

        await grn.update(req.body, { transaction: t });
        await t.commit();

        await audit.log({
            req,
            module: 'RECEIVING',
            action: 'UPDATE',
            table: 'goods_receipts',
            recordId: grn.id,
            oldData,
            newData: grn.toJSON()
        });

        res.json({ success: true });

    } catch (err) {
        await t.rollback();
        res.status(500).json({ success: false, error: err.message });
    }
};

exports.cancelReceiving = async (req, res) => {
    const t = await req.propertyDb.transaction();

    try {
        const grn = await req.propertyDb.models.goods_receipts.findOne({
            where: {
                id: req.params.id,
                outlet_id: req.user.outlet_id
            },
            include: [{ model: req.propertyDb.models.goods_receipt_items }]
        });

        if (!grn) {
            return res.status(404).json({ success: false });
        }

        for (const item of grn.goods_receipt_items) {
            await req.propertyDb.models.stock_ledger.create({
                outlet_id: grn.outlet_id,
                item_code: item.item_code,
                txn_date: new Date(),
                txn_type: 'GRN_CANCEL',
                ref_no: grn.grn_no,
                qty_in: 0,
                qty_out: item.qty
            }, { transaction: t });
        }

        await grn.update({ status: 'CANCELLED' }, { transaction: t });

        // AUTO UPDATE WEIGHTED AVERAGE RATE ON ITEM MASTER
        const cancelledItemCodes = grn.goods_receipt_items.map(x => x.item_code).filter(Boolean);
        await updateWeightedAvgRate(req.propertyDb, grn.outlet_id, cancelledItemCodes, t);

        await t.commit();

        await audit.log({
            req,
            module: 'RECEIVING',
            action: 'CANCEL',
            table: 'goods_receipts',
            recordId: grn.id
        });

        res.json({ success: true, message: 'GRN cancelled successfully' });

    } catch (err) {
        await t.rollback();
        res.status(500).json({ success: false, error: err.message });
    }
};

exports.listReceiving = async (req, res) => {
    const data = await req.propertyDb.models.goods_receipts.findAll({
        where: { outlet_id: req.user.outlet_id },
        order: [['created_at', 'DESC']]
    });

    res.json({ success: true, data });
};

exports.getReceiving = async (req, res) => {
    const grn = await req.propertyDb.models.goods_receipts.findOne({
        where: {
            id: req.params.id,
            outlet_id: req.user.outlet_id
        },
        include: [{ model: req.propertyDb.models.goods_receipt_items }]
    });

    if (!grn) return res.status(404).json({ success: false });

    res.json({ success: true, data: grn });
};

exports.getNextGrnNo = async (req, res) => {
    try {
        const outlet_id = req.user.outlet_id;
        const preview = await buildDocumentNumber(req.propertyDb, {
            outlet_id,
            outletCode: req.outlet_code || req.user?.outlet_code,
            module: 'RECEIVING',
            date: req.query.date
        });

        res.json({
            success: true,
            data: {
                number: preview.number,
                next_no: preview.next_no
            }
        });

    } catch (err) {
        console.error(`[GRN_NUMBERING_ERROR] ${err.message}`);
        res.status(500).json({
            success: false,
            error: err.message
        });
    }
};