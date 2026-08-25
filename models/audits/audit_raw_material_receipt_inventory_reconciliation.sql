with receipts as (

    select
        receipt_date as activity_date,
        plant_id,
        material_id,
        sum(accepted_weight_t) as accepted_receipt_t

    from {{ ref('stg_operations__raw_material_receipts') }}

    where accepted_weight_t > 0

    group by
        receipt_date,
        plant_id,
        material_id

),

inventory as (

    select
        movement_date as activity_date,
        plant_id,
        item_id as material_id,
        sum(quantity_change_t) as inventory_receipt_t

    from {{ ref('stg_operations__inventory_movements') }}

    where item_type = 'RAW_MATERIAL'
      and movement_type = 'RAW_RECEIPT'

    group by
        movement_date,
        plant_id,
        item_id

),

reconciled as (

    select
        coalesce(r.activity_date, i.activity_date) as activity_date,
        coalesce(r.plant_id, i.plant_id) as plant_id,
        coalesce(r.material_id, i.material_id) as material_id,

        coalesce(r.accepted_receipt_t, 0)
            as accepted_receipt_t,

        coalesce(i.inventory_receipt_t, 0)
            as inventory_receipt_t,

        coalesce(r.accepted_receipt_t, 0)
        - coalesce(i.inventory_receipt_t, 0)
            as difference_t

    from receipts r

    full outer join inventory i
        on r.activity_date = i.activity_date
       and r.plant_id = i.plant_id
       and r.material_id = i.material_id

)

select *
from reconciled

where abs(difference_t) > 0.01