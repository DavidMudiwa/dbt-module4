{{
    config(
        materialized='table'
    )
}}

with green_tripdata as (
    select *,
        'Green' as service_type
    from {{ ref('staging_green') }}
),
yellow_tripdata as (
    select  *,
        'Yellow' as service_type
    from {{ ref('staging_yellow') }}
),

combined_trips as (
    select * from green_tripdata
    union all
    select * from yellow_tripdata
),

dim_zones as (
    select * from {{ ref('dim_zones') }}
    where borough != 'Unknown'
)

select
    combined_trips.trip_id,
    combined_trips.vendor_id,
    combined_trips.service_type,
    combined_trips.rate_code_id,

    -- Location details (enriched with human-readable zone names from dimension)
    combined_trips.pickup_location_id,
    pz.borough as pickup_borough,
    pz.zone as pickup_zone,
    combined_trips.dropoff_location_id,
    dz.borough as dropoff_borough,
    dz.zone as dropoff_zone,

    -- Trip timing
    combined_trips.pickup_datetime,
    combined_trips.dropoff_datetime,
    combined_trips.store_and_fwd_flag,

    -- Trip metrics
    combined_trips.passenger_count,
    combined_trips.trip_distance,
    combined_trips.trip_type,
    {{ get_trip_duration_minutes('combined_trips.pickup_datetime', 'combined_trips.dropoff_datetime') }} as trip_duration_minutes,

    -- Payment breakdown
    combined_trips.fare_amount,
    combined_trips.extra,
    combined_trips.mta_tax,
    combined_trips.tip_amount,
    combined_trips.tolls_amount,
    combined_trips.ehail_fee,
    combined_trips.improvement_surcharge,
    combined_trips.total_amount,
    combined_trips.payment_type,
    combined_trips.payment_type_desc 
from combined_trips 
inner join dim_zones as pz
on combined_trips.pickup_location_id = pz.locationid
inner join dim_zones as dz
on combined_trips.dropoff_location_id = dz.locationid