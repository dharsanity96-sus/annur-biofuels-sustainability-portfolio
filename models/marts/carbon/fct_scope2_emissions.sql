select
    reporting_month,
    plant_id,

    sum(electricity_quantity)
        as electricity_quantity,

    max(electricity_unit)
        as electricity_unit,

    sum(scope2_kg_co2e)
        as scope2_kg_co2e,

    sum(scope2_tco2e)
        as scope2_tco2e

from {{ ref('int_carbon__scope2_electricity') }}

group by
    reporting_month,
    plant_id