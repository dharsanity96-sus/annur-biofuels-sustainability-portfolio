select
    reporting_month,
    plant_id,
    plant_name,
    item_type,
    item_id,
    item_name,

    opening_balance_t,
    stock_in_t,
    stock_out_t,
    net_movement_t,
    closing_balance_t

from {{ ref('mart_inventory_status') }}

where closing_balance_t < -0.01