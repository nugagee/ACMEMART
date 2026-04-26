with 

source as (

    select * from {{ source('bronze', 'transactiona_records') }}

),

renamed as (

    select
        -- airbyte metadata (unchanged)
        _airbyte_raw_id,
        _airbyte_extracted_at,
        _airbyte_meta,
        _airbyte_generation_id,
        _ab_source_file_url,
        _ab_source_file_last_modified,

        -- dimensions (unchanged)
        category,
        customer_id,
        product_name,
        upper(trim(payment_method))                                     as payment_method,

        -- keys (string → integer)
        try_cast(transaction_id as int)                                 as transaction_id,
        try_cast(store_id as int)                                       as store_id,
        try_cast(product_id as int)                                     as product_id,

        -- measures (string → numeric)
        try_cast(quantity as int)                                       as quantity,
        try_cast(unit_price as float)                                   as unit_price,
        try_cast(total_amount as float)                                 as total_amount,

        -- timestamp: parse DD/MM/YYYY HH:MM string explicitly
        try_to_timestamp(transaction_timestamp, 'DD/MM/YYYY HH24:MI')  as transaction_timestamp

    from source

    where try_cast(transaction_id as int) is not null

)

select * from renamed