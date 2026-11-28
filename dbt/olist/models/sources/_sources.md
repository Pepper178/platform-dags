{% docs src_raw_olist %}
**Olist Brazilian E-Commerce** sample (Kaggle `olistbr/brazilian-ecommerce`, CC BY-NC-SA 4.0), loaded into Postgres
database `sample_olist` by `make seed-samples` and read in place through the StarRocks JDBC catalog `raw_olist`
(read-only role `raw_reader`). Column names are the source's own, including its typos (`*_lenght`); `stg` renames them.
{% enddocs %}

{% docs src_raw_ldz %}
**Olist Marketing Funnel** sample (Kaggle `olistbr/marketing-funnel-olist`), landed as CSV files in
`s3://ldz/olist_marketing/<dataset>/load_date=<date>/`, read through StarRocks views in database `raw_ldz`.
Each landed batch is stamped with a `load_date` column at ingestion; a new batch can repeat earlier rows.
{% enddocs %}
