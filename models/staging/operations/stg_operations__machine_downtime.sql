select
    downtime_event_id,
    machine_id,
    plant_id,
    event_start_ts,
    event_end_ts,
    downtime_minutes,
    upper(trim(reason_code)) as reason_code,
    planned_flag,
    production_loss_t,
    maintenance_cost_inr,
    nullif(trim(work_order_id), '') as work_order_id,
    resolved_flag

from {{ source('raw_operations', 'machine_downtime') }}