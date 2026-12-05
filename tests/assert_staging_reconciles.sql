with staged as (
    select
        *,
        invoice_date >= date '2011-11-01'
            and invoice_date < date '2011-12-01' as in_november
    from {{ ref('stg_retail_transactions') }}
),

totals as (
    select
        count(*) as total_rows,
        countif(
            in_november and (is_paid_purchase or is_paid_cancellation)
        ) as november_eligible_lines,
        sum(if(in_november, net_sales_gbp, 0)) as november_net_sales_gbp
    from staged
)

select *
from totals
where total_rows != 541909
   or november_eligible_lines != 84445
   or november_net_sales_gbp is distinct from numeric '1461756.25'