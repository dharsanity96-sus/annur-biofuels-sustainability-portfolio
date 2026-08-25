with downtime as (

    select
        downtime_event_id,
        machine_id,
        plant_id,
        event_start_ts,
        event_end_ts,
        downtime_minutes,
        reason_code,
        planned_flag,
        production_loss_t,
        maintenance_cost_inr,
        work_order_id,
        resolved_flag

    from {{ ref('stg_operations__machine_downtime') }}

),

reason_lookup as (

    select
        reason_code,
        reason_category,
        planned_flag as reference_planned_flag,
        description,
        typical_action

    from {{ ref('stg_reference__downtime_reason_codes') }}

),

enriched as (

    select
        d.downtime_event_id,
        d.machine_id,
        d.plant_id,

        date_trunc('month', d.event_start_ts)::date
            as reporting_month,

        d.event_start_ts,
        d.event_end_ts,
        d.downtime_minutes,

        d.downtime_minutes / 60.0
            as downtime_hours,

        d.reason_code,
        r.reason_category,

        d.planned_flag,
        r.reference_planned_flag,

        d.production_loss_t,
        d.maintenance_cost_inr,
        d.work_order_id,
        d.resolved_flag

    from downtime d

    left join reason_lookup r
        on d.reason_code = r.reason_code

),

monthly as (

    select
        reporting_month,
        plant_id,
        machine_id,

        count(*) as downtime_event_count,

        sum(downtime_minutes)
            as total_downtime_minutes,

        sum(downtime_hours)
            as total_downtime_hours,

        sum(
            case
                when planned_flag = true
                    then downtime_hours
                else 0
            end
        ) as planned_downtime_hours,

        sum(
            case
                when planned_flag = false
                    then downtime_hours
                else 0
            end
        ) as unplanned_downtime_hours,

        sum(production_loss_t)
            as production_loss_t,

        sum(maintenance_cost_inr)
            as maintenance_cost_inr,

        count_if(resolved_flag = false)
            as unresolved_event_count

    from enriched

    group by
        reporting_month,
        plant_id,
        machine_id

)

select *
from monthly