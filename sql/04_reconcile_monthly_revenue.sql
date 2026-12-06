SELECT
  COUNT(*) AS eligible_line_items,
  SUM(Quantity * CAST(UnitPrice AS NUMERIC)) AS net_sales_gbp
FROM `retail-retention-analytics.retail_raw.transactions`
WHERE CAST(InvoiceDate AS DATE) >= DATE '2011-11-01'
  AND CAST(InvoiceDate AS DATE) < DATE '2011-12-01'
  AND UnitPrice > 0
  AND (
    (Quantity > 0 AND NOT STARTS_WITH(UPPER(InvoiceNo), 'C'))
    OR (Quantity < 0 AND STARTS_WITH(UPPER(InvoiceNo), 'C'))
  );