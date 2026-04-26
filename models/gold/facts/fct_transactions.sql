with stg as (

    select * from {{ ref('stg_transactions') }}

)

select
    transaction_id,
    store_id,
    product_id,
    customer_id,
    transaction_timestamp,
    quantity,
    unit_price,
    total_amount,
    payment_method,
    category

from stg

where transaction_id is not null