with scope1 as (

    select
        reporting_month,
        plant_id,
        scope1_tco2e

    from {{ ref('fct_scope1_emissions') }}

),

scope2 as (

    select
        reporting_month,
        plant_id,
        scope2_tco2e

    from {{ ref('fct_scope2_emissions') }}

),

scope3 as (

    select
        reporting_month,
        plant_id,

        scope3_cat1_tco2e,
        scope3_cat4_tco2e,
        scope3_cat5_tco2e,
        scope3_cat9_tco2e,

        scope3_tco2e

    from {{ ref('fct_scope3_emissions') }}

),

production as (

    select
        reporting_month,
        plant_id,
        actual_production_t

    from {{ ref(
        'mart_monthly_production_performance'
    ) }}

),

plants as (

    select
        plant_id,
        plant_name

    from {{ ref('stg_master__plants') }}

),

plant_months as (

    select reporting_month, plant_id from scope1

    union

    select reporting_month, plant_id from scope2

    union

    select reporting_month, plant_id from scope3

)

select
    pm.reporting_month,
    pm.plant_id,
    p.plant_name,

    coalesce(s1.scope1_tco2e, 0)
        as scope1_tco2e,

    coalesce(s2.scope2_tco2e, 0)
        as scope2_tco2e,

    coalesce(s3.scope3_cat1_tco2e, 0)
        as scope3_cat1_tco2e,

    coalesce(s3.scope3_cat4_tco2e, 0)
        as scope3_cat4_tco2e,

    coalesce(s3.scope3_cat5_tco2e, 0)
        as scope3_cat5_tco2e,

    coalesce(s3.scope3_cat9_tco2e, 0)
        as scope3_cat9_tco2e,

    coalesce(s3.scope3_tco2e, 0)
        as scope3_tco2e,

    coalesce(s1.scope1_tco2e, 0)
    + coalesce(s2.scope2_tco2e, 0)
    + coalesce(s3.scope3_tco2e, 0)
        as total_tco2e,

    pr.actual_production_t,

    case
        when pr.actual_production_t = 0
            then null
        else
            (
                (
                    coalesce(s1.scope1_tco2e, 0)
                    + coalesce(s2.scope2_tco2e, 0)
                    + coalesce(s3.scope3_tco2e, 0)
                )
                * 1000
            )
            / pr.actual_production_t
    end as emissions_kg_co2e_per_tonne,

    case
        when (
            coalesce(s1.scope1_tco2e, 0)
            + coalesce(s2.scope2_tco2e, 0)
            + coalesce(s3.scope3_tco2e, 0)
        ) = 0
            then null
        else
            coalesce(s1.scope1_tco2e, 0)
            /
            (
                coalesce(s1.scope1_tco2e, 0)
                + coalesce(s2.scope2_tco2e, 0)
                + coalesce(s3.scope3_tco2e, 0)
            )
            * 100
    end as scope1_share_pct,

    case
        when (
            coalesce(s1.scope1_tco2e, 0)
            + coalesce(s2.scope2_tco2e, 0)
            + coalesce(s3.scope3_tco2e, 0)
        ) = 0
            then null
        else
            coalesce(s2.scope2_tco2e, 0)
            /
            (
                coalesce(s1.scope1_tco2e, 0)
                + coalesce(s2.scope2_tco2e, 0)
                + coalesce(s3.scope3_tco2e, 0)
            )
            * 100
    end as scope2_share_pct,

    case
        when (
            coalesce(s1.scope1_tco2e, 0)
            + coalesce(s2.scope2_tco2e, 0)
            + coalesce(s3.scope3_tco2e, 0)
        ) = 0
            then null
        else
            coalesce(s3.scope3_tco2e, 0)
            /
            (
                coalesce(s1.scope1_tco2e, 0)
                + coalesce(s2.scope2_tco2e, 0)
                + coalesce(s3.scope3_tco2e, 0)
            )
            * 100
    end as scope3_share_pct

from plant_months pm

left join scope1 s1
    on pm.reporting_month = s1.reporting_month
   and pm.plant_id = s1.plant_id

left join scope2 s2
    on pm.reporting_month = s2.reporting_month
   and pm.plant_id = s2.plant_id

left join scope3 s3
    on pm.reporting_month = s3.reporting_month
   and pm.plant_id = s3.plant_id

left join production pr
    on pm.reporting_month = pr.reporting_month
   and pm.plant_id = pr.plant_id

left join plants p
    on pm.plant_id = p.plant_id