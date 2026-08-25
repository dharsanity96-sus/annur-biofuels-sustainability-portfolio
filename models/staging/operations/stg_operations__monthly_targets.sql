select
    target_id,
    plant_id,
    reporting_month,
    production_target_t,
    sales_target_t,
    yield_target_pct

from {{ source('raw_operations', 'monthly_targets') }}