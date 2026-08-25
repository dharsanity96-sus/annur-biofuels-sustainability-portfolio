select
    product_id,
    trim(product_name) as product_name,
    diameter_mm,
    upper(trim(product_grade)) as product_grade,
    target_moisture_max_pct,
    target_ash_max_pct,
    target_calorific_value_min_kcal_kg,
    target_bulk_density_min_kg_m3,
    upper(trim(standard_packaging)) as standard_packaging,
    active_from,
    active_to

from {{ source('raw_master', 'products') }}