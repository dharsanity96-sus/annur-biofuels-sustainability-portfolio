select
    factor_id,
    upper(trim(energy_type)) as energy_type,
    reporting_year,
    factor_value,
    trim(factor_unit) as factor_unit,
    upper(trim(source_type)) as source_type,
    upper(trim(approval_status)) as approval_status,
    trim(note) as note

from {{ source('raw_reference', 'energy_emission_factors') }}