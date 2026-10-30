exports.getExpiryReport = async (req, res) => {
    try {
        const { from_date, to_date, search = '' } = req.query;
        const outlet_id = req.user.outlet_id;

        if (!from_date || !to_date) {
            return res.status(400).json({
                success: false,
                message: 'from_date and to_date required'
            });
        }

        const [rows] = await req.propertyDb.query(
            `
            SELECT
              im.item_code,
              im.item_name,
              COALESCE(im.brand, '') AS brand,
              im.unit,
              gri.expiry_date,
              SUM(gri.qty) AS received_qty,
              COALESCE(im.opening_balance, 0)
                + COALESCE(sl.qty, 0) AS available_qty,
              (gri.expiry_date - CURRENT_DATE) AS days_left
            FROM goods_receipt_items gri
            JOIN goods_receipts gr ON gr.id = gri.grn_id
            JOIN item_master im
              ON im.item_code = gri.item_code
             AND im.outlet_id = gr.outlet_id
            LEFT JOIN (
              SELECT item_code, outlet_id, SUM(qty_in - qty_out) AS qty
              FROM stock_ledger
              GROUP BY item_code, outlet_id
            ) sl ON sl.item_code = im.item_code AND sl.outlet_id = im.outlet_id
            WHERE gr.outlet_id = :outlet_id
              AND gri.expiry_date IS NOT NULL
              AND gri.expiry_date BETWEEN :from_date AND :to_date
              AND (
                im.item_name ILIKE :search
                OR im.item_code ILIKE :search
              )
            GROUP BY im.item_code, im.item_name, im.brand, im.unit, gri.expiry_date, im.opening_balance, sl.qty
            ORDER BY gri.expiry_date ASC, im.item_name
            `,
            {
                replacements: {
                    outlet_id,
                    from_date,
                    to_date,
                    search: `%${search}%`
                }
            }
        );

        res.json({ success: true, data: rows });
    } catch (err) {
        console.error(err);
        res.status(500).json({
            success: false,
            message: 'Failed to generate expiry report'
        });
    }
};
