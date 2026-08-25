with quality as (

    select
        production_date,
        plant_id,
        product_id,

        recorded_overall_result,
        specification_compliance_status,

        failed_specification_count,
        critical_failure_count,
        noncritical_failure_count,

        moisture_pct,
        ash_pct,
        calorific_value_kcal_kg,
        bulk_density_kg_m3,
        diameter_mm,
        avg_length_mm,

        good_output_t

    from {{ ref('int_production__batch_quality_compliance') }}

),

plants as (

    select
        plant_id,
        plant_name

    from {{ ref('stg_master__plants') }}

),

products as (

    select
        product_id,
        product_name,
        diameter_mm as standard_diameter_mm

    from {{ ref('stg_master__products') }}

),

aggregated as (

    select
        date_trunc('month', q.production_date)::date
            as reporting_month,

        q.plant_id,
        p.plant_name,

        q.product_id,
        pr.product_name,
        pr.standard_diameter_mm,

        count(*) as batch_count,

        count_if(
            q.specification_compliance_status = 'COMPLIANT'
        ) as compliant_batch_count,

        count_if(
            q.specification_compliance_status = 'NON_COMPLIANT'
        ) as noncompliant_batch_count,

        count_if(
            q.recorded_overall_result = 'PASS'
        ) as recorded_pass_count,

        count_if(
            q.recorded_overall_result = 'CONDITIONAL'
        ) as recorded_conditional_count,

        count_if(
            q.recorded_overall_result = 'FAIL'
        ) as recorded_fail_count,

        sum(q.failed_specification_count)
            as total_specification_failures,

        sum(q.critical_failure_count)
            as critical_failure_count,

        sum(q.noncritical_failure_count)
            as noncritical_failure_count,

        avg(q.moisture_pct)
            as avg_moisture_pct,

        avg(q.ash_pct)
            as avg_ash_pct,

        avg(q.calorific_value_kcal_kg)
            as avg_calorific_value_kcal_kg,

        avg(q.bulk_density_kg_m3)
            as avg_bulk_density_kg_m3,

        avg(q.diameter_mm)
            as avg_diameter_mm,

        avg(q.avg_length_mm)
            as avg_length_mm,

        sum(q.good_output_t)
            as good_output_t

    from quality q

    left join plants p
        on q.plant_id = p.plant_id

    left join products pr
        on q.product_id = pr.product_id

    group by
        date_trunc('month', q.production_date)::date,
        q.plant_id,
        p.plant_name,
        q.product_id,
        pr.product_name,
        pr.standard_diameter_mm

)

select
    *,

    case
        when batch_count = 0 then null
        else compliant_batch_count * 100.0 / batch_count
    end as compliance_pct,

    case
        when batch_count = 0 then null
        else recorded_pass_count * 100.0 / batch_count
    end as recorded_pass_pct,

    case
        when batch_count = 0 then null
        else recorded_fail_count * 100.0 / batch_count
    end as recorded_fail_pct

from aggregated