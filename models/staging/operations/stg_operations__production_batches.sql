select
    batch_id,
    plant_id,
    machine_id,
    shift_id,
    product_id,
    production_date,
    batch_start_ts,
    batch_end_ts,
    planned_hours,
    operating_hours,
    raw_material_input_t,
    gross_output_t,
    good_output_t,
    reject_output_t,
    rework_output_t,
    upper(trim(batch_status)) as batch_status,
    upper(trim(operator_team)) as operator_team

from {{ source('raw_operations', 'production_batches') }}