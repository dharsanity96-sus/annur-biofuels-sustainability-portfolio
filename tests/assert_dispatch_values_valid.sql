select *
from {{ ref('stg_sales__dispatches') }}

where dispatched_quantity_t <= 0
   or destination_distance_km < 0
   or freight_cost_inr < 0
   or delivered_date < dispatch_date