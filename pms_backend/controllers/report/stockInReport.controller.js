exports.getStockInReport = async (req, res) => {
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
        gr.id AS inwards_no,
        gr.receipt_date AS date,
        gr.grn_no,
        sm.supplier_name AS supplier,
        gr.supplier_bill_no AS supplier_bill,

        im.item_name,
        im.brand,
        im.unit,

        gri.rate,
        gri.qty,
        gri.tax AS gst

      FROM goods_receipts gr
      JOIN goods_receipt_items gri ON gri.grn_id = gr.id
      JOIN supplier_master sm ON sm.id = gr.supplier_id
      JOIN item_master im
        ON im.item_code = gri.item_code
       AND im.outlet_id = gr.outlet_id

      WHERE gr.outlet_id = :outlet_id
        AND gr.receipt_date BETWEEN :from_date AND :to_date
        AND (
          im.item_name ILIKE :search
          OR sm.supplier_name ILIKE :search
        )

      ORDER BY gr.id, im.item_name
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

        res.json({
            success: true,
            data: rows
        });

    } catch (err) {
        console.error(err);
        res.status(500).json({
            success: false,
            message: 'Failed to generate stock in report'
        });
    }
};
