select *
from {{ ref('stg_sales__sales_invoices') }}

where
    (
        payment_status = 'PAID'
        and paid_date is null
    )

    or

    (
        payment_status <> 'PAID'
        and paid_date is not null
    )