with opening_inventory as (

    select
        plant_id,
        item_type,
        item_id,
        snapshot_date,
        quantity_t as opening_snapshot_t

    from {{ ref('stg_operations__opening_inventory') }}

),

movements as (

    select
        plant_id,
        movement_date,
        item_type,
        item_id,
        movement_type,
        quantity_change_t

    from {{ ref('stg_operations__inventory_movements') }}

),

monthly_movements as (

    select
        date_trunc('month', movement_date)::date as reporting_month,
        plant_id,
        item_type,
        item_id,

        sum(
            case
                when movement_type in ('RAW_RECEIPT', 'FG_PRODUCTION')
                    then quantity_change_t
                else 0
            end
        ) as stock_in_t,

        sum(
            case
                when movement_type in ('RAW_CONSUMPTION', 'FG_DISPATCH')
                    then abs(quantity_change_t)
                else 0
            end
        ) as stock_out_t,

        sum(quantity_change_t) as net_movement_t

    from movements

    group by
        date_trunc('month', movement_date)::date,
        plant_id,
        item_type,
        item_id

),

with_opening as (

    select
        m.reporting_month,
        m.plant_id,
        m.item_type,
        m.item_id,

        coalesce(o.opening_snapshot_t, 0) as initial_opening_t,

        m.stock_in_t,
        m.stock_out_t,
        m.net_movement_t

    from monthly_movements m

    left join opening_inventory o
        on m.plant_id = o.plant_id
       and m.item_type = o.item_type
       and m.item_id = o.item_id

),

running as (

    select
        reporting_month,
        plant_id,
        item_type,
        item_id,
        initial_opening_t,
        stock_in_t,
        stock_out_t,
        net_movement_t,

        initial_opening_t
        + sum(net_movement_t) over (
            partition by
                plant_id,
                item_type,
                item_id
            order by reporting_month
            rows between unbounded preceding and current row
        ) as closing_balance_t

    from with_opening

)

select
    reporting_month,
    plant_id,
    item_type,
    item_id,

    closing_balance_t - net_movement_t
        as opening_balance_t,

    stock_in_t,
    stock_out_t,
    net_movement_t,
    closing_balance_t

from running