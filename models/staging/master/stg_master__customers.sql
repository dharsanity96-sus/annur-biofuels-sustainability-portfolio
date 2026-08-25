select
    customer_id,
    trim(customer_name) as customer_name,
    upper(trim(industry_segment)) as industry_segment,
    trim(city) as city,
    trim(state) as state,
    upper(trim(country_code)) as country_code,
    credit_terms_days,
    preferred_product_id,
    upper(trim(customer_tier)) as customer_tier,
    active_from,
    active_to,
    active_flag

from {{ source('raw_master', 'customers') }}