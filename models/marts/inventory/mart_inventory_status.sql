with inventory as (

    select
        reporting_month,
        plant_id,
        item_type,
        item_id,
        opening_balance_t,
        stock_in_t,
        stock_out_t,
        net_movement_t,
        closing_balance_t

    from {{ ref('int_inventory__monthly_balance') }}

),

raw_materials as (

    select
        material_id,
        material_name,
        material_category

    from {{ ref('stg_master__raw_materials') }}

),

products as (

    select
        product_id,
        product_name,
        product_grade,
        diameter_mm

    from {{ ref('stg_master__products') }}

),

plants as (

    select
        plant_id,
        plant_name,
        city,
        district,
        state

    from {{ ref('stg_master__plants') }}

),

enriched as (

    select
        i.reporting_month,
        i.plant_id,
        p.plant_name,
        p.city,
        p.district,
        p.state,

        i.item_type,
        i.item_id,

        case
            when i.item_type = 'RAW_MATERIAL'
                then rm.material_name

            when i.item_type = 'FINISHED_GOOD'
                then pr.product_name

            else i.item_id
        end as item_name,

        case
            when i.item_type = 'RAW_MATERIAL'
                then rm.material_category

            when i.item_type = 'FINISHED_GOOD'
                then pr.product_grade

            else null
        end as item_category,

        pr.diameter_mm as product_diameter_mm,

        i.opening_balance_t,
        i.stock_in_t,
        i.stock_out_t,
        i.net_movement_t,
        i.closing_balance_t

    from inventory i

    left join plants p
        on i.plant_id = p.plant_id

    left join raw_materials rm
        on i.item_type = 'RAW_MATERIAL'
       and i.item_id = rm.material_id

    left join products pr
        on i.item_type = 'FINISHED_GOOD'
       and i.item_id = pr.product_id

)

select *
from enriched