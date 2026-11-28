# platform-dags

Airflow DAGs and dbt projects of the dev data platform. Airflow (in
[platform-infra](https://github.com/Pepper178/platform-infra)) follows branch **`deploy/dev`** of this repo with
git-sync; CI builds that branch from `main`. Conventions every change follows: [CONTRIBUTING.md](CONTRIBUTING.md).

| Path | What | Guide |
|---|---|---|
| `dags/` | Airflow DAGs (Airflow's DAG folder). Thin: orchestration only. | [dags/README.md](dags/README.md) |
| `dags/common/` | Shared code for DAGs (Cosmos config). | |
| `dbt/olist/` | dbt project `olist`: Olist samples → `stg` → `marts` → `cube` → `rpt` in Iceberg catalog `warehouse`. | [dbt/olist/README.md](dbt/olist/README.md) |
| `.github/workflows/` | `dags-pr.yml` (PR checks), `deploy.yml` (publish `deploy/dev`). | |

## How a change reaches Airflow

1. Branch from `main`, change DAGs and/or dbt models (with their docs), open a PR.
2. CI (`dags-pr`): ruff, sqlfluff, `dbt parse` of every project, and a DagBag import test inside the real Airflow
   image (`ghcr.io/pepper178/airflow`). Every DAG must have `doc_md`.
3. Merge. CI (`deploy`) runs `dbt parse` and force-updates **`deploy/dev`** = `main` + `dbt/*/target/manifest.json`.
4. git-sync pulls `deploy/dev` (every 30 s); Airflow re-parses the DAGs. **No image rebuild** is needed for DAG or
   model changes. Python or dbt package changes are image changes: see
   [platform-images](https://github.com/Pepper178/platform-images) (`airflow/`).

Never commit to `deploy/dev` by hand; CI overwrites it on every merge.

## Runtime facts

| | |
|---|---|
| Airflow | 3.2.2, KubernetesExecutor (one pod per task), UI `https://data-dev.pepper.io/airflow`, login via Keycloak |
| Roles | `platform-admins` → Admin, `data-engineers` → User (trigger/edit DAGs), `analysts` → Viewer |
| dbt | dbt-core 1.12.7 + dbt-starrocks 1.12.2 in `/opt/dbt-venv` of the Airflow image, run by Cosmos (`ExecutionMode.LOCAL`) |
| Warehouse | StarRocks `starrocks-fe-service.starrocks:9030` as user `dbt` (password from env `DBT_STARROCKS_PASSWORD`) |
| Access (Ranger) | `dbt` reads `raw_olist`/`raw_ldz` and owns `warehouse`; `analysts` read `cube` and `rpt` only; `data-engineers` read everything. Policies: [platform-infra `.charts/ranger/files/policies/`](https://github.com/Pepper178/platform-infra/tree/main/.charts/ranger/files/policies). A new layer in `warehouse` needs no policy for dbt; for analysts, extend the `cube + rpt` policy. |
| Ad-hoc SQL as yourself | `scripts/starrocks-token.sh` in platform-infra (Keycloak browser login), then a MySQL OpenID Connect client over TLS to `data-dev.pepper.io:9030` (details in the platform-infra README, *Data access*) |
| Pools | `dbt` (4 slots): every dbt task uses it |
| Task logs | `s3://airflow-logs` (Silo), readable in the UI after the pod is gone |

## Run things locally

Everything runs in the same image Airflow uses (no local Python setup):

```bash
IMG=ghcr.io/pepper178/airflow:3.2.2-229591a

# dbt parse / compile / build (build needs the warehouse: admin LAN, StarRocks password of user dbt)
docker run --rm -u "$(id -u):0" -e HOME=/tmp -e DBT_STARROCKS_PASSWORD=... -e DBT_STARROCKS_HOST=data-dev.pepper.io \
  -v "$PWD:/repo" -w /repo/dbt/olist "$IMG" /opt/dbt-venv/bin/dbt build --profiles-dir . -s stg_olist__orders+

# DAG import test (what CI runs)
docker run --rm -u "$(id -u):0" -e HOME=/tmp -e PYTHONPATH=/repo/dags -v "$PWD:/repo" -w /repo "$IMG" \
  python -c 'from airflow.models import DagBag; b = DagBag("dags", include_examples=False); print(b.import_errors or "ok")'

# lint (what CI runs)
docker run --rm -u "$(id -u):0" -e HOME=/tmp -v "$PWD:/repo" -w /repo ghcr.io/pepper178/python:3.12.16-slim-348f22e sh -c \
  'pip -q install --user ruff==0.17.6 sqlfluff==4.5.0 && ~/.local/bin/ruff check dags && ~/.local/bin/sqlfluff lint dbt/*/models'
```

Auto-fix formatting: replace `ruff check` with `ruff check --fix dags && ruff format dags` and `sqlfluff lint` with
`sqlfluff fix`.
