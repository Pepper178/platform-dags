# platform-dags

Airflow DAGs and dbt projects for the dev data platform.

- `dags/`: synced into Airflow by git-sync (`subPath: dags`, branch `deploy/dev`).
- `dbt/olist/`: the `olist` dbt project (StarRocks / Iceberg catalog `warehouse`).
- CI on merge to `main` writes `target/manifest.json` and force-updates branch `deploy/dev`.
