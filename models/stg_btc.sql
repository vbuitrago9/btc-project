{# merge_exclude_columns = ['hash_key'] #}
{{ 
    config(
        materialized='incremental', 
        unique_key='hash_key', 
        incremental_strategy='merge',
        merge_update_columns=['fee', 'input_value', 'output_value', 'fee_per_byte', 'is_coinbase', 'outputs']
    ) 
}}

with stg_btc as (
    select *
      from {{ source('btc', 'btc') }}
)
select *
  from stg_btc

{% if is_incremental() %}

where BLOCK_TIMESTAMP >= (select max(BLOCK_TIMESTAMP) from {{ this }})

{% endif %} 