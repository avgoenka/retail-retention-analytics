SELECT
  COUNTIF(UnitPrice > 0) AS positive_price_rows,
  COUNTIF(UnitPrice = 0) AS zero_price_rows,
  COUNTIF(UnitPrice < 0) AS negative_price_rows,
  COUNTIF(UnitPrice IS NULL) AS missing_price_rows
FROM `retail-retention-analytics.retail_raw.transactions`
WHERE Quantity < 0
  AND NOT STARTS_WITH(UPPER(InvoiceNo), 'C');