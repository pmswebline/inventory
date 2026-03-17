const { Op } = require('sequelize');
const audit = require('../../services/audit.service');

exports.getSupplierBills = async (req, res) => {
    try {
        const outlet_id = req.user.outlet_id;
        const { fromDate, toDate, supplierId, status } = req.query;

        const where = { outlet_id };

        if (supplierId && supplierId !== '' && supplierId !== 'null') {
            where.supplier_id = Number(supplierId);
        }

        if (status && status !== '' && status !== 'null') {
            where.status = status;
        }

        if (fromDate && toDate) {
            where.bill_date = {
                [Op.between]: [fromDate, toDate]
            };
        }

        const bills = await req.propertyDb.models.supplier_bills.findAll({
            where,
            include: [{
                model: req.propertyDb.models.supplier_master,
                as: 'supplier',
                attributes: ['supplier_name']
            }],
            order: [['bill_date', 'DESC']]
        });

        console.log("BILLS LENGTH:", bills.length);

        const totalPurchase = bills.reduce(
            (s, b) => s + Number(b.bill_amount), 0
        );

        const totalPaid = bills.reduce(
            (s, b) => s + Number(b.paid_amount), 0
        );

        const totalUnpaid = bills.reduce(
            (s, b) =>
                s + (Number(b.bill_amount) - Number(b.paid_amount)), 0
        );

        res.json({
            success: true,
            summary: {
                totalPurchase,
                totalPaid,
                totalUnpaid
            },
            data: bills
        });

    } catch (err) {
        console.error(err);
        res.status(500).json({
            success: false,
            error: err.message
        });
    }
};

exports.paySupplierBill = async (req, res) => {
    const t = await req.propertyDb.transaction();

    try {
        const outlet_id = req.user.outlet_id;

        const { bill_id, amount } = req.body;

        const Bill = req.propertyDb.models.supplier_bills;

        const bill = await Bill.findOne({
            where: { id: bill_id, outlet_id },
            transaction: t
        });

        if (!bill) {
            await t.rollback();
            return res.status(404).json({ success: false });
        }

        const balance = bill.bill_amount - bill.paid_amount;

        if (amount <= 0 || amount > balance) {
            await t.rollback();
            return res.status(400).json({
                message: 'Invalid payment amount'
            });
        }

        const oldBillData = bill.toJSON();

        bill.paid_amount =
            Number(bill.paid_amount) + Number(amount);


        const totalPaid = Number(bill.paid_amount);
        const totalBill = Number(bill.bill_amount);

        bill.status =
            totalPaid >= totalBill
                ? 'PAID'
                : totalPaid > 0
                    ? 'PARTIAL'
                    : 'UNPAID';
        console.log("Before Save:", bill.paid_amount);

        await bill.save({ transaction: t });
        console.log("After Save:", bill.paid_amount);

        await audit.log({
            req,
            module: 'SUPPLIER_PAYMENT',
            action: 'PAY',
            table: 'supplier_bills',
            recordId: bill.id,
            old_data: oldBillData,
            new_data: bill.toJSON(),
            outlet_id: req.user.outlet_id,
            user_id: req.user.id
        });

        await t.commit();

        res.json({ success: true });

    } catch (err) {

        if (!t.finished) {
            await t.rollback();
        }

        res.status(500).json({
            success: false,
            error: err.message
        });
    }
};


exports.getBillPayments = async (req, res) => {
    try {
        const outlet_id = req.user.outlet_id;
        const billId = req.params.billId;

        const payments = await req.propertyDb.models.supplier_payments.findAll({
            where: { bill_id: billId, outlet_id },
            order: [['payment_date', 'ASC']]
        });

        res.json({ success: true, data: payments });
    } catch (err) {
        res.status(500).json({ success: false, error: err.message });
    }
};
