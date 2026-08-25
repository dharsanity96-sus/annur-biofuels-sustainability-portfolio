select
    movement_id,
    plant_id,
    movement_date,
    upper(trim(item_type)) as item_type,
    item_id,
    upper(trim(movement_type)) as movement_type,
    quantity_change_t,
    nullif(trim(source_record_id), '') as source_record_id

from {{ source('raw_operations', 'inventory_movements') }}