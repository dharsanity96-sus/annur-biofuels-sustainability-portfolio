with production as (

    select
        date_trunc('month', production_date)::date as reporting_month,
        plant_id,

        sum(good_output_t) as actual_production_t,

        case
            when sum(raw_material_input_t) = 0 then null
            else
                sum(good_output_t)
                / sum(raw_material_input_t)
                * 100
        end as actual_yield_pct

    from {{ ref('stg_operations__production_batches') }}

    group by
        date_trunc('month', production_date)::date,
        plant_id

),

targets as (

    select
        target_id,
        plant_id,
        reporting_month,
        production_target_t,
        sales_target_t,
        yield_target_pct

    from {{ ref('stg_operations__monthly_targets') }}

),

combined as (

    select
        t.target_id,
        t.reporting_month,
        t.plant_id,

        t.production_target_t,
        p.actual_production_t,

        p.actual_production_t - t.production_target_t
            as production_variance_t,

        case
            when t.production_target_t = 0 then null
            else
                p.actual_production_t
                / t.production_target_t
                * 100
        end as production_achievement_pct,

        t.yield_target_pct,
        p.actual_yield_pct,

        p.actual_yield_pct - t.yield_target_pct
            as yield_variance_pct,

        t.sales_target_t

    from targets t

    left join production p
        on t.plant_id = p.plant_id
       and t.reporting_month = p.reporting_month

)

select *
from combined