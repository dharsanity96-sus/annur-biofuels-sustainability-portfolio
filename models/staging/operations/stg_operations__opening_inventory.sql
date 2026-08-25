select
    inventory_snapshot_id,
    plant_id,
    upper(trim(item_type)) as item_type,
    item_id,
    snapshot_date,
    quantity_t

from {{ source('raw_operations', 'opening_inventory') }}