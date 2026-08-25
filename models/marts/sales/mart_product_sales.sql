with sales as (

    select
        date_trunc('month', dispatch_date)::date as reporting_month,

        plant_id,
        product_id,
        product_name,
        product_grade,

        customer_id,
        order_id,
        dispatch_id,

        dispatched_quantity_t,
        net_product_revenue_inr,
        net_invoice_revenue_inr,
        freight_cost_inr,

        payment_status

    from {{ ref('int_sales__transactions') }}

),

plants as (

    select
        plant_id,
        plant_name

    from {{ ref('stg_master__plants') }}

),

aggregated as (

    select
        s.reporting_month,

        s.plant_id,
        p.plant_name,

        s.product_id,
        s.product_name,
        s.product_grade,

        count(distinct s.customer_id)
            as customer_count,

        count(distinct s.order_id)
            as order_count,

        count(distinct s.dispatch_id)
            as dispatch_count,

        sum(s.dispatched_quantity_t)
            as dispatched_quantity_t,

        sum(s.net_product_revenue_inr)
            as net_product_revenue_inr,

        sum(s.net_invoice_revenue_inr)
            as net_invoice_revenue_inr,

        sum(s.freight_cost_inr)
            as freight_cost_inr,

        case
            when sum(s.dispatched_quantity_t) = 0 then null
            else
                sum(s.net_product_revenue_inr)
                / sum(s.dispatched_quantity_t)
        end as avg_realized_price_inr_per_t,

        count_if(s.payment_status = 'PAID')
            as paid_invoice_count,

        count_if(s.payment_status <> 'PAID')
            as unpaid_invoice_count

    from sales s

    left join plants p
        on s.plant_id = p.plant_id

    group by
        s.reporting_month,
        s.plant_id,
        p.plant_name,
        s.product_id,
        s.product_name,
        s.product_grade

)

select *
from aggregated