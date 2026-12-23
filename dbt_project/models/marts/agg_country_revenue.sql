with

sales as (

    select * from {{ ref('fct_sales') }}

),

final as (

    select
        country,
        count(distinct order_id) as total_orders,
        count(distinct customer_id) as unique_customers,
        sum(quantity) as total_units_sold,
        sum(gross_revenue) as total_revenue,
        round(avg(gross_revenue), 2) as avg_order_value_eur
    
    from sales
    group by country
    order by total_revenue desc

)

select * from final