{{
    config(
        materialized = 'table'
    )
}}

with base as (

    select
        o.*,
        DATE(o.order_purchase_timestamp) as reference_date
    from {{ source("lab3", "orders") }} as o

),

last_version_per_day as (

    select *
    from base
    qualify row_number() over (partition by order_id, reference_date order by order_purchase_timestamp desc) = 1

),

version_bounds as (

    select
        order_id,
        customer_id,
        order_status,
        order_approved_at,
        order_delivered_carrier_date,
        order_delivered_customer_date,
        order_estimated_delivery_date,
        reference_date,
        reference_date as valid_from,
        lead(reference_date) over (partition by order_id order by reference_date) - 1 as valid_to
    from last_version_per_day

)

select
    md5(order_id || CAST(reference_date AS STRING)) as order_sk,
    order_id,
    customer_id,
    order_status,
    order_approved_at,
    order_delivered_carrier_date,
    order_delivered_customer_date,
    order_estimated_delivery_date,
    valid_from,
    valid_to,
    case when valid_to is null then true else false end as is_active
from version_bounds