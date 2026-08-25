select *
from {{ ref('stg_operations__production_batches') }}

where abs(
    gross_output_t
    - (
        good_output_t
        + reject_output_t
        + rework_output_t
    )
) > 0.01