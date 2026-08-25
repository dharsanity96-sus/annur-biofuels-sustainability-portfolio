select
    batch_id,
    sum(blend_percentage) as total_blend_percentage

from {{ ref('stg_operations__batch_material_consumption') }}

group by batch_id

having abs(sum(blend_percentage) - 100) > 0.1