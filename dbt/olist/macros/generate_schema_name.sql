{#-
  Use a model's custom schema as-is (dbt's default would prefix the target schema: stg_marts).
  With dbt-starrocks the *schema* is the StarRocks database the table lands in (inside catalog `warehouse`);
  its generate_database_name always returns none. `+database` is still set per layer in dbt_project.yml because
  the adapter's incremental materialization uses it to detect external (Iceberg) catalogs.
-#}
{% macro generate_schema_name(custom_schema_name, node) -%}
  {{ (custom_schema_name or target.schema) | trim }}
{%- endmacro %}
