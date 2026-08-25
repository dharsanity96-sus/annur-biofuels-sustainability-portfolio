select
    shift_id,
    trim(shift_name) as shift_name,
    start_time,
    end_time,
    scheduled_hours

from {{ source('raw_master', 'shifts') }}