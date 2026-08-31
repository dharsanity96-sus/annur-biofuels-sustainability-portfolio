select
    reporting_month,
    plant_id,

    sum(diesel_quantity)
        as diesel_quantity,

    max(diesel_unit)
        as diesel_unit,

    sum(scope1_kg_co2e)
        as scope1_kg_co2e,

    sum(scope1_tco2e)
        as scope1_tco2e

from {{ ref('int_carbon__scope1_diesel') }}

group by
    reporting_month,
    plant_id