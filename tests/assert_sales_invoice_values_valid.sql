select *
from {{ ref('stg_sales__sales_invoices') }}

where basic_amount_inr < 0
   or freight_recovery_inr < 0
   or tax_amount_inr < 0
   or total_invoice_inr < 0
   or credit_note_amount_inr < 0
   or due_date < invoice_date