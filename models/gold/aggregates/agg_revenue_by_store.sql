with fct as (

    select * from {{ ref('fct_transactions') }}

)

select
    store_id,
    date_trunc('month', transaction_timestamp)  as revenue_month,
    count(transaction_id)                       as total_transactions,
    sum(quantity)                               as total_units_sold,
    round(sum(total_amount), 2)                 as total_revenue,
    round(avg(total_amount), 2)                 as avg_transaction_value

from fct

group by 1, 2
order by 1, 2