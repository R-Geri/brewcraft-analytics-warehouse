{{ config(severity = 'warn') }}

select
    orders.order_id,
    orders.customer_id,
    orders.order_date,
    customers.signup_date
from {{ ref('stg_orders') }} as orders
inner join {{ ref('stg_customers') }} as customers
    using (customer_id)
where orders.order_date < customers.signup_date
