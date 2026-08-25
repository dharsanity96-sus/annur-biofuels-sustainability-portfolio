with transaction_total as (

    select
        round(
            sum(net_product_revenue_inr),
            2
        ) as transaction_revenue_inr

    from {{ ref('int_sales__transactions') }}

),

mart_total as (

    select
        round(
            sum(net_product_revenue_inr),
            2
        ) as mart_revenue_inr

    from {{ ref('mart_monthly_sales_performance') }}

)

select
    t.transaction_revenue_inr,
    m.mart_revenue_inr,

    round(
        t.transaction_revenue_inr
        - m.mart_revenue_inr,
        2
    ) as revenue_difference_inr

from transaction_total t
cross join mart_total m

where abs(
    t.transaction_revenue_inr
    - m.mart_revenue_inr
) > 0.01