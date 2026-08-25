with production as (

    select
        batch_id,
        plant_id,
        machine_id,
        shift_id,
        product_id,
        production_date,
        good_output_t

    from {{ ref('stg_operations__production_batches') }}

),

quality as (

    select
        quality_check_id,
        batch_id,
        check_ts,
        moisture_pct,
        ash_pct,
        calorific_value_kcal_kg,
        bulk_density_kg_m3,
        diameter_mm,
        avg_length_mm,
        visual_integrity_score,
        overall_result,
        failure_reason

    from {{ ref('stg_operations__quality_checks') }}

),

base as (

    select
        q.quality_check_id,
        p.batch_id,
        p.plant_id,
        p.machine_id,
        p.shift_id,
        p.product_id,
        p.production_date,
        p.good_output_t,

        q.check_ts,
        q.moisture_pct,
        q.ash_pct,
        q.calorific_value_kcal_kg,
        q.bulk_density_kg_m3,
        q.diameter_mm,
        q.avg_length_mm,
        q.visual_integrity_score,

        q.overall_result as recorded_overall_result,
        q.failure_reason

    from production p

    inner join quality q
        on p.batch_id = q.batch_id

),

parameter_results as (

    select
        b.quality_check_id,
        b.batch_id,
        b.product_id,

        s.parameter_code,
        s.parameter_name,
        s.min_value,
        s.max_value,
        s.critical_flag,

        case

            when s.parameter_code = 'MOISTURE_PCT'
                then b.moisture_pct

            when s.parameter_code = 'ASH_PCT'
                then b.ash_pct

            when s.parameter_code = 'CALORIFIC_VALUE'
                then b.calorific_value_kcal_kg

            when s.parameter_code = 'BULK_DENSITY'
                then b.bulk_density_kg_m3

            when s.parameter_code = 'DIAMETER_MM'
                then b.diameter_mm

            when s.parameter_code = 'AVG_LENGTH_MM'
                then b.avg_length_mm

        end as actual_value

    from base b

    inner join {{ ref('stg_reference__quality_specifications') }} s
        on b.product_id = s.product_id

),

evaluated_parameters as (

    select
        *,

        case

            when actual_value is null
                then false

            when min_value is not null
             and actual_value < min_value
                then false

            when max_value is not null
             and actual_value > max_value
                then false

            else true

        end as parameter_pass_flag

    from parameter_results

),

batch_evaluation as (

    select
        quality_check_id,
        batch_id,

        count(*) as specification_count,

        count_if(
            parameter_pass_flag = false
        ) as failed_specification_count,

        count_if(
            parameter_pass_flag = false
            and critical_flag = true
        ) as critical_failure_count,

        count_if(
            parameter_pass_flag = false
            and critical_flag = false
        ) as noncritical_failure_count

    from evaluated_parameters

    group by
        quality_check_id,
        batch_id

),

final as (

    select
        b.*,

        e.specification_count,
        e.failed_specification_count,
        e.critical_failure_count,
        e.noncritical_failure_count,

        case
            when e.failed_specification_count = 0
                then 'COMPLIANT'
            else 'NON_COMPLIANT'
        end as specification_compliance_status

    from base b

    inner join batch_evaluation e
        on b.quality_check_id = e.quality_check_id
       and b.batch_id = e.batch_id

)

select *
from final