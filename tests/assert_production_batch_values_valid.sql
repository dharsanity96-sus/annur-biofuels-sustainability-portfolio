select *
from {{ ref('stg_operations__production_batches') }}

where raw_material_input_t <= 0
   or good_output_t < 0
   or gross_output_t < 0
   or reject_output_t < 0
   or rework_output_t < 0
   or operating_hours < 0
   or planned_hours <= 0
   or batch_end_ts <= batch_start_ts