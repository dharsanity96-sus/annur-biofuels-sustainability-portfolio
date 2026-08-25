select
    order_line_id,
    order_id,
    product_id,
    ordered_quantity_t,
    unit_price_inr_per_t,
    discount_pct,
    freight_terms,

    ordered_quantity_t
        * unit_price_inr_per_t
        as gross_order_value_inr,

    ordered_quantity_t
        * unit_price_inr_per_t
        * (discount_pct / 100.0)
        as discount_amount_inr,

    ordered_quantity_t
        * unit_price_inr_per_t
        * (1 - discount_pct / 100.0)
        as net_order_value_inr

from {{ ref('stg_sales__sales_order_lines') }}