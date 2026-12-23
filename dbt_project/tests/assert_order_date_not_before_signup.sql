{{ config(severity = 'warn') }}

select
    orders.order_id,
    orders.customer_id,
    orders.order_date,
    customers.signup_date
from {{ ref('stg_orders') }}
inner join {{ ref('stg_customers') }}
    using (customer_id)
where orders.order_date < customers.signup_date
