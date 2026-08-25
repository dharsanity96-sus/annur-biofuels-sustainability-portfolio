with production as (

    select
        date_trunc('month', production_date)::date
            as reporting_month,

        plant_id,
        machine_id,

        count(*) as production_batch_count,

        sum(planned_hours)
            as planned_production_hours,

        sum(operating_hours)
            as operating_hours,

        sum(raw_material_input_t)
            as raw_material_input_t,

        sum(gross_output_t)
            as gross_output_t,

        sum(good_output_t)
            as good_output_t,

        sum(reject_output_t)
            as reject_output_t,

        sum(rework_output_t)
            as rework_output_t

    from {{ ref('stg_operations__production_batches') }}

    group by
        date_trunc('month', production_date)::date,
        plant_id,
        machine_id

),

downtime as (

    select
        reporting_month,
        plant_id,
        machine_id,

        downtime_event_count,
        total_downtime_hours,
        planned_downtime_hours,
        unplanned_downtime_hours,
        production_loss_t,
        maintenance_cost_inr,
        unresolved_event_count

    from {{ ref('int_production__machine_downtime_monthly') }}

),

machines as (

    select
        machine_id,
        plant_id,
        machine_name,
        machine_type,
        rated_capacity_tph

    from {{ ref('stg_master__machines') }}

),

combined as (

    select
        p.reporting_month,
        p.plant_id,
        p.machine_id,

        m.machine_name,
        m.machine_type,
        m.rated_capacity_tph,

        p.production_batch_count,
        p.planned_production_hours,
        p.operating_hours,

        coalesce(d.total_downtime_hours, 0)
            as total_downtime_hours,

        coalesce(d.planned_downtime_hours, 0)
            as planned_downtime_hours,

        coalesce(d.unplanned_downtime_hours, 0)
            as unplanned_downtime_hours,

        coalesce(d.downtime_event_count, 0)
            as downtime_event_count,

        coalesce(d.production_loss_t, 0)
            as downtime_production_loss_t,

        coalesce(d.maintenance_cost_inr, 0)
            as maintenance_cost_inr,

        coalesce(d.unresolved_event_count, 0)
            as unresolved_event_count,

        p.raw_material_input_t,
        p.gross_output_t,
        p.good_output_t,
        p.reject_output_t,
        p.rework_output_t

    from production p

    left join downtime d
        on p.reporting_month = d.reporting_month
       and p.plant_id = d.plant_id
       and p.machine_id = d.machine_id

    left join machines m
        on p.machine_id = m.machine_id
       and p.plant_id = m.plant_id

)

select
    *,

    case
        when raw_material_input_t = 0 then null
        else good_output_t / raw_material_input_t
    end as production_yield_ratio,

    case
        when planned_production_hours = 0 then null
        else operating_hours / planned_production_hours
    end as operating_utilization_ratio,

    case
        when operating_hours = 0 then null
        else good_output_t / operating_hours
    end as actual_good_output_tph,

    case
        when rated_capacity_tph = 0
          or operating_hours = 0
            then null
        else
            good_output_t
            / (rated_capacity_tph * operating_hours)
    end as rated_capacity_utilization_ratio,

    case
        when gross_output_t = 0 then null
        else reject_output_t / gross_output_t
    end as reject_ratio

from combined