with production as (

    select
        reporting_month,
        plant_id,
        plant_name,

        production_target_t,
        actual_production_t,
        production_achievement_pct,

        actual_yield_pct,
        reject_pct,

        total_downtime_hours,
        unplanned_downtime_hours,
        downtime_production_loss_t,

        maintenance_cost_inr,

        total_energy_cost_inr,
        energy_cost_inr_per_tonne,
        emissions_kg_co2e_per_tonne

    from {{ ref('mart_monthly_production_performance') }}

),

sales as (

    select
        reporting_month,
        plant_id,

        sales_target_t,
        actual_sales_t,
        sales_achievement_pct,

        net_product_revenue_inr,
        avg_realized_price_inr_per_t,

        active_customer_count,
        order_count,
        dispatch_count,
        invoice_count

    from {{ ref('mart_monthly_sales_performance') }}

),

inventory as (

    select
        reporting_month,
        plant_id,

        sum(
            case
                when item_type = 'RAW_MATERIAL'
                then closing_balance_t
                else 0
            end
        ) as raw_material_closing_inventory_t,

        sum(
            case
                when item_type = 'FINISHED_GOOD'
                then closing_balance_t
                else 0
            end
        ) as finished_good_closing_inventory_t

    from {{ ref('mart_inventory_status') }}

    group by
        reporting_month,
        plant_id

),

receivables as (

    select
        date_trunc('month', invoice_date)::date as reporting_month,
        plant_id,

        sum(outstanding_amount_inr)
            as outstanding_receivables_inr,

        sum(overdue_amount_inr)
            as overdue_receivables_inr,

        count_if(receivable_status = 'OVERDUE')
            as overdue_invoice_count

    from {{ ref('mart_receivables') }}

    group by
        date_trunc('month', invoice_date)::date,
        plant_id

),

plant_months as (

    select reporting_month, plant_id from production

    union

    select reporting_month, plant_id from sales

    union

    select reporting_month, plant_id from inventory

    union

    select reporting_month, plant_id from receivables

)

select
    pm.reporting_month,
    pm.plant_id,

    p.plant_name,

    p.production_target_t,
    p.actual_production_t,
    p.production_achievement_pct,

    p.actual_yield_pct,
    p.reject_pct,

    p.total_downtime_hours,
    p.unplanned_downtime_hours,
    p.downtime_production_loss_t,

    p.maintenance_cost_inr,

    p.total_energy_cost_inr,
    p.energy_cost_inr_per_tonne,
    p.emissions_kg_co2e_per_tonne,

    s.sales_target_t,
    s.actual_sales_t,
    s.sales_achievement_pct,

    s.net_product_revenue_inr,
    s.avg_realized_price_inr_per_t,

    s.active_customer_count,
    s.order_count,
    s.dispatch_count,
    s.invoice_count,

    i.raw_material_closing_inventory_t,
    i.finished_good_closing_inventory_t,

    r.outstanding_receivables_inr,
    r.overdue_receivables_inr,
    r.overdue_invoice_count,

    case
        when p.actual_production_t = 0 then null
        else
            s.actual_sales_t
            / p.actual_production_t
            * 100
    end as sales_to_production_pct

from plant_months pm

left join production p
    on pm.reporting_month = p.reporting_month
   and pm.plant_id = p.plant_id

left join sales s
    on pm.reporting_month = s.reporting_month
   and pm.plant_id = s.plant_id

left join inventory i
    on pm.reporting_month = i.reporting_month
   and pm.plant_id = i.plant_id

left join receivables r
    on pm.reporting_month = r.reporting_month
   and pm.plant_id = r.plant_id