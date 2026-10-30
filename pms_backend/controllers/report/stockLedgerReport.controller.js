exports.getStockLedgerReport = async (req, res) => {
    try {
        const { from_date, to_date, search = '' } = req.query;
        const outlet_id = req.user.outlet_id;
        const hasDateRange = Boolean(from_date && to_date);

        const [rows] = await req.propertyDb.query(
            `
      SELECT
        sl.id,
        sl.txn_date,
        sl.item_code,
        COALESCE(im.item_name, sl.item_code) AS item_name,
        COALESCE(im.brand, '') AS brand,
        COALESCE(im.unit, '') AS unit,
        sl.txn_type,
        sl.ref_no,
        COALESCE(sl.qty_in, 0) AS qty_in,
        COALESCE(sl.qty_out, 0) AS qty_out,
        (COALESCE(sl.qty_in, 0) - COALESCE(sl.qty_out, 0)) AS net_qty,
        (
          COALESCE(im.opening_balance, 0)
          + SUM(COALESCE(sl.qty_in, 0) - COALESCE(sl.qty_out, 0))
            OVER (
              PARTITION BY sl.item_code
              ORDER BY sl.txn_date, sl.id
              ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
            )
        ) AS running_balance
      FROM stock_ledger sl
      LEFT JOIN item_master im
        ON im.outlet_id = sl.outlet_id
       AND im.item_code = sl.item_code
      WHERE sl.outlet_id = :outlet_id
        AND (
          :hasDateRange = false
          OR sl.txn_date BETWEEN :from_date AND :to_date
        )
        AND (
          sl.item_code ILIKE :search
          OR COALESCE(im.item_name, '') ILIKE :search
          OR COALESCE(sl.ref_no, '') ILIKE :search
          OR COALESCE(sl.txn_type, '') ILIKE :search
        )
      ORDER BY sl.txn_date DESC, sl.id DESC
      `,
            {
                replacements: {
                    outlet_id,
                    from_date: from_date || null,
                    to_date: to_date || null,
                    hasDateRange,
                    search: `%${search}%`
                }
            }
        );

        return res.json({ success: true, data: rows });
    } catch (err) {
        return res.status(500).json({
            success: false,
            message: 'Failed to generate stock ledger report'
        });
    }
};
