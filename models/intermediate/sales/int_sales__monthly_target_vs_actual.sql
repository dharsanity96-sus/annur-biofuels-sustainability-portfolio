with sales_actual as (

    select
        date_trunc('month', dispatch_date)::date as reporting_month,
        plant_id,

        sum(dispatched_quantity_t)
            as actual_sales_t,

        sum(net_product_revenue_inr)
            as net_product_revenue_inr,

        count(distinct customer_id)
            as active_customer_count,

        count(distinct dispatch_id)
            as dispatch_count

    from {{ ref('int_sales__transactions') }}

    group by
        date_trunc('month', dispatch_date)::date,
        plant_id

),

targets as (

    select
        target_id,
        plant_id,
        reporting_month,
        sales_target_t

    from {{ ref('stg_operations__monthly_targets') }}

),

plant_months as (

    select
        reporting_month,
        plant_id
    from targets

    union

    select
        reporting_month,
        plant_id
    from sales_actual

),

combined as (

    select
        pm.reporting_month,
        pm.plant_id,

        t.target_id,
        t.sales_target_t,

        coalesce(a.actual_sales_t, 0)
            as actual_sales_t,

        case
            when t.sales_target_t is null
                then null
            else
                coalesce(a.actual_sales_t, 0)
                - t.sales_target_t
        end as sales_variance_t,

        case
            when t.sales_target_t is null
                then null

            when t.sales_target_t = 0
                then null

            else
                coalesce(a.actual_sales_t, 0)
                / t.sales_target_t
                * 100
        end as sales_achievement_pct,

        coalesce(a.net_product_revenue_inr, 0)
            as net_product_revenue_inr,

        coalesce(a.active_customer_count, 0)
            as active_customer_count,

        coalesce(a.dispatch_count, 0)
            as dispatch_count,

        case
            when t.target_id is null
                then true
            else false
        end as missing_target_flag

    from plant_months pm

    left join targets t
        on pm.reporting_month = t.reporting_month
       and pm.plant_id = t.plant_id

    left join sales_actual a
        on pm.reporting_month = a.reporting_month
       and pm.plant_id = a.plant_id

)

select *
from combined