select
    upper(trim(reason_code)) as reason_code,
    upper(trim(reason_category)) as reason_category,
    planned_flag,
    trim(description) as description,
    trim(typical_action) as typical_action

from {{ source('raw_reference', 'downtime_reason_codes') }}