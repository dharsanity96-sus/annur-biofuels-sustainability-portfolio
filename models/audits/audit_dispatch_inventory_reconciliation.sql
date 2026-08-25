with dispatches as (

    select
        dispatch_date as activity_date,
        plant_id,
        product_id,
        sum(dispatched_quantity_t) as dispatched_quantity_t

    from {{ ref('stg_sales__dispatches') }}

    group by
        dispatch_date,
        plant_id,
        product_id

),

inventory as (

    select
        movement_date as activity_date,
        plant_id,
        item_id as product_id,
        sum(abs(quantity_change_t)) as inventory_dispatch_t

    from {{ ref('stg_operations__inventory_movements') }}

    where item_type = 'FINISHED_GOOD'
      and movement_type = 'FG_DISPATCH'

    group by
        movement_date,
        plant_id,
        item_id

),

reconciled as (

    select
        coalesce(d.activity_date, i.activity_date) as activity_date,
        coalesce(d.plant_id, i.plant_id) as plant_id,
        coalesce(d.product_id, i.product_id) as product_id,

        coalesce(d.dispatched_quantity_t, 0)
            as dispatched_quantity_t,

        coalesce(i.inventory_dispatch_t, 0)
            as inventory_dispatch_t,

        coalesce(d.dispatched_quantity_t, 0)
        - coalesce(i.inventory_dispatch_t, 0)
            as difference_t

    from dispatches d

    full outer join inventory i
        on d.activity_date = i.activity_date
       and d.plant_id = i.plant_id
       and d.product_id = i.product_id

)

select *
from reconciled

where abs(difference_t) > 0.01