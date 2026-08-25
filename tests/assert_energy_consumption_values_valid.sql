select *
from {{ ref('stg_operations__energy_consumption') }}

where quantity < 0
   or cost_inr < 0