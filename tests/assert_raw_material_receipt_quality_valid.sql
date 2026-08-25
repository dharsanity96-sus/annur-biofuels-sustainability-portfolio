select *
from {{ ref('stg_operations__raw_material_receipts') }}

where moisture_pct < 0
   or moisture_pct > 100
   or foreign_material_pct < 0
   or foreign_material_pct > 100