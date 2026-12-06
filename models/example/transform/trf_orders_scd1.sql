select *
    from {{ source("lab3", "orders") }}
    qualify row_number() over (partition by order_id order by order_purchase_timestamp desc) = 1
