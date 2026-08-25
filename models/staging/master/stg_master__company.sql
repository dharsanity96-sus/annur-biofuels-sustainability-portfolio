select
    company_id,
    trim(company_name) as company_name,
    trim(legal_name) as legal_name,
    trim(industry) as industry,
    trim(headquarters_city) as headquarters_city,
    trim(state) as state,
    upper(trim(country_code)) as country_code,
    incorporation_date,
    upper(trim(reporting_currency)) as reporting_currency,
    trim(business_size) as business_size,
    data_start_date,
    data_end_date,
    fictional_data_flag

from {{ source('raw_master', 'company') }}