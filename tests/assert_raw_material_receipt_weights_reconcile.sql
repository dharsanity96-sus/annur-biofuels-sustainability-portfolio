select *
from {{ ref('stg_operations__raw_material_receipts') }}

where
    abs(
        net_weight_t
        - (gross_weight_t - tare_weight_t)
    ) > 0.01

    or

    abs(
        net_weight_t
        - (accepted_weight_t + rejected_weight_t)
    ) > 0.01