select *
from {{ ref('stg_operations__opening_inventory') }}

where quantity_t < 0