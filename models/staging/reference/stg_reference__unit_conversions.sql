select
    lower(trim(from_unit)) as from_unit,
    lower(trim(to_unit)) as to_unit,
    multiplier,
    upper(trim(dimension)) as dimension

from {{ source('raw_reference', 'unit_conversions') }}