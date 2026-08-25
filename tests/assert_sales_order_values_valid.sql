select *
from {{ ref('stg_sales__sales_orders') }}

where promised_date < order_date
   or payment_terms_days < 0