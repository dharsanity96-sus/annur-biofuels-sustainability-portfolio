select
    order_id,
    customer_id,
    order_date,
    promised_date,
    payment_terms_days,
    upper(trim(order_status)) as order_status

from {{ source('raw_sales', 'sales_orders') }}