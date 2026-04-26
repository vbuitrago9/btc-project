{{ 
    config(
        materialized='incremental',
        incremental_strategy='append',
    ) 
}}

with flattened_outputs as (
    select tx.hash_key,
           tx.block_number,
           tx.block_timestamp,
           tx.is_coinbase,
           f.value:address::string as output_address,
           f.value:value::float as output_value
      from {{ ref('stg_btc') }} tx,
    LATERAL FLATTEN( input => tx.outputs) as f
    where f.value:address::string is not null

    {% if is_incremental() %}

    and tx.BLOCK_TIMESTAMP > (select max(BLOCK_TIMESTAMP) from {{ this }})

    {% endif %} 
)
select hash_key,
       block_number,
       block_timestamp,
       is_coinbase,
       output_address,
       output_value
from flattened_outputs