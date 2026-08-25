select
    receipt_id,
    plant_id,
    supplier_id,
    material_id,
    receipt_date,
    purchase_order_id,

    upper(trim(vehicle_number)) as vehicle_number,

    gross_weight_t,
    tare_weight_t,
    net_weight_t,
    moisture_pct,
    foreign_material_pct,
    accepted_weight_t,
    rejected_weight_t,
    purchase_rate_inr_per_t,
    invoice_amount_inr,

    upper(trim(qc_status)) as qc_status,
    upper(trim(receipt_status)) as receipt_status

from {{ source('raw_operations', 'raw_material_receipts') }}