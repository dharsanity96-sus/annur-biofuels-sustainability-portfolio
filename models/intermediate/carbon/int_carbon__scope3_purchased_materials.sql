with receipts as (

    select
        receipt_id,
        plant_id,
        supplier_id,
        material_id,
        receipt_date,
        accepted_weight_t

    from {{ ref(
        'stg_operations__raw_material_receipts'
    ) }}

    where accepted_weight_t > 0

),

materials as (

    select
        material_id,
        material_name,
        material_category

    from {{ ref(
        'stg_master__raw_materials'
    ) }}

),

factors as (

    select
        emission_factor_id,
        scope3_category,
        activity_type,
        activity_unit,
        emission_factor,
        emission_unit,
        valid_from,
        valid_to

    from {{ ref(
        'stg_reference__scope3_emission_factors'
    ) }}

    where scope3_category = 'CATEGORY_1'

),

mapped as (

    select
        r.receipt_id,
        r.receipt_date,
        r.plant_id,
        r.supplier_id,
        r.material_id,

        m.material_name,
        m.material_category,

        r.accepted_weight_t
            as purchased_quantity_t,

        case

            when m.material_name =
                'COCONUT_SHELL_POWDER'
                then 'COCONUT_SHELL'

            when m.material_name =
                'COFFEE_HUSK'
                then 'OTHER_BIOMASS'

            when m.material_name =
                'TEA_WASTE'
                then 'OTHER_BIOMASS'

            else upper(
                replace(
                    trim(m.material_name),
                    ' ',
                    '_'
                )
            )

        end as factor_activity_type

    from receipts r

    left join materials m
        on r.material_id = m.material_id

),

joined as (

    select
        m.receipt_id,
        m.receipt_date,
        m.plant_id,
        m.supplier_id,
        m.material_id,

        m.material_name,
        m.material_category,

        m.factor_activity_type,

        m.purchased_quantity_t,

        f.emission_factor_id,
        f.emission_factor,
        f.emission_unit,

        m.purchased_quantity_t
        * f.emission_factor
            as scope3_cat1_kg_co2e

    from mapped m

    left join factors f
        on m.factor_activity_type
           = f.activity_type

       and m.receipt_date
           between f.valid_from
           and f.valid_to

)

select
    *,

    scope3_cat1_kg_co2e / 1000.0
        as scope3_cat1_tco2e

from joined