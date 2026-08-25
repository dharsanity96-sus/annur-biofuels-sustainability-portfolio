with energy as (

    select
        plant_id,
        reporting_month,
        energy_type,
        quantity,
        unit,
        cost_inr,
        estimated_flag

    from {{ ref('stg_operations__energy_consumption') }}

),

factors as (

    select
        energy_type,
        reporting_year,
        factor_value,
        factor_unit,
        source_type,
        approval_status

    from {{ ref('stg_reference__energy_emission_factors') }}

),

production as (

    select
        date_trunc('month', production_date)::date as reporting_month,
        plant_id,
        sum(good_output_t) as good_output_t

    from {{ ref('stg_operations__production_batches') }}

    group by
        date_trunc('month', production_date)::date,
        plant_id

),

energy_with_factors as (

    select
        e.plant_id,
        e.reporting_month,
        e.energy_type,
        e.quantity,
        e.unit,
        e.cost_inr,
        e.estimated_flag,

        f.factor_value,
        f.factor_unit,

        e.quantity * f.factor_value
            as emissions_kg_co2e

    from energy e

    left join factors f
        on e.energy_type = f.energy_type
       and year(e.reporting_month) = f.reporting_year

),

aggregated as (

    select
        plant_id,
        reporting_month,

        sum(
            case
                when energy_type = 'ELECTRICITY'
                then quantity
                else 0
            end
        ) as electricity_quantity,

        sum(
            case
                when energy_type = 'DIESEL'
                then quantity
                else 0
            end
        ) as diesel_quantity,

        sum(cost_inr)
            as total_energy_cost_inr,

        sum(
            case
                when energy_type = 'ELECTRICITY'
                then emissions_kg_co2e
                else 0
            end
        ) as scope2_emissions_kg_co2e,

        sum(
            case
                when energy_type = 'DIESEL'
                then emissions_kg_co2e
                else 0
            end
        ) as scope1_emissions_kg_co2e

    from energy_with_factors

    group by
        plant_id,
        reporting_month

),

final as (

    select
        a.plant_id,
        a.reporting_month,

        p.good_output_t,

        a.electricity_quantity,
        a.diesel_quantity,
        a.total_energy_cost_inr,

        a.scope1_emissions_kg_co2e,
        a.scope2_emissions_kg_co2e,

        a.scope1_emissions_kg_co2e
            + a.scope2_emissions_kg_co2e
            as total_energy_emissions_kg_co2e,

        case
            when p.good_output_t = 0 then null
            else a.electricity_quantity / p.good_output_t
        end as electricity_per_tonne,

        case
            when p.good_output_t = 0 then null
            else a.diesel_quantity / p.good_output_t
        end as diesel_per_tonne,

        case
            when p.good_output_t = 0 then null
            else a.total_energy_cost_inr / p.good_output_t
        end as energy_cost_inr_per_tonne,

        case
            when p.good_output_t = 0 then null
            else (
                a.scope1_emissions_kg_co2e
                + a.scope2_emissions_kg_co2e
            ) / p.good_output_t
        end as emissions_kg_co2e_per_tonne

    from aggregated a

    left join production p
        on a.plant_id = p.plant_id
       and a.reporting_month = p.reporting_month

)

select *
from final