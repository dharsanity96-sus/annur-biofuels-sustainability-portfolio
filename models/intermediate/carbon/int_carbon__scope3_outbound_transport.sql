with dispatches as (

    select
        dispatch_id,
        order_line_id,
        plant_id,
        customer_id,
        product_id,
        dispatch_date,

        dispatched_quantity_t,
        destination_distance_km,

        transporter_name,
        freight_cost_inr

    from {{ ref(
        'stg_sales__dispatches'
    ) }}

    where dispatched_quantity_t > 0
      and destination_distance_km >= 0

),

factors as (

    select
        emission_factor_id,
        scope3_category,
        activity_type,
        activity_unit,
        emission_factor,
        emission_unit,
        valid_from,
        valid_to

    from {{ ref(
        'stg_reference__scope3_emission_factors'
    ) }}

    where scope3_category = 'CATEGORY_9'
      and activity_type = 'ROAD_TRUCK'

),

activity as (

    select
        d.dispatch_id,
        d.order_line_id,
        d.dispatch_date,

        d.plant_id,
        d.customer_id,
        d.product_id,

        d.dispatched_quantity_t,
        d.destination_distance_km,

        d.transporter_name,
        d.freight_cost_inr,

        'ROAD_TRUCK'
            as transport_mode,

        d.dispatched_quantity_t
        * d.destination_distance_km
            as tonne_km

    from dispatches d

),

joined as (

    select
        a.*,

        f.emission_factor_id,
        f.emission_factor,
        f.emission_unit,

        a.tonne_km
        * f.emission_factor
            as scope3_cat9_kg_co2e

    from activity a

    left join factors f
        on a.transport_mode
           = f.activity_type

       and a.dispatch_date
           between f.valid_from
           and f.valid_to

)

select
    *,

    scope3_cat9_kg_co2e / 1000.0
        as scope3_cat9_tco2e

from joined