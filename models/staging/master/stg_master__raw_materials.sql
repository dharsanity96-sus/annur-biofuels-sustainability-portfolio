select
    material_id,
    upper(trim(material_name)) as material_name,
    upper(trim(material_category)) as material_category,
    typical_receipt_moisture_pct,
    typical_calorific_value_kcal_kg,
    typical_ash_pct,
    typical_bulk_density_kg_m3,
    base_purchase_rate_inr_per_tonne,
    active_flag

from {{ source('raw_master', 'raw_materials') }}