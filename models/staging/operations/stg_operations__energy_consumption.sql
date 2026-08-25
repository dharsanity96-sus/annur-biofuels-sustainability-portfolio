select
    energy_record_id,
    plant_id,
    reporting_month,
    upper(trim(energy_type)) as energy_type,
    quantity,
    lower(trim(unit)) as unit,
    cost_inr,
    nullif(trim(meter_or_invoice_reference), '') as meter_or_invoice_reference,
    estimated_flag

from {{ source('raw_operations', 'energy_consumption') }}