select
    batch_material_id,
    batch_id,
    material_id,
    quantity_consumed_t,
    moisture_pct_at_feed,
    blend_percentage

from {{ source('raw_operations', 'batch_material_consumption') }}