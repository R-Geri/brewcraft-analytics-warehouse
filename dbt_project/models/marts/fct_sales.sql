with

customers as (

    select * from {{ ref('stg_customers') }}

),

products as (

    select * from {{ ref('stg_products') }}

),

orders as (

    select * from {{ ref('stg_orders') }}
    where status = 'completed'

),

final as (

    select
        orders.order_id,
        orders.customer_id,
        coalesce(customers.name, 'Guest / Unattributed') as customer_name, 
        coalesce(customers.country, 'Unknown') as country,
        orders.product_id,
        products.name as product_name,
        coalesce(products.category, 'Uncategorized') as product_category,
        orders.quantity,
        products.price as unit_price,
        (orders.quantity * products.price)::decimal(10, 2) as gross_revenue,
        orders.order_date,
        orders.status
        

    from orders
    inner join products using (product_id)
    left join customers using (customer_id)
    where products.price > 0

)

select * from final