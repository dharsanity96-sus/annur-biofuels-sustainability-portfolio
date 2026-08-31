select
    trim(activity_id) as activity_id,

    reporting_month::date as reporting_month,

    trim(plant_id) as plant_id,

    trim(waste_type_id)
        as waste_type_id,

    trim(waste_type)
        as waste_type,

    upper(trim(waste_class))
        as waste_class,

    upper(trim(disposal_method))
        as disposal_method,

    quantity_t::number(18, 3)
        as quantity_t,

    upper(trim(unit))
        as unit,

    trim(source_reference)
        as source_reference,

    estimated_flag::boolean
        as estimated_flag

from {{ source(
    'raw_operations',
    'scope3_waste_generated'
) }}