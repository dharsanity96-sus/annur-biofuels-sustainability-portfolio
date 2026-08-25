with consumption as (

    select
        p.production_date as activity_date,
        p.plant_id,
        b.material_id,

        sum(b.quantity_consumed_t)
            as batch_consumption_t

    from {{ ref('stg_operations__batch_material_consumption') }} b

    inner join {{ ref('stg_operations__production_batches') }} p
        on b.batch_id = p.batch_id

    group by
        p.production_date,
        p.plant_id,
        b.material_id

),

inventory as (

    select
        movement_date as activity_date,
        plant_id,
        item_id as material_id,

        sum(abs(quantity_change_t))
            as inventory_consumption_t

    from {{ ref('stg_operations__inventory_movements') }}

    where item_type = 'RAW_MATERIAL'
      and movement_type = 'RAW_CONSUMPTION'

    group by
        movement_date,
        plant_id,
        item_id

),

reconciled as (

    select
        coalesce(c.activity_date, i.activity_date)
            as activity_date,

        coalesce(c.plant_id, i.plant_id)
            as plant_id,

        coalesce(c.material_id, i.material_id)
            as material_id,

        coalesce(c.batch_consumption_t, 0)
            as batch_consumption_t,

        coalesce(i.inventory_consumption_t, 0)
            as inventory_consumption_t,

        coalesce(c.batch_consumption_t, 0)
        - coalesce(i.inventory_consumption_t, 0)
            as difference_t

    from consumption c

    full outer join inventory i
        on c.activity_date = i.activity_date
       and c.plant_id = i.plant_id
       and c.material_id = i.material_id

)

select *
from reconciled

where abs(difference_t) > 0.01