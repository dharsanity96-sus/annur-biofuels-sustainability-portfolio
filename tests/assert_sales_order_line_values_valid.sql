select *
from {{ ref('stg_sales__sales_order_lines') }}

where ordered_quantity_t <= 0
   or unit_price_inr_per_t <= 0
   or discount_pct < 0
   or discount_pct > 100