with customer_months as (
    select distinct
        customer_id,
        date_trunc(invoice_date, month) as purchase_month
    from {{ ref('int_retail_purchase_invoices') }}
    where customer_id is not null
),

customer_cohorts as (
    select
        customer_id,
        min(purchase_month) as cohort_month
    from customer_months
    group by customer_id
),

cohort_sizes as (
    select
        cohort_month,
        count(*) as cohort_size
    from customer_cohorts
    group by cohort_month
),

monthly_activity as (
    select
        cohorts.cohort_month,
        purchases.purchase_month as activity_month,
        count(*) as active_customers
    from customer_months as purchases
    join customer_cohorts as cohorts using (customer_id)
    group by cohorts.cohort_month, purchases.purchase_month
),

observation_window as (
    select
        date_trunc(max(invoice_date), month) as last_observed_month
    from {{ ref('stg_retail_transactions') }}
),

cohort_calendar as (
    select
        sizes.cohort_month,
        activity_month,
        sizes.cohort_size,
        activity_month < observation_window.last_observed_month
            as is_complete_month
    from cohort_sizes as sizes
    cross join observation_window
    cross join unnest(generate_date_array(
        sizes.cohort_month,
        observation_window.last_observed_month,
        interval 1 month
    )) as activity_month
)

select
    calendar.cohort_month,
    calendar.activity_month,
    date_diff(calendar.activity_month, calendar.cohort_month, month)
        as months_since_first_purchase,
    calendar.cohort_size,
    calendar.is_complete_month,
    if(
        calendar.is_complete_month,
        coalesce(activity.active_customers, 0),
        null
    ) as active_customers,
    if(
        calendar.is_complete_month,
        safe_divide(coalesce(activity.active_customers, 0), calendar.cohort_size),
        null
    ) as retention_rate
from cohort_calendar as calendar
left join monthly_activity as activity using (cohort_month, activity_month)