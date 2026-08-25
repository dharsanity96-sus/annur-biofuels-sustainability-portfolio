select
    machine_id,
    plant_id,
    trim(machine_name) as machine_name,
    upper(trim(machine_type)) as machine_type,
    product_diameter_mm,
    rated_capacity_tph,
    commissioning_date,
    trim(manufacturer) as manufacturer,
    upper(trim(status)) as status

from {{ source('raw_master', 'machines') }}