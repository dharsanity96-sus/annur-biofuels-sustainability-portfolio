select *
from {{ ref('stg_operations__quality_checks') }}

where
    (
        overall_result = 'PASS'
        and failure_reason is not null
    )

    or

    (
        overall_result = 'FAIL'
        and failure_reason is null
    )