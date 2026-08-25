select
    supplier_id,
    trim(supplier_name) as supplier_name,
    primary_material_id,
    upper(trim(supplier_type)) as supplier_type,
    trim(city) as city,
    trim(state) as state,
    upper(trim(country_code)) as country_code,
    payment_terms_days,
    upper(trim(supplier_tier)) as supplier_tier,
    active_from,
    active_to,
    active_flag

from {{ source('raw_master', 'suppliers') }}