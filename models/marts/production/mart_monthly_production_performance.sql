with target_vs_actual as (

    select
        reporting_month,
        plant_id,
        production_target_t,
        actual_production_t,
        production_variance_t,
        production_achievement_pct,
        yield_target_pct,
        actual_yield_pct,
        yield_variance_pct

    from {{ ref('int_production__plant_target_vs_actual') }}

),

machine_performance as (

    select
        reporting_month,
        plant_id,

        sum(production_batch_count) as production_batch_count,
        sum(operating_hours) as operating_hours,
        sum(total_downtime_hours) as total_downtime_hours,
        sum(planned_downtime_hours) as planned_downtime_hours,
        sum(unplanned_downtime_hours) as unplanned_downtime_hours,

        sum(gross_output_t) as gross_output_t,
        sum(good_output_t) as good_output_t,
        sum(reject_output_t) as reject_output_t,

        sum(downtime_production_loss_t) as downtime_production_loss_t,
        sum(maintenance_cost_inr) as maintenance_cost_inr

    from {{ ref('int_production__machine_performance_monthly') }}

    group by
        reporting_month,
        plant_id

),

energy as (

    select
        reporting_month,
        plant_id,
        electricity_quantity,
        diesel_quantity,
        total_energy_cost_inr,
        electricity_per_tonne,
        diesel_per_tonne,
        energy_cost_inr_per_tonne,
        emissions_kg_co2e_per_tonne

    from {{ ref('int_energy__plant_monthly') }}

),

plants as (

    select
        plant_id,
        plant_name,
        city,
        district,
        state

    from {{ ref('stg_master__plants') }}

)

select
    t.reporting_month,

    t.plant_id,
    p.plant_name,
    p.city,
    p.district,
    p.state,

    t.production_target_t,
    t.actual_production_t,
    t.production_variance_t,
    t.production_achievement_pct,

    t.yield_target_pct,
    t.actual_yield_pct,
    t.yield_variance_pct,

    m.production_batch_count,
    m.operating_hours,
    m.total_downtime_hours,
    m.planned_downtime_hours,
    m.unplanned_downtime_hours,

    m.gross_output_t,
    m.good_output_t,
    m.reject_output_t,

    case
        when m.gross_output_t = 0 then null
        else m.reject_output_t / m.gross_output_t * 100
    end as reject_pct,

    m.downtime_production_loss_t,
    m.maintenance_cost_inr,

    e.electricity_quantity,
    e.diesel_quantity,
    e.total_energy_cost_inr,
    e.electricity_per_tonne,
    e.diesel_per_tonne,
    e.energy_cost_inr_per_tonne,
    e.emissions_kg_co2e_per_tonne

from target_vs_actual t

left join machine_performance m
    on t.reporting_month = m.reporting_month
   and t.plant_id = m.plant_id

left join energy e
    on t.reporting_month = e.reporting_month
   and t.plant_id = e.plant_id

left join plants p
    on t.plant_id = p.plant_id