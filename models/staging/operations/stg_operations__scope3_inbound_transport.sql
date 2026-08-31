select
    trim(activity_id) as activity_id,

    reporting_month::date as reporting_month,

    trim(plant_id) as plant_id,
    trim(supplier_id) as supplier_id,
    trim(material_id) as material_id,

    upper(trim(transport_mode))
        as transport_mode,

    distance_km::number(18, 3)
        as distance_km,

    transported_quantity_t::number(18, 3)
        as transported_quantity_t,

    tonne_km::number(18, 3)
        as tonne_km,

    upper(trim(unit))
        as unit

from {{ source(
    'raw_operations',
    'scope3_inbound_transport'
) }}