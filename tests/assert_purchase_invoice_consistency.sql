select
    invoice_id,
    count(distinct customer_id) as known_customers,
    count(distinct invoice_date) as purchase_dates
from {{ ref('stg_retail_transactions') }}
where is_paid_purchase
group by invoice_id
having count(distinct customer_id) > 1
    or count(distinct invoice_date) > 1