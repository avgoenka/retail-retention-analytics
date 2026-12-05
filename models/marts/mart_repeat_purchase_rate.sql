with customer_orders as (
    select
        customer_id,
        count(*) as purchase_invoices
    from {{ ref('int_retail_purchase_invoices') }}
    where customer_id is not null
    group by customer_id
)

select
    count(*) as purchasing_customers,
    countif(purchase_invoices >= 2) as repeat_customers,
    safe_divide(
        countif(purchase_invoices >= 2),
        count(*)
    ) as repeat_purchase_rate
from customer_orders