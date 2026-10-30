const audit = require('../../services/audit.service');
const { insertLedger } = require('../../services/stockLedger.service');

exports.getGrnsByDate = async (req, res) => {
    const { date } = req.query;
    const outlet_id = req.user.outlet_id;

    if (!date) {
        return res.status(400).json({ success: false, message: 'Date required' });
    }

    const grns = await req.propertyDb.models.goods_receipts.findAll({
        where: { outlet_id, receipt_date: date },
        attributes: ['id', 'grn_no', 'supplier_id', 'receipt_date']
    });

    res.json({ success: true, data: grns });
};

exports.getGrnItems = async (req, res) => {
    const { grnId } = req.params;

    const [items] = await req.propertyDb.query(
        `
        SELECT
          gri.id,
          COALESCE(gri.item_id, im.id) AS item_id,
          im.item_code,
          im.item_name,
          COALESCE(gri.brand, im.brand, '') AS brand,
          im.unit,
          gri.qty,
          gri.rate,
          gri.tax
        FROM goods_receipt_items gri
        JOIN goods_receipts gr ON gr.id = gri.grn_id
        LEFT JOIN item_master im
          ON im.item_code = gri.item_code
          AND im.outlet_id = gr.outlet_id
        WHERE gri.grn_id = :grn_id
          AND gr.outlet_id = :outlet_id
        `,
        {
            replacements: { grn_id: grnId, outlet_id: req.user.outlet_id }
        }
    );

    res.json({ success: true, data: items });
};

exports.getSupplierReturnedQty = async (req, res) => {
    const sum =
        await req.propertyDb.models.supplier_return_items.sum('qty', {
            where: { grn_item_id: req.params.grnItemId }
        }) || 0;

    res.json({
        success: true,
        data: { returned_qty: sum }
    });
};

exports.saveSupplierReturn = async (req, res) => {
    const t = await req.propertyDb.transaction();
    try {
        const { grn_id, return_date, items } = req.body;
        const outlet_id = req.user.outlet_id;
        const user_id = req.user.id;

        const grn = await req.propertyDb.models.goods_receipts.findOne({
            where: {
                id: grn_id,
                outlet_id
            }
        });
        if (!grn) {
            return res.status(404).json({ success: false, message: 'GRN not found' });
        }

        const header = await req.propertyDb.models.supplier_return_headers.create({
            return_no: `SRET-${Date.now()}`,
            grn_id,
            supplier_id: grn.supplier_id,
            return_date,
            outlet_id,
            created_by: user_id,
            status: 'OPEN'
        }, { transaction: t });

        for (const it of items) {
            const grnItem = await req.propertyDb.models.goods_receipt_items.findOne({
                where: {
                    id: it.grn_item_id,
                    outlet_id
                }
            });

            if (!grnItem) {
                throw new Error('Invalid GRN item');
            }

            const returnedSum = await req.propertyDb.models.supplier_return_items.sum('qty', {
                where: { grn_item_id: it.grn_item_id }
            }) || 0;

            const remainingQty = grnItem.qty - returnedSum;
            if (it.qty > remainingQty) {
                throw new Error(`Return qty exceeds allowed. Remaining: ${remainingQty}`);
            }

            await req.propertyDb.models.supplier_return_items.create({
                return_id: header.id,
                grn_item_id: it.grn_item_id,
                outlet_id,
                item_id: it.item_id,
                item_code: it.item_code,
                qty: it.qty,
                rate: it.rate,
                remarks: it.remarks
            }, { transaction: t });

            await insertLedger({
                db: req.propertyDb,
                outlet_id: outlet_id,
                item_code: it.item_code,
                txn_date: return_date,
                txn_type: 'SUPPLIER_RETURN',
                ref_no: header.return_no,
                qty_out: it.qty,
                transaction: t
            });
        }

        await req.propertyDb.models.system_notifications.create({
            outlet_id: outlet_id,
            module: 'SUPPLIER_RETURN',
            title: 'Supplier Return',
            message: `Return #${header.return_no} recorded`,
            type: 'SUCCESS',
            entity_id: header.id
        }, { transaction: t });

        await audit.log({
            req,
            module: 'SUPPLIER_RETURN',
            action: 'RETURN_ITEMS',
            table: 'supplier_return_headers',
            recordId: header.id,
            newData: req.body
        });

        await t.commit();
        res.json({ success: true, message: 'Supplier return saved successfully' });
    } catch (err) {
        await t.rollback();
        res.status(500).json({ success: false, error: err.message });
    }
};
