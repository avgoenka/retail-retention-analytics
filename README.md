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

- Reconciled November 2011 net sales against the original Excel workbook. Python and BigQuery both returned 84,445 eligible line items and £1,461,756.25 in net sales.


## KPI Definitions

| KPI | Definition |
| --- | --- |
| **Net sales revenue (GBP)** | Sum `Quantity × UnitPrice` for sales lines with positive quantities, positive unit prices, and invoice numbers that do not start with `C`. Include the signed value of cancellation lines with a `C` prefix, negative quantities, and positive unit prices. Eligible lines with missing customer IDs still contribute to revenue. |
| **Repeat purchase rate** | Divide the number of customers with at least two distinct completed purchase invoices in the reporting window by the number with at least one. Use only customers with a known ID. A completed purchase invoice has at least one line with a positive quantity and unit price, and its invoice number does not start with `C`. Count each invoice once, even if it contains multiple line items. |
| **Monthly cohort retention** | Group customers with a known ID by the calendar month of their first observed completed purchase. For month N, divide the number of customers in that cohort who completed a purchase in that specific month by the original cohort size. Month 0 is the first observed purchase month. Leave months with incomplete follow-up blank. |


Audit queries are in the `sql/` folder.
