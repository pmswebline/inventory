exports.getSupplierReturnReport = async (req, res) => {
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
              srh.return_no,
              srh.return_date,
              gr.grn_no,
              sm.supplier_name AS supplier,
              im.item_name,
              COALESCE(im.brand, '') AS brand,
              sri.item_code,
              sri.qty,
              sri.rate,
              COALESCE(gri.tax, 0) AS tax,
              (sri.qty * sri.rate) AS amount,
              ((sri.qty * sri.rate) * COALESCE(gri.tax, 0) / 100) AS tax_amount,
              ((sri.qty * sri.rate) * (1 + COALESCE(gri.tax, 0) / 100)) AS net_amount,
              sri.remarks
            FROM supplier_return_headers srh
            JOIN supplier_return_items sri ON sri.return_id = srh.id
            LEFT JOIN goods_receipt_items gri ON gri.id = sri.grn_item_id
            JOIN goods_receipts gr ON gr.id = srh.grn_id
            JOIN supplier_master sm ON sm.id = srh.supplier_id
            JOIN item_master im ON im.id = sri.item_id
            WHERE srh.outlet_id = :outlet_id
              AND srh.return_date BETWEEN :from_date AND :to_date
              AND (
                im.item_name ILIKE :search
                OR sri.item_code ILIKE :search
                OR sm.supplier_name ILIKE :search
                OR gr.grn_no ILIKE :search
              )
            ORDER BY srh.return_date DESC, srh.return_no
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
            message: 'Failed to generate supplier return report'
        });
    }
};
