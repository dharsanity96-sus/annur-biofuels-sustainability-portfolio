select
    downtime_event_id,
    event_start_ts,
    event_end_ts,
    downtime_minutes,
    datediff(
        'minute',
        event_start_ts,
        event_end_ts
    ) as calculated_minutes

from {{ ref('stg_operations__machine_downtime') }}

where abs(
    downtime_minutes
    - datediff(
        'minute',
        event_start_ts,
        event_end_ts
    )
) > 1