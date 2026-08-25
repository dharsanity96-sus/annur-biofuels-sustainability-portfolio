with transactions as (

    select
        invoice_id,
        dispatch_id,
        order_id,
        plant_id,

        customer_id,
        customer_name,
        industry_segment,
        customer_city,
        customer_state,
        customer_tier,

        invoice_date,
        due_date,
        paid_date,
        payment_status,
        payment_days,

        total_invoice_inr,
        credit_note_amount_inr,
        net_invoice_revenue_inr

    from {{ ref('int_sales__transactions') }}

),

snapshot as (

    select
        max(invoice_date) as as_of_date
    from transactions

),

final as (

    select
        t.*,

        s.as_of_date,

        case
            when t.payment_status = 'PAID'
                then 'PAID'

            when t.due_date < s.as_of_date
                then 'OVERDUE'

            else 'OUTSTANDING'
        end as receivable_status,

        case
            when t.payment_status = 'PAID'
                then 0
            else t.net_invoice_revenue_inr
        end as outstanding_amount_inr,

        case
            when t.payment_status <> 'PAID'
             and t.due_date < s.as_of_date
                then t.net_invoice_revenue_inr
            else 0
        end as overdue_amount_inr,

        case
            when t.payment_status = 'PAID'
                then greatest(
                    datediff('day', t.due_date, t.paid_date),
                    0
                )

            when t.due_date < s.as_of_date
                then datediff(
                    'day',
                    t.due_date,
                    s.as_of_date
                )

            else 0
        end as overdue_days,

        case
            when t.payment_status = 'PAID'
                then null

            when t.due_date >= s.as_of_date
                then 'NOT DUE'

            when datediff(
                'day',
                t.due_date,
                s.as_of_date
            ) between 1 and 30
                then '1-30 DAYS'

            when datediff(
                'day',
                t.due_date,
                s.as_of_date
            ) between 31 and 60
                then '31-60 DAYS'

            when datediff(
                'day',
                t.due_date,
                s.as_of_date
            ) between 61 and 90
                then '61-90 DAYS'

            else '90+ DAYS'
        end as aging_bucket

    from transactions t
    cross join snapshot s

)

select *
from final