with fct_total as (
    
    select coalesce(sum(gross_revenue), 0) as total_revenue
    from {{ ref('fct_sales') }}

),

agg_total as (

    select coalesce(sum(total_revenue), 0) as total_revenue
    from {{ ref('agg_country_revenue') }}

)

select
    fct_total.total_revenue as fct_sales_revenue,
    agg_total.total_revenue as agg_country_revenue
from fct_total
cross join agg_total
where abs(fct_sales_revenue - agg_country_revenue) > 0.01