select
    invoice_id,
    basic_amount_inr,
    freight_recovery_inr,
    tax_amount_inr,
    total_invoice_inr,

    basic_amount_inr
        + freight_recovery_inr
        + tax_amount_inr
        as calculated_total_invoice_inr

from {{ ref('stg_sales__sales_invoices') }}

where abs(
    total_invoice_inr
    - (
        basic_amount_inr
        + freight_recovery_inr
        + tax_amount_inr
      )
) > 0.01