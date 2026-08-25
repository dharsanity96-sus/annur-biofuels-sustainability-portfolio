with production as (

    select
        production_date as activity_date,
        plant_id,
        product_id,
        sum(good_output_t) as production_good_output_t

    from {{ ref('stg_operations__production_batches') }}

    group by
        production_date,
        plant_id,
        product_id

),

inventory as (

    select
        movement_date as activity_date,
        plant_id,
        item_id as product_id,
        sum(quantity_change_t) as inventory_production_t

    from {{ ref('stg_operations__inventory_movements') }}

    where item_type = 'FINISHED_GOOD'
      and movement_type = 'FG_PRODUCTION'

    group by
        movement_date,
        plant_id,
        item_id

),

reconciled as (

    select
        coalesce(p.activity_date, i.activity_date) as activity_date,
        coalesce(p.plant_id, i.plant_id) as plant_id,
        coalesce(p.product_id, i.product_id) as product_id,

        coalesce(p.production_good_output_t, 0)
            as production_good_output_t,

        coalesce(i.inventory_production_t, 0)
            as inventory_production_t,

        coalesce(p.production_good_output_t, 0)
        - coalesce(i.inventory_production_t, 0)
            as difference_t

    from production p

    full outer join inventory i
        on p.activity_date = i.activity_date
       and p.plant_id = i.plant_id
       and p.product_id = i.product_id

)

select *
from reconciled

where abs(difference_t) > 0.01