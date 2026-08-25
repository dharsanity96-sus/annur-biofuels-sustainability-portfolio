select *
from {{ ref('stg_operations__monthly_targets') }}

where production_target_t < 0
   or sales_target_t < 0
   or yield_target_pct < 0
   or yield_target_pct > 100