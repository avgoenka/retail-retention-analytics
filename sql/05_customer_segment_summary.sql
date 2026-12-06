select
    customer_segment,
    count(*) as customers,
    round(avg(recency_days), 1) as avg_days_since_purchase,
    round(avg(purchase_frequency), 1) as avg_purchase_invoices,
    round(sum(gross_purchase_gbp), 2) as historical_gross_purchase_gbp,
    round(max(median_repeat_customer_spend_gbp), 2)
        as repeat_customer_spend_threshold_gbp
from `retail-retention-analytics.retail_analytics.mart_customer_segments`
group by customer_segment
order by customers desc;
