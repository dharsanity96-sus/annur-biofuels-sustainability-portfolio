with orders as (

    select
        order_id,
        customer_id,
        order_date,
        promised_date,
        payment_terms_days,
        order_status

    from {{ ref('stg_sales__sales_orders') }}

),

order_lines as (

    select
        order_line_id,
        order_id,
        product_id,
        ordered_quantity_t,
        unit_price_inr_per_t,
        discount_pct,
        freight_terms

    from {{ ref('stg_sales__sales_order_lines') }}

),

dispatches as (

    select
        dispatch_id,
        order_line_id,
        plant_id,
        customer_id,
        product_id,
        dispatch_date,
        dispatched_quantity_t,
        destination_distance_km,
        transporter_name,
        freight_cost_inr,
        delivered_date,
        delivery_status

    from {{ ref('stg_sales__dispatches') }}

),

invoices as (

    select
        invoice_id,
        dispatch_id,
        invoice_date,
        basic_amount_inr,
        freight_recovery_inr,
        tax_amount_inr,
        total_invoice_inr,
        due_date,
        payment_status,
        paid_date,
        credit_note_amount_inr

    from {{ ref('stg_sales__sales_invoices') }}

),

customers as (

    select
        customer_id,
        customer_name,
        industry_segment,
        city,
        state,
        country_code,
        customer_tier

    from {{ ref('stg_master__customers') }}

),

products as (

    select
        product_id,
        product_name,
        product_grade,
        diameter_mm

    from {{ ref('stg_master__products') }}

),

combined as (

    select
        i.invoice_id,
        d.dispatch_id,
        ol.order_line_id,
        o.order_id,

        d.plant_id,

        o.customer_id,
        c.customer_name,
        c.industry_segment,
        c.city as customer_city,
        c.state as customer_state,
        c.country_code,
        c.customer_tier,

        ol.product_id,
        p.product_name,
        p.product_grade,
        p.diameter_mm,

        o.order_date,
        o.promised_date,
        d.dispatch_date,
        d.delivered_date,
        i.invoice_date,
        i.due_date,
        i.paid_date,

        o.order_status,
        d.delivery_status,
        i.payment_status,

        ol.ordered_quantity_t,
        d.dispatched_quantity_t,

        ol.unit_price_inr_per_t,
        ol.discount_pct,
        ol.freight_terms,

        d.destination_distance_km,
        d.transporter_name,
        d.freight_cost_inr,

        i.basic_amount_inr,
        i.freight_recovery_inr,
        i.tax_amount_inr,
        i.total_invoice_inr,
        i.credit_note_amount_inr,

        i.basic_amount_inr
            - i.credit_note_amount_inr
            as net_product_revenue_inr,

        i.total_invoice_inr
            - i.credit_note_amount_inr
            as net_invoice_revenue_inr,

        case
            when d.dispatched_quantity_t = 0 then null
            else
                (
                    i.basic_amount_inr
                    - i.credit_note_amount_inr
                )
                / d.dispatched_quantity_t
        end as realized_price_inr_per_t,

        case
            when d.dispatch_date is null then null
            else datediff(
                'day',
                o.order_date,
                d.dispatch_date
            )
        end as order_to_dispatch_days,

        case
            when d.delivered_date is null then null
            else datediff(
                'day',
                d.dispatch_date,
                d.delivered_date
            )
        end as transit_days,

        case
            when i.paid_date is null then null
            else datediff(
                'day',
                i.invoice_date,
                i.paid_date
            )
        end as payment_days

    from invoices i

    inner join dispatches d
        on i.dispatch_id = d.dispatch_id

    inner join order_lines ol
        on d.order_line_id = ol.order_line_id

    inner join orders o
        on ol.order_id = o.order_id

    left join customers c
        on o.customer_id = c.customer_id

    left join products p
        on ol.product_id = p.product_id

)

select *
from combined