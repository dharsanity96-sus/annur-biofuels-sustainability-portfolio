with energy as (

    select
        energy_record_id,
        plant_id,
        reporting_month,
        energy_type,
        quantity,
        unit,
        cost_inr,
        estimated_flag

    from {{ ref('stg_operations__energy_consumption') }}

    where upper(energy_type) = 'ELECTRICITY'

),

factors as (

    select
        factor_id,
        energy_type,
        reporting_year,
        factor_value,
        factor_unit,
        source_type,
        approval_status

    from {{ ref('stg_reference__energy_emission_factors') }}

    where upper(energy_type) = 'ELECTRICITY'

),

joined as (

    select
        e.energy_record_id,
        e.reporting_month,
        e.plant_id,

        e.energy_type,

        e.quantity
            as electricity_quantity,

        e.unit
            as electricity_unit,

        e.cost_inr,
        e.estimated_flag,

        f.factor_id,

        f.factor_value
            as emission_factor,

        f.factor_unit
            as emission_factor_unit,

        f.source_type,
        f.approval_status,

        e.quantity
        * f.factor_value
            as scope2_kg_co2e

    from energy e

    left join factors f
        on upper(e.energy_type)
           = upper(f.energy_type)

       and year(e.reporting_month)
           = f.reporting_year

)

select
    *,

    scope2_kg_co2e / 1000.0
        as scope2_tco2e

from joined