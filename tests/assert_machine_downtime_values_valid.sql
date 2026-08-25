select *
from {{ ref('stg_operations__machine_downtime') }}

where event_end_ts <= event_start_ts
   or downtime_minutes <= 0
   or production_loss_t < 0
   or maintenance_cost_inr < 0