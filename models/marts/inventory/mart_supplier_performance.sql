with receipts as (

    select
        receipt_id,
        plant_id,
        supplier_id,
        material_id,
        receipt_date,

        net_weight_t,
        moisture_pct,
        foreign_material_pct,

        accepted_weight_t,
        rejected_weight_t,

        purchase_rate_inr_per_t,
        invoice_amount_inr,

        qc_status,
        receipt_status

    from {{ ref('stg_operations__raw_material_receipts') }}

),

suppliers as (

    select
        supplier_id,
        supplier_name,
        supplier_type,
        city,
        state

    from {{ ref('stg_master__suppliers') }}

),

materials as (

    select
        material_id,
        material_name,
        material_category

    from {{ ref('stg_master__raw_materials') }}

),

plants as (

    select
        plant_id,
        plant_name

    from {{ ref('stg_master__plants') }}

),

aggregated as (

    select
        date_trunc('month', r.receipt_date)::date
            as reporting_month,

        r.plant_id,
        p.plant_name,

        r.supplier_id,
        s.supplier_name,
        s.supplier_type,
        s.city as supplier_city,
        s.state as supplier_state,

        r.material_id,
        m.material_name,
        m.material_category,

        count(distinct r.receipt_id)
            as receipt_count,

        sum(r.net_weight_t)
            as received_quantity_t,

        sum(r.accepted_weight_t)
            as accepted_quantity_t,

        sum(r.rejected_weight_t)
            as rejected_quantity_t,

        avg(r.moisture_pct)
            as avg_moisture_pct,

        avg(r.foreign_material_pct)
            as avg_foreign_material_pct,

        case
            when sum(r.net_weight_t) = 0 then null
            else
                sum(r.rejected_weight_t)
                / sum(r.net_weight_t)
                * 100
        end as rejection_pct,

        case
            when sum(r.accepted_weight_t) = 0 then null
            else
                sum(
                    r.purchase_rate_inr_per_t
                    * r.accepted_weight_t
                )
                / sum(r.accepted_weight_t)
        end as weighted_avg_purchase_rate_inr_per_t,

        sum(r.invoice_amount_inr)
            as procurement_value_inr,

        count_if(
            upper(r.qc_status) = 'ACCEPTED'
        ) as qc_accepted_count,

        count_if(
            upper(r.qc_status) <> 'ACCEPTED'
        ) as qc_nonaccepted_count

    from receipts r

    left join suppliers s
        on r.supplier_id = s.supplier_id

    left join materials m
        on r.material_id = m.material_id

    left join plants p
        on r.plant_id = p.plant_id

    group by
        date_trunc('month', r.receipt_date)::date,
        r.plant_id,
        p.plant_name,
        r.supplier_id,
        s.supplier_name,
        s.supplier_type,
        s.city,
        s.state,
        r.material_id,
        m.material_name,
        m.material_category

)

select *
from aggregated