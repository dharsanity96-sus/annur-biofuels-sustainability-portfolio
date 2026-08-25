with order_lines as (

    select
        order_line_id,
        order_id,
        product_id,
        ordered_quantity_t

    from {{ ref('stg_sales__sales_order_lines') }}

),

dispatches as (

    select
        order_line_id,
        sum(dispatched_quantity_t) as total_dispatched_quantity_t,
        max(dispatch_date) as latest_dispatch_date,
        max(delivered_date) as latest_delivered_date

    from {{ ref('stg_sales__dispatches') }}

    group by order_line_id

)

select
    o.order_line_id,
    o.order_id,
    o.product_id,
    o.ordered_quantity_t,

    coalesce(d.total_dispatched_quantity_t, 0)
        as dispatched_quantity_t,

    o.ordered_quantity_t
        - coalesce(d.total_dispatched_quantity_t, 0)
        as balance_quantity_t,

    case
        when coalesce(d.total_dispatched_quantity_t, 0) = 0
            then 'NOT_DISPATCHED'

        when coalesce(d.total_dispatched_quantity_t, 0)
             < o.ordered_quantity_t
            then 'PARTIALLY_DISPATCHED'

        when coalesce(d.total_dispatched_quantity_t, 0)
             = o.ordered_quantity_t
            then 'FULLY_DISPATCHED'

        when coalesce(d.total_dispatched_quantity_t, 0)
             > o.ordered_quantity_t
            then 'OVER_DISPATCHED'
    end as dispatch_status,

    d.latest_dispatch_date,
    d.latest_delivered_date

from order_lines o

left join dispatches d
    on o.order_line_id = d.order_line_id