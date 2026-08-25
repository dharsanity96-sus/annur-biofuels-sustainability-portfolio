select *
from {{ ref('stg_operations__inventory_movements') }}

where quantity_change_t = 0
   or item_type is null
   or movement_type is null