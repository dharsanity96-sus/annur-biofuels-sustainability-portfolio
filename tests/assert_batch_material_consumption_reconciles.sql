with material_totals as (

    select
        batch_id,
        sum(quantity_consumed_t) as detailed_material_input_t

    from {{ ref('stg_operations__batch_material_consumption') }}

    group by batch_id

),

production as (

    select
        batch_id,
        raw_material_input_t

    from {{ ref('stg_operations__production_batches') }}

)

select
    p.batch_id,
    p.raw_material_input_t,
    m.detailed_material_input_t,
    p.raw_material_input_t - m.detailed_material_input_t as difference_t

from production p

left join material_totals m
    on p.batch_id = m.batch_id

where m.batch_id is null

   or abs(
        p.raw_material_input_t
        - m.detailed_material_input_t
   ) > 0.05