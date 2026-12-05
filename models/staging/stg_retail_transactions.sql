with renamed as (
    select
        InvoiceNo as invoice_id,
        StockCode as stock_code,
        Description as product_description,
        Quantity as quantity,
        InvoiceDate as invoice_at,
        cast(InvoiceDate as date) as invoice_date,
        cast(UnitPrice as numeric) as unit_price_gbp,
        CustomerID as customer_id,
        Country as country,
        starts_with(upper(InvoiceNo), 'C') as is_cancellation
    from {{ source('retail_raw', 'transactions') }}
),

classified as (
    select
        *,
        coalesce(
            quantity > 0 and unit_price_gbp > 0 and not is_cancellation,
            false
        ) as is_paid_purchase,
        coalesce(
            quantity < 0 and unit_price_gbp > 0 and is_cancellation,
            false
        ) as is_paid_cancellation
    from renamed
)

select
    *,
    case
        when is_paid_purchase or is_paid_cancellation
            then quantity * unit_price_gbp
        else 0
    end as net_sales_gbp
from classified