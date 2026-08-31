select
    trim(emission_factor_id)
        as emission_factor_id,

    upper(trim(scope3_category))
        as scope3_category,

    upper(trim(activity_type))
        as activity_type,

    upper(trim(activity_unit))
        as activity_unit,

    emission_factor::number(18, 6)
        as emission_factor,

    upper(trim(emission_unit))
        as emission_unit,

    valid_from::date
        as valid_from,

    valid_to::date
        as valid_to,

    trim(source_name)
        as source_name,

    fictional_flag::boolean
        as fictional_flag

from {{ source(
    'raw_reference',
    'scope3_emission_factors'
) }}