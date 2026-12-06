with paid_lines as (
    select
        invoice_id,
        customer_id,
        invoice_at,
        invoice_date,
        quantity,
        unit_price_gbp
    from {{ ref('stg_retail_transactions') }}
    where is_paid_purchase
)

select
    invoice_id,
    min(customer_id) as customer_id,
    min(invoice_at) as invoice_at,
    min(invoice_date) as invoice_date,
    count(*) as paid_line_count,
    sum(quantity) as units_purchased,
    sum(quantity * unit_price_gbp) as gross_purchase_gbp
from paid_lines
group by invoice_id
