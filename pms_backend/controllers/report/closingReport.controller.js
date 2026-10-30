exports.getClosingReport = async (req, res) => {
  try {
    const outlet_id = req.user.outlet_id;
    const { from_date, to_date } = req.query;

    const startDate = from_date || new Date().toISOString().substring(0, 10);
    const endDate = to_date || startDate;

    const [rows] = await req.propertyDb.query(`
      SELECT
        im.item_group AS "group",
        im.item_name  AS name,
        COALESCE(im.brand, '') AS brand,
        im.unit       AS unit,
        COALESCE(im.rate, 0) AS "avgRate",

        /* Opening Balance (Before from_date) */
        (
          COALESCE(im.opening_balance,0)
          +
          COALESCE(SUM(
            CASE WHEN sl.txn_date < :startDate
                 AND sl.txn_type IN ('IN','RETURN','OPENING')
                 THEN sl.qty_in ELSE 0 END
          ),0)
          -
          COALESCE(SUM(
            CASE WHEN sl.txn_date < :startDate
                 AND sl.txn_type IN ('ISSUE','DAMAGE')
                 THEN sl.qty_out ELSE 0 END
          ),0)
        ) AS "opening",

        /* Movement Inside Range */
        COALESCE(SUM(
          CASE WHEN sl.txn_date BETWEEN :startDate AND :endDate
               AND sl.txn_type = 'IN'
               THEN sl.qty_in ELSE 0 END
        ),0) AS "receive",

        COALESCE(SUM(
          CASE WHEN sl.txn_date BETWEEN :startDate AND :endDate
               AND sl.txn_type = 'RETURN'
               THEN sl.qty_in ELSE 0 END
        ),0) AS "returned",

        COALESCE(SUM(
          CASE WHEN sl.txn_date BETWEEN :startDate AND :endDate
               AND sl.txn_type = 'ISSUE'
               THEN sl.qty_out ELSE 0 END
        ),0) AS "issue",

        COALESCE(SUM(
          CASE WHEN sl.txn_date BETWEEN :startDate AND :endDate
               AND sl.txn_type = 'DAMAGE'
               THEN sl.qty_out ELSE 0 END
        ),0) AS "damage",

  COALESCE(SUM(
          CASE WHEN sl.txn_date BETWEEN :startDate AND :endDate
               AND sl.txn_type = 'SUPPLIER_RETURN'
               THEN sl.qty_out ELSE 0 END
        ),0) AS "Suppreturn"


      FROM item_master im
      LEFT JOIN stock_ledger sl
        ON sl.item_code = im.item_code
        AND sl.outlet_id = im.outlet_id

      WHERE im.outlet_id = :outlet_id

      GROUP BY
        im.item_group,
        im.item_name,
        im.brand,
        im.unit,
        im.opening_balance,
        im.rate

      ORDER BY im.item_group, im.item_name
    `, {
      replacements: {
        outlet_id,
        startDate,
        endDate
      }
    });

    // calculate closing in JS
    const finalData = rows.map(r => {
      const closing =
        Number(r.opening)
        + Number(r.receive)
        + Number(r.returned)
        - Number(r.issue)
        - Number(r.damage)
        - Number(r.Suppreturn);

      const amount = Math.round(closing * Number(r.avgRate) * 100) / 100;
      return {
        ...r,
        closing,
        amount
      };
    });

    res.json({
      success: true,
      from_date: startDate,
      to_date: endDate,
      data: finalData
    });

  } catch (err) {
    console.error(err);
    res.status(500).json({
      success: false,
      message: 'Failed to load closing report'
    });
  }
};