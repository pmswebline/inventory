const { Op } = require('sequelize');

exports.getRequestReport = async (req, res) => {
    try {
        const outlet_id = req.user.outlet_id;

        const {
            from_date,
            to_date,
            status,
            department,
            search
        } = req.query;

        const where = { outlet_id };

        // ðŸ“… Date filter
        if (from_date && to_date) {
            where.request_date = {
                [Op.between]: [from_date, to_date]
            };
        }

        // ðŸ“Œ Status filter
        if (status) {
            where.status = status;
        }

        // ðŸ¢ Department filter
        if (department) {
            where.department = department;
        }

        // ðŸ”Ž Search by request no
        if (search) {
            where.request_no = {
                [Op.iLike]: `%${search}%`
            };
        }

        const headers = await req.propertyDb.models.request_headers.findAll({
            where,
            include: [
                {
                    model: req.propertyDb.models.request_items,
                    as: 'items',
                    include: [
                        {
                            model: req.propertyDb.models.item_master,
                            as: 'item_master',
                            attributes: ['item_name', 'brand']
                        }
                    ]
                }
            ],
            order: [['request_date', 'DESC']]
        });

        // ðŸ” Format response grouped by header
        const formatted = headers.map(h => {

            let totalQty = 0;
            let totalAmount = 0;
            let totalTax = 0;

            const items = h.items.map(i => {
                const amount = Number(i.qty) * Number(i.rate);
                const tax = Number(i.tax || 0);
                const taxAmount = amount * tax / 100;
                totalQty += Number(i.qty);
                totalAmount += amount;
                totalTax += taxAmount;

                return {
                    item_name: i.item_master?.item_name || '',
                    brand: i.item_master?.brand || '',
                    qty: Number(i.qty),
                    rate: Number(i.rate),
                    tax,
                    amount,
                    tax_amount: taxAmount,
                    net_amount: amount + taxAmount
                };
            });

            return {
                id: h.id,
                request_no: h.request_no,
                request_date: h.request_date,
                department: h.department,
                status: h.status,
                total_qty: totalQty,
                total_amount: totalAmount,
                total_tax: totalTax,
                net_amount: totalAmount + totalTax,
                items
            };
        });

        res.json({
            success: true,
            count: formatted.length,
            data: formatted
        });

    } catch (err) {
        res.status(500).json({
            success: false,
            message: err.message
        });
    }
};
