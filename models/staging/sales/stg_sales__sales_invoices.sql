select
    invoice_id,
    dispatch_id,
    invoice_date,
    basic_amount_inr,
    freight_recovery_inr,
    tax_amount_inr,
    total_invoice_inr,
    due_date,
    upper(trim(payment_status)) as payment_status,
    paid_date,
    credit_note_amount_inr

from {{ source('raw_sales', 'sales_invoices') }}