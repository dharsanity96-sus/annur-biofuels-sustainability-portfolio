with scope1 as (

    select
        'SCOPE_1' as scope_name,
        energy_record_id as activity_id,
        reporting_month,
        plant_id

    from {{ ref('int_carbon__scope1_diesel') }}

    where emission_factor is null
),

scope2 as (

    select
        'SCOPE_2' as scope_name,
        energy_record_id as activity_id,
        reporting_month,
        plant_id

    from {{ ref('int_carbon__scope2_electricity') }}

    where emission_factor is null
),

cat1 as (

    select
        'SCOPE_3_CATEGORY_1' as scope_name,
        receipt_id as activity_id,
        receipt_date as reporting_month,
        plant_id

    from {{ ref('int_carbon__scope3_purchased_materials') }}

    where emission_factor is null
),

cat4 as (

    select
        'SCOPE_3_CATEGORY_4' as scope_name,
        activity_id,
        reporting_month,
        plant_id

    from {{ ref('int_carbon__scope3_inbound_transport') }}

    where emission_factor is null
),

cat5 as (

    select
        'SCOPE_3_CATEGORY_5' as scope_name,
        activity_id,
        reporting_month,
        plant_id

    from {{ ref('int_carbon__scope3_waste_generated') }}

    where emission_factor is null
),

cat9 as (

    select
        'SCOPE_3_CATEGORY_9' as scope_name,
        dispatch_id as activity_id,
        dispatch_date as reporting_month,
        plant_id

    from {{ ref('int_carbon__scope3_outbound_transport') }}

    where emission_factor is null
)

select * from scope1
union all
select * from scope2
union all
select * from cat1
union all
select * from cat4
union all
select * from cat5
union all
select * from cat9