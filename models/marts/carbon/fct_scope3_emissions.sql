with cat1 as (

    select
        date_trunc('month', receipt_date)::date
            as reporting_month,

        plant_id,

        sum(scope3_cat1_kg_co2e)
            as cat1_kg_co2e,

        sum(scope3_cat1_tco2e)
            as cat1_tco2e

    from {{ ref(
        'int_carbon__scope3_purchased_materials'
    ) }}

    group by
        date_trunc('month', receipt_date)::date,
        plant_id
),

cat4 as (

    select
        reporting_month,
        plant_id,

        sum(scope3_cat4_kg_co2e)
            as cat4_kg_co2e,

        sum(scope3_cat4_tco2e)
            as cat4_tco2e

    from {{ ref(
        'int_carbon__scope3_inbound_transport'
    ) }}

    group by
        reporting_month,
        plant_id
),

cat5 as (

    select
        reporting_month,
        plant_id,

        sum(scope3_cat5_kg_co2e)
            as cat5_kg_co2e,

        sum(scope3_cat5_tco2e)
            as cat5_tco2e

    from {{ ref(
        'int_carbon__scope3_waste_generated'
    ) }}

    group by
        reporting_month,
        plant_id
),

cat9 as (

    select
        date_trunc('month', dispatch_date)::date
            as reporting_month,

        plant_id,

        sum(scope3_cat9_kg_co2e)
            as cat9_kg_co2e,

        sum(scope3_cat9_tco2e)
            as cat9_tco2e

    from {{ ref(
        'int_carbon__scope3_outbound_transport'
    ) }}

    group by
        date_trunc('month', dispatch_date)::date,
        plant_id
),

plant_months as (

    select reporting_month, plant_id from cat1

    union

    select reporting_month, plant_id from cat4

    union

    select reporting_month, plant_id from cat5

    union

    select reporting_month, plant_id from cat9

)

select
    pm.reporting_month,
    pm.plant_id,

    coalesce(c1.cat1_kg_co2e, 0)
        as scope3_cat1_kg_co2e,

    coalesce(c4.cat4_kg_co2e, 0)
        as scope3_cat4_kg_co2e,

    coalesce(c5.cat5_kg_co2e, 0)
        as scope3_cat5_kg_co2e,

    coalesce(c9.cat9_kg_co2e, 0)
        as scope3_cat9_kg_co2e,

    coalesce(c1.cat1_tco2e, 0)
        as scope3_cat1_tco2e,

    coalesce(c4.cat4_tco2e, 0)
        as scope3_cat4_tco2e,

    coalesce(c5.cat5_tco2e, 0)
        as scope3_cat5_tco2e,

    coalesce(c9.cat9_tco2e, 0)
        as scope3_cat9_tco2e,

    coalesce(c1.cat1_tco2e, 0)
    + coalesce(c4.cat4_tco2e, 0)
    + coalesce(c5.cat5_tco2e, 0)
    + coalesce(c9.cat9_tco2e, 0)
        as scope3_tco2e

from plant_months pm

left join cat1 c1
    on pm.reporting_month = c1.reporting_month
   and pm.plant_id = c1.plant_id

left join cat4 c4
    on pm.reporting_month = c4.reporting_month
   and pm.plant_id = c4.plant_id

left join cat5 c5
    on pm.reporting_month = c5.reporting_month
   and pm.plant_id = c5.plant_id

left join cat9 c9
    on pm.reporting_month = c9.reporting_month
   and pm.plant_id = c9.plant_id