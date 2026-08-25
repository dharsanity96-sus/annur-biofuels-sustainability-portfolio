select
    quality_check_id,
    batch_id,
    plant_id,
    machine_id,
    product_id,
    production_date,

    specification_compliance_status,
    recorded_overall_result,
    failure_reason,

    failed_specification_count,
    critical_failure_count,
    noncritical_failure_count,

    moisture_pct,
    ash_pct,
    calorific_value_kcal_kg,
    bulk_density_kg_m3,
    diameter_mm,
    avg_length_mm

from {{ ref('int_production__batch_quality_compliance') }}

where
       (
           specification_compliance_status = 'COMPLIANT'
           and recorded_overall_result <> 'PASS'
       )

    or (
           specification_compliance_status = 'NON_COMPLIANT'
           and recorded_overall_result = 'PASS'
       )