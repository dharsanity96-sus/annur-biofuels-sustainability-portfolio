with waste as (

    select
        activity_id,
        reporting_month,
        plant_id,
        waste_type_id,
        waste_type,
        waste_class,
        disposal_method,
        quantity_t,
        unit,
        source_reference,
        estimated_flag

    from {{ ref(
        'stg_operations__scope3_waste_generated'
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

    where scope3_category = 'CATEGORY_5'

),

mapped as (

    select
        w.*,

        case
            when waste_type = 'Biomass Dust and Fines'
             and disposal_method = 'RECYCLING'
                then 'BIOMASS_DUST_AND_FINES_RECYCLING'

            when waste_type = 'Rejected Biomass Residue'
             and disposal_method = 'REUSE_INTERNAL'
                then 'REJECTED_BIOMASS_RESIDUE_REUSE_INTERNAL'

            when waste_type = 'Packaging Waste'
             and disposal_method = 'RECYCLING'
                then 'PACKAGING_WASTE_RECYCLING'

            when waste_type = 'Used Oil and Oily Waste'
             and disposal_method = 'AUTHORIZED_TREATMENT'
                then 'USED_OIL_AUTHORIZED_TREATMENT'

            else null
        end as factor_activity_type

    from waste w

),

joined as (

    select
        m.activity_id,
        m.reporting_month,
        m.plant_id,

        m.waste_type_id,
        m.waste_type,
        m.waste_class,
        m.disposal_method,

        m.quantity_t,
        m.unit,
        m.source_reference,
        m.estimated_flag,

        m.factor_activity_type,

        f.emission_factor_id,
        f.emission_factor,
        f.emission_unit,

        m.quantity_t
        * f.emission_factor
            as scope3_cat5_kg_co2e

    from mapped m

    left join factors f
        on m.factor_activity_type
           = f.activity_type

       and m.reporting_month
           between f.valid_from
           and f.valid_to

)

select
    *,

    scope3_cat5_kg_co2e / 1000.0
        as scope3_cat5_tco2e

from joined