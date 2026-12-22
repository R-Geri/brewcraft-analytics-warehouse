with

source as (

    select * from {{ ref('raw_orders') }}
    
),

cleaned as (

    select
        order_id::integer as clean_order_id,
        customer_id::integer as customer_id,
        product_id::integer as product_id,
        quantity::integer as clean_quantity,
        coalesce(
            try_cast(order_date as date),
            try_strptime(order_date, '%d/%m/%Y')::date
        ) as clean_order_date,
        trim(lower(status)) as status

    from source
    where clean_quantity > 0
    qualify row_number() over (
        partition by clean_order_id
        order by clean_order_date desc nulls last
    ) = 1

)

select * rename (
    clean_order_id as order_id,
    clean_quantity as quantity,
    clean_order_date as order_date
)
from cleaned

