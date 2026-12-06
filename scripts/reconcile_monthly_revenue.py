from decimal import Decimal, ROUND_HALF_UP
from pathlib import Path

import pandas as pd

workbook = (
    Path(__file__).resolve().parents[1] / "data" / "raw" / "Online Retail.xlsx"
)
transactions = pd.read_excel(workbook, dtype={"InvoiceNo": "string"})

dates = transactions["InvoiceDate"]
quantity = transactions["Quantity"]
unit_price = transactions["UnitPrice"]
is_cancellation = transactions["InvoiceNo"].str.upper().str.startswith("C")

in_november = (dates >= "2011-11-01") & (dates < "2011-12-01")
eligible = in_november & (unit_price > 0) & (
    ((quantity > 0) & ~is_cancellation)
    | ((quantity < 0) & is_cancellation)
)

lines = transactions.loc[eligible, ["Quantity", "UnitPrice"]]
net_sales = sum(
    Decimal(str(qty)) * Decimal(str(price))
    for qty, price in lines.itertuples(index=False, name=None)
)
net_sales = net_sales.quantize(Decimal("0.01"), rounding=ROUND_HALF_UP)

print(f"Eligible line items: {len(lines):,}")
print(f"Net sales: £{net_sales:,.2f}")