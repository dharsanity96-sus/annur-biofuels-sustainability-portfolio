with dispatch_status as (

    select
        order_line_id,
        order_id,
        product_id,
        ordered_quantity_t,
        dispatched_quantity_t,
        dispatch_status

    from {{ ref('int_sales__order_dispatch_status') }}

)

select
    order_line_id,
    order_id,
    product_id,
    ordered_quantity_t,
    dispatched_quantity_t,

    dispatched_quantity_t
        - ordered_quantity_t
        as excess_dispatch_t,

    dispatch_status

from dispatch_status

where dispatched_quantity_t
    > ordered_quantity_t + 0.01