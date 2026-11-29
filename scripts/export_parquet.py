from pathlib import Path
import pandas as pd

raw_dir = Path(__file__).resolve().parents[1] / "data" / "raw"

transactions = pd.read_excel(
    raw_dir / "Online Retail.xlsx",
    dtype={
        "InvoiceNo": "string",
        "StockCode": "string",
        "CustomerID": "string",
        "Description": "string",
    },
)

output_path = raw_dir / "online_retail.parquet"
transactions.to_parquet(
    output_path,
    engine="pyarrow",
    index=False,
    coerce_timestamps="us",
)

print(f"Exported {len(transactions):,} rows to {output_path}")