with activity_months as (

    select
        reporting_month,
        plant_id
    from {{ ref('int_production__plant_target_vs_actual') }}

    union

    select
        reporting_month,
        plant_id
    from {{ ref('int_sales__monthly_target_vs_actual') }}

),

targets as (

    select
        reporting_month,
        plant_id,
        production_target_t,
        sales_target_t,
        yield_target_pct

    from {{ ref('stg_operations__monthly_targets') }}

)

select
    a.reporting_month,
    a.plant_id,

    t.production_target_t,
    t.sales_target_t,
    t.yield_target_pct,

    case
        when t.plant_id is null
            then 'MISSING_TARGET'
        else 'TARGET_AVAILABLE'
    end as target_status

from activity_months a

left join targets t
    on a.reporting_month = t.reporting_month
   and a.plant_id = t.plant_id

where t.plant_id is null