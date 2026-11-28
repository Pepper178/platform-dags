{#-
  Incremental strategy `iceberg_upsert` for Iceberg tables in external catalogs (task 08, fallback a).
  dbt-starrocks' built-in strategies cannot de-duplicate on `unique_key` outside default_catalog
  (INSERT INTO only appends). This strategy deletes the target rows whose key is in the new batch,
  then inserts the batch. StarRocks >= 4.1 writes Iceberg position deletes for the DELETE.

  Usage:  {{ config(materialized='incremental', incremental_strategy='iceberg_upsert', unique_key='id') }}
          unique_key may be a list (composite key): ['order_id', 'order_item_id']
-#}

{%- macro get_incremental_iceberg_upsert_sql(arg_dict) -%}
  {%- set target = arg_dict["target_relation"] -%}
  {%- set source = arg_dict["temp_relation"] -%}
  {#- dbt-starrocks passes its OLAP `keys` config here; fall back to the model's unique_key -#}
  {%- set keys = arg_dict["unique_key"] or config.get("unique_key") -%}
  {%- if keys is none or keys == [] or keys == '' -%}
    {{ exceptions.raise_compiler_error("incremental_strategy 'iceberg_upsert' needs unique_key") }}
  {%- endif -%}
  {%- if keys is string -%}{%- set keys = [keys] -%}{%- endif -%}
  {%- set key_csv = keys | map('trim') | join(', ') -%}
  {%- set cols_csv = get_quoted_csv(arg_dict["dest_columns"] | map(attribute="name")) -%}

  {%- set delete_sql -%}
    delete from {{ target }}
    where ({{ key_csv }}) in (select {{ key_csv }} from {{ source }})
  {%- endset -%}
  {%- do run_query(delete_sql) -%}

  insert into {{ target }} ({{ cols_csv }})
  select {{ cols_csv }} from {{ source }}
{%- endmacro -%}

{#- Allow the custom strategy next to the adapter's built-in ones (overrides dbt-starrocks' validator). -#}
{%- macro starrocks__validate_get_incremental_strategy(config) -%}
  {%- set strategy = config.get('incremental_strategy') or 'default' -%}
  {%- set allowed = ['default', 'insert_overwrite', 'dynamic_overwrite', 'microbatch', 'iceberg_upsert'] -%}
  {%- if strategy not in allowed -%}
    {%- do exceptions.raise_compiler_error("Invalid incremental strategy: " ~ strategy ~ ". Expected one of: " ~ allowed | join(', ')) -%}
  {%- endif -%}
  {%- if strategy == 'microbatch' -%}{%- do starrocks__validate_microbatch_config(config) -%}{%- endif -%}
  {%- do return(strategy) -%}
{%- endmacro -%}
