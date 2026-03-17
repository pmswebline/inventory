const { QueryTypes } = require('sequelize');

exports.getInventoryDashboard = async (outletId, db) => {

  const [
    kpis,
    lowStockItems,
    issueReceive,
    departmentIssue,
    damageTrend,
    categoryStock,
    stockValueResult,
    supplierPayments,
    unpaidSuppliers
  ] = await Promise.all([

    // KPI
    db.query(`
          SELECT
            COALESCE(SUM(qty_in),0) AS today_in,
            COALESCE(SUM(qty_out),0) AS today_out
          FROM stock_ledger
          WHERE outlet_id = :outletId
          AND txn_date = CURRENT_DATE
        `, { replacements: { outletId }, type: QueryTypes.SELECT }),

    // Low stock items (calculated from stock_ledger)
    db.query(`
SELECT
  im.item_name
FROM item_master im
LEFT JOIN stock_ledger sl
  ON sl.item_code = im.item_code
  AND sl.outlet_id = :outletId
WHERE im.outlet_id = :outletId
  AND im.is_active = TRUE
GROUP BY im.id, im.item_name, im.min_level, im.opening_balance
HAVING
  (
    COALESCE(im.opening_balance, 0)
    +
    COALESCE(SUM(sl.qty_in - sl.qty_out), 0)
  ) <= im.min_level
`, {
      replacements: { outletId },
      type: QueryTypes.SELECT
    }),


    // Issue vs Receive (7 days)
    db.query(`
          SELECT
            TO_CHAR(txn_date, 'Dy') AS day,
            SUM(qty_in) AS received,
            SUM(qty_out) AS issued
          FROM stock_ledger
          WHERE outlet_id = :outletId
          AND txn_date >= CURRENT_DATE - INTERVAL '6 days'
          GROUP BY txn_date
          ORDER BY txn_date
        `, { replacements: { outletId }, type: QueryTypes.SELECT }),

    // Department wise issue
    db.query(`
          SELECT
            h.department AS dept,
            SUM(i.qty) AS qty
          FROM issue_headers h
          JOIN issue_items i ON i.issue_id = h.id
          WHERE h.outlet_id = :outletId
          GROUP BY h.department
        `, { replacements: { outletId }, type: QueryTypes.SELECT }),

    // Damage trend
    db.query(`
          SELECT
            TO_CHAR(damage_date, 'Dy') AS day,
            SUM(i.qty) AS qty
          FROM damage_headers h
          JOIN damage_items i ON i.damage_id = h.id
          WHERE h.outlet_id = :outletId
          AND damage_date >= CURRENT_DATE - INTERVAL '6 days'
          GROUP BY damage_date
          ORDER BY damage_date
        `, { replacements: { outletId }, type: QueryTypes.SELECT }),

    // Category stock % (ledger-based, no nested aggregates)
    db.query(`
WITH item_stock AS (
  SELECT
    im.id,
    im.item_group,
    im.rate,
    (
      COALESCE(im.opening_balance, 0)
      +
      COALESCE(SUM(sl.qty_in - sl.qty_out), 0)
    ) AS current_stock
  FROM item_master im
  LEFT JOIN stock_ledger sl
    ON sl.item_code = im.item_code
    AND sl.outlet_id = :outletId
  WHERE im.outlet_id = :outletId
  GROUP BY im.id, im.item_group, im.rate, im.opening_balance
),
category_value AS (
  SELECT
    item_group AS category,
    SUM(current_stock * rate) AS category_value
  FROM item_stock
  GROUP BY item_group
)
SELECT
  category,
  ROUND(
    CASE
      WHEN SUM(category_value) OVER () = 0 THEN 0
      ELSE category_value * 100.0 /
           NULLIF(SUM(category_value) OVER (), 0)
    END,
    0
  ) AS percent
FROM category_value;
`, {
      replacements: { outletId },
      type: QueryTypes.SELECT
    }),


    // Total stock value (actual amount)
    db.query(`
WITH item_stock AS (
  SELECT
    im.id,
    im.rate,
    (
      COALESCE(im.opening_balance, 0)
      +
      COALESCE(SUM(sl.qty_in - sl.qty_out), 0)
    ) AS current_stock
  FROM item_master im
  LEFT JOIN stock_ledger sl
    ON sl.item_code = im.item_code
    AND sl.outlet_id = :outletId
  WHERE im.outlet_id = :outletId
  GROUP BY im.id, im.rate, im.opening_balance
)
SELECT
  COALESCE(SUM(current_stock * rate), 0) AS total_stock_value
FROM item_stock;
`, {
      replacements: { outletId },
      type: QueryTypes.SELECT
    }),

    // Supplier paid vs unpaid
    db.query(`
          SELECT
            s.supplier_name AS supplier,
            SUM(b.paid_amount) AS paid,
            SUM(b.bill_amount - b.paid_amount) AS unpaid
          FROM supplier_bills b
          JOIN supplier_master s ON s.id = b.supplier_id
          WHERE b.outlet_id = :outletId
          GROUP BY s.supplier_name
        `, { replacements: { outletId }, type: QueryTypes.SELECT }),

    // Unpaid supplier list
    db.query(`
          SELECT
            s.supplier_name AS supplier,
            SUM(b.bill_amount - b.paid_amount) AS amount
          FROM supplier_bills b
          JOIN supplier_master s ON s.id = b.supplier_id
          WHERE b.outlet_id = :outletId
          AND b.bill_amount > b.paid_amount
          GROUP BY s.supplier_name
          ORDER BY amount DESC
        `, { replacements: { outletId }, type: QueryTypes.SELECT })

  ]);

  return {
    kpis: {
      todayIn: Number(kpis?.[0]?.today_in || 0),
      todayOut: Number(kpis?.[0]?.today_out || 0),
      lowStock: lowStockItems?.length || 0,
      stockValue: Number(stockValueResult?.[0]?.total_stock_value || 0)

    },

    lowStockItems: lowStockItems.map(i => i.item_name),
    issueReceive7Days: issueReceive,
    departmentIssue,
    damageTrend7Days: damageTrend,
    categoryStock,
    supplierPayments,
    unpaidSuppliers
  };
};
