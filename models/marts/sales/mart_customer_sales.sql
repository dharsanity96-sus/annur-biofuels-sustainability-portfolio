with sales as (

    select
        customer_id,
        customer_name,
        industry_segment,
        customer_city,
        customer_state,
        country_code,
        customer_tier,

        order_id,
        order_line_id,
        dispatch_id,

        product_id,
        product_name,
        product_grade,

        dispatch_date,
        dispatched_quantity_t,

        net_product_revenue_inr,
        realized_price_inr_per_t,

        payment_status,
        payment_days

    from {{ ref('int_sales__transactions') }}

),

customer_summary as (

    select
        customer_id,
        customer_name,
        industry_segment,
        customer_city,
        customer_state,
        country_code,
        customer_tier,

        count(distinct order_id)
            as order_count,

        count(distinct dispatch_id)
            as dispatch_count,

        count(distinct product_id)
            as product_count,

        sum(dispatched_quantity_t)
            as total_dispatched_t,

        sum(net_product_revenue_inr)
            as net_revenue_inr,

        case
            when sum(dispatched_quantity_t) = 0 then null
            else
                sum(net_product_revenue_inr)
                / sum(dispatched_quantity_t)
        end as avg_realized_price_inr_per_t,

        avg(payment_days)
            as avg_payment_days,

        count_if(payment_status = 'PAID')
            as paid_invoice_count,

        count_if(payment_status <> 'PAID')
            as unpaid_invoice_count,

        min(dispatch_date)
            as first_dispatch_date,

        max(dispatch_date)
            as latest_dispatch_date

    from sales

    group by
        customer_id,
        customer_name,
        industry_segment,
        customer_city,
        customer_state,
        country_code,
        customer_tier

)

select *
from customer_summary