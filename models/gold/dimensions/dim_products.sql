with stg as (

    select * from {{ ref('stg_transactions') }}

),

deduped as (

    select distinct
        product_id,
        product_name,
        category

    from stg

    where product_id is not null

)

select * from deduped