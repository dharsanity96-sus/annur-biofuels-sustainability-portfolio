with target_vs_actual as (

    select
        reporting_month,
        plant_id,
        sales_target_t,
        actual_sales_t,
        sales_variance_t,
        sales_achievement_pct,
        net_product_revenue_inr,
        active_customer_count,
        dispatch_count

    from {{ ref('int_sales__monthly_target_vs_actual') }}

),

sales_detail as (

    select
        date_trunc('month', dispatch_date)::date as reporting_month,
        plant_id,

        count(distinct order_id)
            as order_count,

        count(distinct invoice_id)
            as invoice_count,

        sum(dispatched_quantity_t)
            as dispatched_quantity_t,

        sum(net_product_revenue_inr)
            as net_product_revenue_inr,

        case
            when sum(dispatched_quantity_t) = 0 then null
            else
                sum(net_product_revenue_inr)
                / sum(dispatched_quantity_t)
        end as avg_realized_price_inr_per_t,

        avg(order_to_dispatch_days)
            as avg_order_to_dispatch_days,

        avg(transit_days)
            as avg_transit_days,

        avg(payment_days)
            as avg_payment_days

    from {{ ref('int_sales__transactions') }}

    group by
        date_trunc('month', dispatch_date)::date,
        plant_id

),

plants as (

    select
        plant_id,
        plant_name,
        city,
        district,
        state

    from {{ ref('stg_master__plants') }}

)

select
    t.reporting_month,

    t.plant_id,
    p.plant_name,
    p.city,
    p.district,
    p.state,

    t.sales_target_t,
    t.actual_sales_t,
    t.sales_variance_t,
    t.sales_achievement_pct,

    t.net_product_revenue_inr,

    s.avg_realized_price_inr_per_t,

    t.active_customer_count,
    s.order_count,
    t.dispatch_count,
    s.invoice_count,

    s.avg_order_to_dispatch_days,
    s.avg_transit_days,
    s.avg_payment_days

from target_vs_actual t

left join sales_detail s
    on t.reporting_month = s.reporting_month
   and t.plant_id = s.plant_id

left join plants p
    on t.plant_id = p.plant_id