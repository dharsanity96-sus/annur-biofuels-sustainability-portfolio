select
    dispatch_id,
    order_line_id,
    plant_id,
    customer_id,
    product_id,
    dispatch_date,
    upper(trim(vehicle_number)) as vehicle_number,
    dispatched_quantity_t,
    destination_distance_km,
    trim(transporter_name) as transporter_name,
    freight_cost_inr,
    delivered_date,
    upper(trim(delivery_status)) as delivery_status

from {{ source('raw_sales', 'dispatches') }}