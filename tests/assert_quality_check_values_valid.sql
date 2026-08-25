select *
from {{ ref('stg_operations__quality_checks') }}

where moisture_pct < 0
   or moisture_pct > 100
   or ash_pct < 0
   or ash_pct > 100
   or calorific_value_kcal_kg <= 0
   or bulk_density_kg_m3 <= 0
   or diameter_mm <= 0
   or avg_length_mm <= 0
   or visual_integrity_score < 0
   or visual_integrity_score > 100