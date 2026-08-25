select
    plant_id,
    company_id,
    trim(plant_name) as plant_name,
    unit_number,
    trim(city) as city,
    trim(district) as district,
    trim(state) as state,
    upper(trim(country_code)) as country_code,
    commissioning_date,
    nominal_capacity_tonnes_per_month,
    operating_shifts,
    upper(trim(status)) as status

from {{ source('raw_master', 'plants') }}