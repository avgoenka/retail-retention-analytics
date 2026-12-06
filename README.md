# Retail Customer Retention & Revenue Analytics

This project explores where repeat purchasing drops off and which customer
segments could be candidates for a win-back campaign.

## Data and pipeline

- Source: [UCI Online Retail](https://archive.ics.uci.edu/dataset/352/online-retail)
- Loaded 541,909 transaction line items into BigQuery after converting the
  source Excel workbook to Parquet with Python.
- Verified the row count, date range, cancellation count, and missing customer
  ID count against the original workbook.

**Pipeline** · UCI Online Retail Excel → Python and Parquet → BigQuery →
tested dbt models → Tableau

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

## Win-back audience

As of November 30, 2011, 144 customers qualified for a proposed win-back
campaign. They had placed at least two paid orders, had been inactive for
at least 90 days, and had spent at least £1,156.36, the median gross
purchase value among repeat customers.

The candidates represented 24.3% of lapsed repeat buyers and 62.0% of that
group's historical gross purchase value (£406,946.13).

## Project walkthrough

[Explore the Tableau dashboard](https://public.tableau.com:9443/views/RevenueOverviewandRetentionWin-back/RevenueOverview?:language=en-GB&:sid=&:redirect=auth&:display_count=n&:origin=viz_share_link) ·
[Read the win-back campaign recommendation](docs/win_back_recommendation.md)

1. Open **Revenue Overview**. November 2011 net sales were £1,461,756.25,
   reconciled independently in Python and BigQuery. Across the full observed
   period, 2,845 of 4,338 identified customers made a repeat purchase (65.58%).
2. Open **Retention & Win-back**. Follow a cohort across the heatmap to see
   how many customers returned in later months. Incomplete observation months
   are excluded.
3. Review the **Win-back candidate** segment. The November 30 snapshot
   identified 144 customers who represented 24.3% of lapsed repeat buyers
   and 62.0% of that group's historical gross purchase value.

Audit queries are in the `sql/` folder.


## How to reproduce

1. Download `Online Retail.xlsx` from the
   [UCI Online Retail dataset page](https://archive.ics.uci.edu/dataset/352/online-retail)
   and place it in `data/raw/`.
2. From the repository root, create a Python environment and run the
   ingestion scripts.

   ```bash
   python3 -m venv .venv
   source .venv/bin/activate
   python -m pip install -r requirements.txt
   python -m pip install dbt-bigquery
   python scripts/profile_data.py
   python scripts/export_parquet.py
   ```

3. In your Google Cloud project, create `retail_raw` and `retail_analytics`
   in the `US` location. Upload `data/raw/online_retail.parquet` to
   `retail_raw.transactions`.
4. Install Google Cloud CLI and run `gcloud auth application-default login`.
   Configure the `retail_retention` profile in `~/.dbt/profiles.yml` to use
   BigQuery, OAuth, your project ID, the `retail_analytics` dataset, and the
   `US` location. If you use a different project ID, update the `database`
   field in `models/staging/sources.yml` and any project IDs in the audit SQL.
5. From the repository root, run `dbt debug` and `dbt build`. The audit
   queries in `sql/` reproduce the source checks and November revenue baseline.
6. For the Tableau workbook, export the monthly net sales, repeat purchase,
   cohort retention, and customer segment summaries from BigQuery as CSVs.
   Connect each CSV as a separate Tableau data source.