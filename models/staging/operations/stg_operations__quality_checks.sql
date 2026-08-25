select
    quality_check_id,
    batch_id,
    check_ts,
    moisture_pct,
    ash_pct,
    calorific_value_kcal_kg,
    bulk_density_kg_m3,
    diameter_mm,
    avg_length_mm,
    visual_integrity_score,
    upper(trim(overall_result)) as overall_result,
    nullif(trim(failure_reason), '') as failure_reason

from {{ source('raw_operations', 'quality_checks') }}