with supplier_procurement as (

    select
        reporting_month,
        plant_id,
        plant_name,

        material_id,
        material_name,
        material_category,

        supplier_id,

        receipt_count,
        received_quantity_t,
        accepted_quantity_t,
        rejected_quantity_t,

        avg_moisture_pct,
        avg_foreign_material_pct,

        procurement_value_inr

    from {{ ref('mart_supplier_performance') }}

),

aggregated as (

    select
        reporting_month,
        plant_id,
        plant_name,

        material_id,
        material_name,
        material_category,

        count(distinct supplier_id)
            as supplier_count,

        sum(receipt_count)
            as receipt_count,

        sum(received_quantity_t)
            as received_quantity_t,

        sum(accepted_quantity_t)
            as accepted_quantity_t,

        sum(rejected_quantity_t)
            as rejected_quantity_t,

        case
            when sum(received_quantity_t) = 0 then null
            else
                sum(rejected_quantity_t)
                / sum(received_quantity_t)
                * 100
        end as rejection_pct,

        case
            when sum(received_quantity_t) = 0 then null
            else
                sum(
                    avg_moisture_pct
                    * received_quantity_t
                )
                / sum(received_quantity_t)
        end as weighted_avg_moisture_pct,

        case
            when sum(received_quantity_t) = 0 then null
            else
                sum(
                    avg_foreign_material_pct
                    * received_quantity_t
                )
                / sum(received_quantity_t)
        end as weighted_avg_foreign_material_pct,

        sum(procurement_value_inr)
            as procurement_value_inr,

        case
            when sum(accepted_quantity_t) = 0 then null
            else
                sum(procurement_value_inr)
                / sum(accepted_quantity_t)
        end as procurement_cost_inr_per_accepted_t

    from supplier_procurement

    group by
        reporting_month,
        plant_id,
        plant_name,
        material_id,
        material_name,
        material_category

)

select *
from aggregated