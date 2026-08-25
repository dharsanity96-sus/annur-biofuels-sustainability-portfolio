select *
from {{ ref('stg_operations__batch_material_consumption') }}

where quantity_consumed_t <= 0
   or moisture_pct_at_feed < 0
   or moisture_pct_at_feed > 100
   or blend_percentage < 0
   or blend_percentage > 100