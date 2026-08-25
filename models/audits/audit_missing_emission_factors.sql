with energy as (

    select
        energy_record_id,
        plant_id,
        reporting_month,
        energy_type,
        quantity,
        unit

    from {{ ref('stg_operations__energy_consumption') }}

),

factors as (

    select
        energy_type,
        reporting_year

    from {{ ref('stg_reference__energy_emission_factors') }}

)

select
    e.energy_record_id,
    e.plant_id,
    e.reporting_month,
    e.energy_type,
    e.quantity,
    e.unit,

    year(e.reporting_month) as reporting_year

from energy e

left join factors f
    on e.energy_type = f.energy_type
   and year(e.reporting_month) = f.reporting_year

where f.energy_type is null