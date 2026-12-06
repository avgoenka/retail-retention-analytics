with snapshot as (
    select date '2011-11-30' as as_of_date
),

customer_rfm as (
    select
        invoices.customer_id,
        snapshot.as_of_date,
        max(invoices.invoice_date) as last_purchase_date,
        date_diff(
            snapshot.as_of_date,
            max(invoices.invoice_date),
            day
        ) as recency_days,
        count(*) as purchase_frequency,
        sum(invoices.gross_purchase_gbp) as gross_purchase_gbp
    from {{ ref('int_retail_purchase_invoices') }} as invoices
    cross join snapshot
    where invoices.customer_id is not null
      and invoices.invoice_date <= snapshot.as_of_date
    group by invoices.customer_id, snapshot.as_of_date
),

repeat_customer_spend as (
    select
        percentile_cont(gross_purchase_gbp, 0.5) over ()
            as median_repeat_customer_spend_gbp
    from customer_rfm
    where purchase_frequency >= 2
),

spend_threshold as (
    select
        max(median_repeat_customer_spend_gbp)
            as median_repeat_customer_spend_gbp
    from repeat_customer_spend
),

segmented as (
    select
        customers.*,
        threshold.median_repeat_customer_spend_gbp,
        case
            when purchase_frequency = 1 then 'One-time buyer'
            when recency_days < 90 then 'Recent repeat buyer'
            when gross_purchase_gbp >= median_repeat_customer_spend_gbp
                then 'Win-back candidate'
            else 'Other lapsed repeat buyer'
        end as customer_segment
    from customer_rfm as customers
    cross join spend_threshold as threshold
)

select *
from segmented