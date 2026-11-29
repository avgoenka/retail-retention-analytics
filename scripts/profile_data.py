from pathlib import Path
import pandas as pd

project_root = Path(__file__).resolve().parents[1]
workbook = project_root / "data" / "raw" / "Online Retail.xlsx"

transactions = pd.read_excel(
    workbook,
    dtype={"InvoiceNo": "string", "StockCode": "string"},
)

cancellations = transactions["InvoiceNo"].str.upper().str.startswith("C", na=False)
missing_customers = transactions["CustomerID"].isna()
dates = transactions["InvoiceDate"]

print(f"Transaction rows: {len(transactions):,}")
print(f"Date range: {dates.min():%Y-%m-%d} to {dates.max():%Y-%m-%d}")
print(f"Cancellation rows: {cancellations.sum():,}")
print(f"Rows missing a customer ID: {missing_customers.sum():,}")