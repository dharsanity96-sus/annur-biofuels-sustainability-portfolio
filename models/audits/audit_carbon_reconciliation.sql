select
    reporting_month,
    plant_id,
    plant_name,

    scope1_tco2e,
    scope2_tco2e,
    scope3_tco2e,
    total_tco2e,

    scope3_cat1_tco2e,
    scope3_cat4_tco2e,
    scope3_cat5_tco2e,
    scope3_cat9_tco2e

from {{ ref('mart_carbon_emissions') }}

where
    abs(
        total_tco2e
        - (
            scope1_tco2e
            + scope2_tco2e
            + scope3_tco2e
        )
    ) > 0.001

    or

    abs(
        scope3_tco2e
        - (
            scope3_cat1_tco2e
            + scope3_cat4_tco2e
            + scope3_cat5_tco2e
            + scope3_cat9_tco2e
        )
    ) > 0.001

    or total_tco2e < 0