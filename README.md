# Retail Customer Retention & Revenue Analytics

This project explores where repeat purchasing drops off and which customer
segments could be candidates for a win-back campaign.

## Data and pipeline

- Source: [UCI Online Retail](https://archive.ics.uci.edu/dataset/352/online-retail)
- Loaded 541,909 transaction line items into BigQuery after converting the
  source Excel workbook to Parquet with Python.
- Verified the row count, date range, cancellation count, and missing customer
  ID count against the original workbook.

## Data quality findings

- 135,080 rows (24.9%) are missing a customer ID. Customer-level retention metrics will use rows with a known customer ID.

- All 1,336 negative-quantity rows without a cancellation flag had a zero unit price, so they contributed £0 to signed line value.

- Two negative-price rows were labeled `Adjust bad debt`. They are retained in the raw data and excluded from the project's sales revenue metric.

Audit queries are in the `sql/` folder.