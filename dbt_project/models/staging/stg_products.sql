with

source as (

    select * from {{ ref('raw_products') }}
    
),

cleaned as (

    select
        product_id::int as product_id,
        trim(name) as name,
        trim(category) as category,
        price::decimal(10, 2) as price

    from source

)

select * from cleaned