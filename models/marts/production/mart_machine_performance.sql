with machine_perf as (

    select
        reporting_month,
        plant_id,
        machine_id,
        machine_name,
        machine_type,
        rated_capacity_tph,

        production_batch_count,
        planned_production_hours,
        operating_hours,

        total_downtime_hours,
        planned_downtime_hours,
        unplanned_downtime_hours,
        downtime_event_count,

        raw_material_input_t,
        gross_output_t,
        good_output_t,
        reject_output_t,
        rework_output_t,

        downtime_production_loss_t,
        maintenance_cost_inr,
        unresolved_event_count,

        production_yield_ratio,
        operating_utilization_ratio,
        actual_good_output_tph,
        rated_capacity_utilization_ratio,
        reject_ratio

    from {{ ref('int_production__machine_performance_monthly') }}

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
    m.reporting_month,

    m.plant_id,
    p.plant_name,
    p.city,
    p.district,
    p.state,

    m.machine_id,
    m.machine_name,
    m.machine_type,
    m.rated_capacity_tph,

    m.production_batch_count,

    m.planned_production_hours,
    m.operating_hours,

    m.total_downtime_hours,
    m.planned_downtime_hours,
    m.unplanned_downtime_hours,
    m.downtime_event_count,

    m.raw_material_input_t,
    m.gross_output_t,
    m.good_output_t,
    m.reject_output_t,
    m.rework_output_t,

    m.downtime_production_loss_t,
    m.maintenance_cost_inr,
    m.unresolved_event_count,

    m.production_yield_ratio * 100
        as production_yield_pct,

    m.operating_utilization_ratio * 100
        as operating_utilization_pct,

    m.actual_good_output_tph,

    m.rated_capacity_utilization_ratio * 100
        as rated_capacity_utilization_pct,

    m.reject_ratio * 100
        as reject_pct

from machine_perf m

left join plants p
    on m.plant_id = p.plant_id