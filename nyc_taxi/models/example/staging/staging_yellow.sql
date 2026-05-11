{% set yellow_source = source('staging', 'yellow_tripdata') %}

with source as (

    select *,
     row_number() over (partition by vendorid, tpep_pickup_datetime order by tpep_dropoff_datetime) as rn
    from {{ yellow_source }}
    where vendorid is not null
)


    select
        -- identifiers
        {{ dbt_utils.generate_surrogate_key(['vendorid', 'tpep_pickup_datetime']) }} as trip_id,
        cast(vendorid as integer) as vendor_id,
        cast(ratecodeid as integer) as rate_code_id,
        cast(pulocationid as integer) as pickup_location_id,
        cast(dolocationid as integer) as dropoff_location_id,


        -- timestamps
        cast(tpep_pickup_datetime as timestamp) as pickup_datetime,  -- tpep = Taxi and Limousine Commission (yellow taxis)
        cast(tpep_dropoff_datetime as timestamp) as dropoff_datetime,

        -- trip info
        store_and_fwd_flag,
        cast(passenger_count as integer) as passenger_count,
        cast(trip_distance as numeric) as trip_distance,
        1 as trip_type,

        -- payment info
        cast(fare_amount as numeric) as fare_amount,
        cast(extra as numeric) as extra,
        cast(mta_tax as numeric) as mta_tax,
        cast(tip_amount as numeric) as tip_amount,
        cast(tolls_amount as numeric) as tolls_amount,
        {{ optional_numeric_column(yellow_source, 'ehail_fee') }},
        {{ optional_numeric_column(yellow_source, 'improvement_surcharge') }},
        cast(total_amount as numeric) as total_amount,
        {{ get_payment_type_description('payment_type') }} as payment_type_desc
    from source
    -- Filter out records with null vendor_id (data quality requirement)
    where rn = 1


{% if var('is_test_run', default=True) %}
    -- Sample records for dev environment using deterministic date filter
    limit 100
{% endif %}

