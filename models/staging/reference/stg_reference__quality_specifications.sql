select
    specification_id,
    product_id,
    upper(trim(parameter_code)) as parameter_code,
    trim(parameter_name) as parameter_name,
    min_value,
    max_value,
    trim(unit) as unit,
    critical_flag,
    effective_from,
    effective_to

from {{ source('raw_reference', 'quality_specifications') }}