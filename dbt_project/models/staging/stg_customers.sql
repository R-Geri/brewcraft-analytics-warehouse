with 

source as (

    select * from {{ ref('raw_customers') }}

),

cleaned as (

    select
        customer_id::integer as customer_id,
        trim(name) as name,
        trim(lower(email)) as email,
        case upper(trim(country))
            when 'AUSTRIA' then 'AT'
            when 'SWITZERLAND' then 'CH'
            when 'GERMANY' then 'DE'
            else upper(trim(country))
        end as country,
        signup_date::date as signup_date,
        updated_at::timestamp as updated_at

    from source
    qualify row_number() over (
        partition by customer_id::integer
        order by updated_at::timestamp desc nulls last
    ) = 1

)

select * from cleaned