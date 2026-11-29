SELECT
  StockCode,
  Description,
  COUNTIF(Quantity < 0 AND UnitPrice > 0) AS negative_qty_paid_rows,
  COUNTIF(UnitPrice = 0) AS zero_price_rows,
  COUNTIF(UnitPrice < 0) AS negative_price_rows,
  COUNT(*) AS exception_rows
FROM `retail-retention-analytics.retail_raw.transactions`
WHERE
  (Quantity < 0 AND NOT STARTS_WITH(UPPER(InvoiceNo), 'C'))
  OR UnitPrice <= 0
GROUP BY StockCode, Description
ORDER BY negative_price_rows DESC, exception_rows DESC
LIMIT 25;