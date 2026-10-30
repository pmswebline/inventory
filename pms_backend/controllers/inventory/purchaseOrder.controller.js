const audit = require('../../services/audit.service');
const { Op, Sequelize } = require('sequelize');
const { buildDocumentNumber } = require('../../services/numbering.service');

const normalizeItemStatus = (status, fallback = 'OPEN') => {
    const value = String(status || fallback).toUpperCase();
    return ['OPEN', 'PARTIAL', 'CLOSED'].includes(value) ? value : fallback;
};

exports.createPurchaseOrder = async (req, res) => {
    const t = await req.propertyDb.transaction();
    try {
        const outlet_id = req.user?.outlet_id;
        if (!outlet_id) {
            await t.rollback();
            return res.status(400).json({
                success: false,
                message: 'Missing outlet context'
            });
        }
        const user_id = req.user.user_id;

        const { po_no, manual_no, supplier_id, po_date, items } = req.body;
        const poNumber = await buildDocumentNumber(req.propertyDb, {
            outlet_id,
            outletCode: req.outlet_code || req.user?.outlet_code,
            module: 'PO',
            date: po_date,
            transaction: t
        });

        let total = 0;
        items.forEach(i => total += i.qty * i.rate);

        const po = await req.propertyDb.models.purchase_orders.create({
            outlet_id,
            po_no: poNumber.number,
            manual_no,
            supplier_id,
            po_date,
            total_amount: total,
            status: 'OPEN',
            approval_status: 'PENDING',
            created_by: user_id
        }, { transaction: t });

        for (const i of items) {
            await req.propertyDb.models.purchase_order_items.create({
                po_id: po.id,
                outlet_id,
                item_id: i.item_id,
                item_code: i.item_code,
                item_name: i.item_name,
                brand: i.brand,
                unit: i.unit,
                qty: i.qty,
                rate: i.rate,
                amount: i.qty * i.rate,
                department: i.department,
                tax: i.tax,
                status: normalizeItemStatus(i.status, 'OPEN')

            }, { transaction: t });
        }
        await req.propertyDb.models.system_notifications.create({
            outlet_id: req.user.outlet_id,
            module: 'PURCHASE',
            title: 'New Purchase Order',
            message: `PO #${po.id} created`,
            type: 'INFO',
            entity_id: po.id
        }, { transaction: t });

        await audit.log({
            req,
            module: 'PURCHASE_ORDER',
            action: 'CREATE',
            table: 'purchase_orders',
            recordId: po.id,
            newData: req.body
        });



        await t.commit();
        res.json({
            success: true,
            message: 'Purchase order created',
            data: {
                po_no: poNumber.number
            }
        });



    } catch (err) {
        await t.rollback();
        res.status(500).json({ success: false, error: err.message });
    }
};

exports.getPurchaseOrderReport = async (req, res) => {
    try {
        const outlet_id = req.user.outlet_id;

        const {
            from_date,
            to_date,
            supplier_id,
            status,
            search
        } = req.query;

        const where = { outlet_id };
        where.status = { [Op.ne]: 'CANCELLED' };


        if (from_date && to_date) {
            where.po_date = {
                [Op.between]: [from_date, to_date]
            };
        }


        if (supplier_id) {
            where.supplier_id = supplier_id;
        }


        if (status) {
            where.status = status;
        }


        if (search) {
            where.po_no = {
                [Op.iLike]: `%${search}%`
            };
        }

        const data = await req.propertyDb.models.purchase_orders.findAll({
            where,
            attributes: [
                'id',
                'po_no',
                'manual_no',
                'supplier_id',
                'po_date',
                'total_amount',
                'status',
                [Sequelize.col('supplier.supplier_name'), 'supplier_name']
            ],
            include: [
                {
                    model: req.propertyDb.models.supplier_master,
                    as: 'supplier',
                    attributes: []
                },
                {
                    model: req.propertyDb.models.purchase_order_items,
                    as: 'items',
                    attributes: ['qty', 'rate', 'tax']
                }
            ],
            order: [['po_date', 'DESC']]
        });

        const reportData = data.map(order => {
            const row = order.toJSON();
            const subtotal = Number(row.total_amount || 0);
            const taxAmount = (row.items || []).reduce((sum, item) =>
                sum + Number(item.qty || 0) * Number(item.rate || 0) *
                    Number(item.tax || 0) / 100, 0);
            return {
                ...row,
                subtotal,
                tax_amount: taxAmount,
                net_amount: subtotal + taxAmount
            };
        });

        res.json({
            success: true,
            data: reportData
        });

    } catch (err) {
        res.status(500).json({
            success: false,
            message: err.message
        });
    }
};



exports.getPurchaseOrderDetails = async (req, res) => {
    try {

        const po = await req.propertyDb.models.purchase_orders.findOne({
            where: {
                id: req.params.id,
                outlet_id: req.user.outlet_id
            },
            include: [
                {
                    model: req.propertyDb.models.purchase_order_items,
                    as: 'items'
                }
            ]
        });

        res.json({ success: true, data: po });

    } catch (err) {
        res.status(500).json({ success: false, message: err.message });
    }
};

exports.getPoByDate = async (req, res) => {
    try {
        const outlet_id = req.user.outlet_id;
        const { date } = req.query;

        const data = await req.propertyDb.models.purchase_orders.findAll({
            where: {
                outlet_id,
                po_date: date,
                status: {
                    [Op.ne]: 'CANCELLED'
                }
            },
            attributes: ['id', 'po_no', 'supplier_id', 'status'],
            include: [
                {
                    model: req.propertyDb.models.supplier_master,
                    as: 'supplier',
                    attributes: ['supplier_name']
                },
                {
                    model: req.propertyDb.models.users,
                    as: 'creator',
                    attributes: ['full_name', 'username']
                }
            ]
        });

        res.json({ success: true, data });

    } catch (err) {
        res.status(500).json({ success: false, message: err.message });
    }
};

exports.getPurchaseOrderForPrint = async (req, res) => {
    try {

        const po = await req.propertyDb.models.purchase_orders.findOne({
            where: {
                id: req.params.id,
                outlet_id: req.user.outlet_id
            },
            include: [
                {
                    model: req.propertyDb.models.purchase_order_items,
                    as: 'items'
                },
                {
                    model: req.propertyDb.models.supplier_master,
                    as: 'supplier'
                },
                {
                    model: req.propertyDb.models.users,
                    as: 'creator',
                    attributes: ['full_name', 'username']
                }
            ]
        });

        if (!po)
            return res.status(404).json({ success: false });

        await audit.log({
            req,
            module: 'PURCHASE_ORDER',
            action: 'REPRINT',
            table: 'purchase_orders',
            recordId: po.id
        });

        res.json({
            success: true,
            data: po
        });

    } catch (err) {

        res.status(500).json({
            success: false,
            message: err.message
        });

    }
};
exports.modifyPurchaseOrder = async (req, res) => {

    const t = await req.propertyDb.transaction();

    try {

        const po = await req.propertyDb.models.purchase_orders.findOne({
            where: {
                id: req.params.id,
                outlet_id: req.user.outlet_id
            }
        });

        if (!po)
            return res.status(404).json({ success: false });

        const { supplier_id, items } = req.body;

        let total = 0;

        for (const i of items) {
            total += i.qty * i.rate;
        }

        await po.update({
            supplier_id,
            total_amount: total
        }, { transaction: t });

        await req.propertyDb.models.purchase_order_items.destroy({
            where: { po_id: po.id },
            transaction: t
        });

        for (const i of items) {
            await req.propertyDb.models.purchase_order_items.create({
                po_id: po.id,
                outlet_id: po.outlet_id,
                item_id: i.item_id,
                item_code: i.item_code,
                item_name: i.item_name,
                brand: i.brand,
                unit: i.unit,
                qty: i.qty,
                rate: i.rate,
                tax: i.tax || 0,
                amount: i.qty * i.rate,
                department: i.department,
                status: normalizeItemStatus(i.status, 'OPEN')
            }, { transaction: t });
        }

        await audit.log({
            req,
            module: 'PURCHASE_ORDER',
            action: 'MODIFY',
            table: 'purchase_orders',
            recordId: po.id
        });

        await req.propertyDb.models.system_notifications.create({
            outlet_id: req.user.outlet_id,
            module: 'PURCHASE',
            title: 'Purchase Order Modified',
            message: `PO #${po.id} was modified`,
            type: 'WARNING',
            entity_id: po.id
        }, { transaction: t });

        await t.commit();

        res.json({
            success: true,
            message: 'Purchase order updated'
        });

    } catch (err) {

        await t.rollback();

        res.status(500).json({
            success: false,
            message: err.message
        });

    }
};


exports.listPurchaseOrders = async (req, res) => {
    try {
        const data = await req.propertyDb.models.purchase_orders.findAll({
            where: {
                outlet_id: req.user.outlet_id,
                approval_status: 'APPROVED',
                status: {
                    [Op.ne]: 'CLOSED'
                }
            },
            order: [['created_at', 'DESC']]
        });

        res.json({ success: true, data });

    } catch (err) {
        res.status(500).json({
            success: false,
            message: err.message
        });
    }
};

exports.listPurchaseOrdersForApproval = async (req, res) => {
    try {
        const outlet_id = req.user.outlet_id;
        const { status, from_date, to_date } = req.query;

        const where = { outlet_id };

        if (status) {
            where.approval_status = status.toUpperCase();
        }

        if (from_date && to_date) {
            where.po_date = {
                [Op.between]: [from_date, to_date]
            };
        }

        const data = await req.propertyDb.models.purchase_orders.findAll({
            where,
            order: [['po_date', 'DESC']],
            include: [
                {
                    model: req.propertyDb.models.purchase_order_items,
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

exports.updatePurchaseOrderApproval = async (req, res) => {
    const t = await req.propertyDb.transaction();
    try {
        const { id } = req.params;
        const { approval_status } = req.body;
        const outlet_id = req.user.outlet_id;

        const po = await req.propertyDb.models.purchase_orders.findOne({
            where: { id, outlet_id }
        });

        if (!po) {
            return res.status(404).json({ success: false, message: 'PO not found' });
        }

        const nextStatus = String(approval_status || '').toUpperCase();
        if (!['APPROVED', 'REJECTED', 'PENDING'].includes(nextStatus)) {
            return res.status(400).json({ success: false, message: 'Invalid approval status' });
        }

        await po.update({ approval_status: nextStatus }, { transaction: t });

        await req.propertyDb.models.system_notifications.create({
            outlet_id: req.user.outlet_id,
            module: 'PURCHASE',
            title: `PO ${nextStatus}`,
            message: `PO #${po.id} ${nextStatus.toLowerCase()}`,
            type: nextStatus === 'APPROVED' ? 'SUCCESS' : 'WARNING',
            entity_id: po.id
        }, { transaction: t });

        await t.commit();
        res.json({ success: true });
    } catch (err) {
        await t.rollback();
        res.status(500).json({ success: false, message: err.message });
    }
};

exports.getPurchaseOrder = async (req, res) => {
    const po = await req.propertyDb.models.purchase_orders.findOne({
        where: {
            id: req.params.id,
            outlet_id: req.user.outlet_id
        },
        include: [
            {
                model: req.propertyDb.models.purchase_order_items,
                as: 'items'
            }
        ]
    });

    if (!po) return res.status(404).json({ success: false });

    res.json({ success: true, data: po });
};

exports.updatePurchaseOrder = async (req, res) => {
    const po = await req.propertyDb.models.purchase_orders.findOne({
        where: {
            id: req.params.id,
            outlet_id: req.user.outlet_id
        }
    });
    if (!po || po.status !== 'OPEN')
        return res.status(400).json({ success: false, message: 'PO locked' });

    await po.update(req.body);

    await audit.log({
        req,
        module: 'PURCHASE_ORDER',
        action: 'UPDATE',
        table: 'purchase_orders',
        recordId: po.id
    });

    res.json({ success: true });
};
exports.closePurchaseOrder = async (req, res) => {
    const po = await req.propertyDb.models.purchase_orders.findOne({
        where: {
            id: req.params.id,
            outlet_id: req.user.outlet_id
        }
    });

    await po.update({ status: 'CLOSED' });

    await audit.log({
        req,
        module: 'PURCHASE_ORDER',
        action: 'CLOSE',
        table: 'purchase_orders',
        recordId: po.id
    });

    res.json({ success: true });
};

exports.cancelPurchaseOrder = async (req, res) => {
    const t = await req.propertyDb.transaction();
    try {
        const { id } = req.params;
        const outlet_id = req.user.outlet_id;

        const po = await req.propertyDb.models.purchase_orders.findOne({
            where: { id, outlet_id },
            transaction: t
        });

        if (!po) {
            await t.rollback();
            return res.status(404).json({ success: false, message: 'PO not found' });
        }

        const poStatus = String(po.status || '').toUpperCase();
        if (poStatus === 'CANCELLED') {
            await t.rollback();
            return res.status(400).json({
                success: false,
                message: 'Purchase order already cancelled'
            });
        }
        if (poStatus === 'CLOSED') {
            await t.rollback();
            return res.status(400).json({
                success: false,
                message: 'Closed purchase order cannot be cancelled'
            });
        }

        const receivedCount = await req.propertyDb.models.goods_receipts.count({
            where: {
                outlet_id,
                po_no: String(id),
                status: {
                    [Op.ne]: 'CANCELLED'
                }
            },
            transaction: t
        });

        if (receivedCount > 0) {
            await t.rollback();
            return res.status(400).json({
                success: false,
                message: 'Cannot cancel purchase order because items are already received.'
            });
        }

        const oldData = po.toJSON();
        await po.update({ status: 'CANCELLED' }, { transaction: t });

        await audit.log({
            req,
            module: 'PURCHASE_ORDER',
            action: 'CANCEL',
            table: 'purchase_orders',
            recordId: po.id,
            oldData,
            newData: po.toJSON()
        });

        await req.propertyDb.models.system_notifications.create({
            outlet_id,
            module: 'PURCHASE',
            title: 'Purchase Order Cancelled',
            message: `PO #${po.id} cancelled`,
            type: 'WARNING',
            entity_id: po.id
        }, { transaction: t });

        await t.commit();
        return res.json({ success: true, message: 'Purchase order cancelled' });
    } catch (err) {
        await t.rollback();
        return res.status(500).json({ success: false, message: err.message });
    }
};
