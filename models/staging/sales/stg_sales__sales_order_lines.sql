select
    order_line_id,
    order_id,
    product_id,
    ordered_quantity_t,
    unit_price_inr_per_t,
    discount_pct,
    upper(trim(freight_terms)) as freight_terms

from {{ source('raw_sales', 'sales_order_lines') }}