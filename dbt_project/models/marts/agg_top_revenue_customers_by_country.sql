with

sales as (

    select * from {{ ref('fct_sales') }}

),

final as (

    select 
        country,
        customer_id,
        customer_name,
        sum(gross_revenue) as total_revenue

    from sales
    where customer_id is not null
    and country != 'Unknown'
    group by country, customer_id, customer_name
    qualify row_number() over (
        partition by country
        order by total_revenue desc
    ) <= 2
    order by country, total_revenue desc

)

select * from final