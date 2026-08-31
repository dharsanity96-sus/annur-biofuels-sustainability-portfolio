with transport as (

    select
        activity_id,
        reporting_month,
        plant_id,
        supplier_id,
        material_id,
        transport_mode,
        distance_km,
        transported_quantity_t,
        tonne_km,
        unit

    from {{ ref(
        'stg_operations__scope3_inbound_transport'
    ) }}

),

factors as (

    select
        emission_factor_id,
        scope3_category,
        activity_type,
        activity_unit,
        emission_factor,
        emission_unit,
        valid_from,
        valid_to

    from {{ ref(
        'stg_reference__scope3_emission_factors'
    ) }}

    where scope3_category = 'CATEGORY_4'

),

joined as (

    select
        t.activity_id,
        t.reporting_month,
        t.plant_id,
        t.supplier_id,
        t.material_id,

        t.transport_mode,
        t.distance_km,
        t.transported_quantity_t,
        t.tonne_km,
        t.unit,

        f.emission_factor_id,
        f.emission_factor,
        f.emission_unit,

        t.tonne_km
        * f.emission_factor
            as scope3_cat4_kg_co2e

    from transport t

    left join factors f
        on upper(t.transport_mode)
           = f.activity_type

       and t.reporting_month
           between f.valid_from
           and f.valid_to

)

select
    *,

    scope3_cat4_kg_co2e / 1000.0
        as scope3_cat4_tco2e

from joined