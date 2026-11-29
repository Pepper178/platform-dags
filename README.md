# platform-dags

Airflow DAGs and dbt projects of the data platform. Airflow (deployed by platform-infra, same GitHub owner) follows
branch **`deploy/dev`** of this repo with git-sync; CI builds that branch from `main`. Conventions every change
follows: [CONTRIBUTING.md](CONTRIBUTING.md).

Placeholders: `<host>` = the platform's hostname, `<org>` = the GitHub owner (images are `ghcr.io/<org>/...`),
`<airflow-image>` = the Airflow image in use (`AIRFLOW_IMAGE` in `.github/workflows/*.yml`, kept equal to
platform-infra `values/dev/airflow.yaml`). The platform-infra README lists where each value is set.

| Path | What | Guide |
|---|---|---|
| `dags/` | Airflow DAGs (Airflow's DAG folder). Thin: orchestration only. Each DAG has a `<dag_id>.md` shown in the UI. | [dags/README.md](dags/README.md) |
| `dags/common/` | Shared code for DAGs (Cosmos config). | |
| `dbt/olist/` | dbt project `olist`: Olist samples → `stg` → `marts` → `cube` → `rpt` in Iceberg catalog `warehouse`. Each model has `.sql` + `.yml` + `.md`. | [dbt/olist/README.md](dbt/olist/README.md) |
| `scripts/` | CI helpers (`check_model_docs.py`). | |
| `.github/workflows/` | `dags-pr.yml` (PR checks), `deploy.yml` (publish `deploy/dev`). | |

## How a change reaches Airflow

1. Branch from `main`, change DAGs and/or dbt models (with their docs), open a PR.
2. CI (`dags-pr`): ruff, sqlfluff, `dbt parse` of every project, the model-docs check (every model has its `.yml` and
   `.md` doc page), and a DagBag import test inside the real Airflow image (every DAG must have `doc_md`).
3. Merge (rebase). CI (`deploy`) runs `dbt parse` and force-updates **`deploy/dev`** = `main` +
   `dbt/*/target/manifest.json`.
4. git-sync pulls `deploy/dev` (every 30 s); Airflow re-parses the DAGs, usually within about a minute of the merge.
   **No image rebuild** is needed for DAG or model changes. Python or dbt package changes are image changes:
   platform-images `airflow/` (then bump `AIRFLOW_IMAGE` here too).

Never commit to `deploy/dev` by hand; CI overwrites it on every merge.

## Runtime facts

| | |
|---|---|
| Airflow | 3.x, KubernetesExecutor (one pod per task), UI `https://<host>/airflow`, login via Keycloak |
| Roles | `platform-admins` → Admin, `data-engineers` → User (trigger/edit DAGs), `analysts` → Viewer |
| dbt | dbt-core + dbt-starrocks in `/opt/dbt-venv` of the Airflow image, run by Cosmos (`ExecutionMode.LOCAL`); pins in platform-images `airflow/requirements-dbt.txt` |
| Task layout | per model a `run` and a `test` task; tests that reference several models (`relationships`) are their own task after all of them |
| Warehouse | StarRocks `starrocks-fe-service.starrocks:9030` as native user `dbt` (password from env `DBT_STARROCKS_PASSWORD`) |
| Access (Ranger) | `dbt` reads `raw_olist`/`raw_ldz` and owns `warehouse`; `analysts` read `cube` and `rpt` only; `data-engineers` read everything. Policies: platform-infra `.charts/ranger/files/policies/`. A new layer in `warehouse` needs no policy for dbt; for analysts, extend the `cube + rpt` policy. |
| Pools | `dbt` (4 slots, defined in platform-infra `manifests/airflow/airflow-pools-configmap.yaml`): every dbt task uses it |
| Task logs | `s3://airflow-logs` (Silo), readable in the UI after the pod is gone |
| Run artifacts | every dbt task's `target/` (run_results.json, compiled/executed SQL, manifest) as a tarball in `s3://dbt-artifacts/<dag_id>/<run_id>/<task_id>/<try>/`, also for failed tasks; kept 30 days. Fetch: Silo console (`/silo/`) or `mc cp` with the Airflow S3 user |
| Ad-hoc SQL as yourself | platform-infra `scripts/starrocks-token.sh` (Keycloak browser login), then a MySQL OpenID Connect client over TLS to `<host>:9030` (platform-infra README, *Data access*) |

## Run things locally

Everything runs in the same image Airflow uses (no local Python setup). From the repo root:

```bash
IMG=<airflow-image>          # e.g. the AIRFLOW_IMAGE value from .github/workflows/dags-pr.yml

# dbt parse (no database needed): what CI runs, and what DAG import tests need (target/manifest.json)
docker run --rm -u "$(id -u):0" -e HOME=/tmp -e DBT_STARROCKS_PASSWORD=ci -v "$PWD:/repo" -w /repo/dbt/olist "$IMG" \
  /opt/dbt-venv/bin/dbt parse --profiles-dir .

# dbt build against the shared warehouse (admin network, password of user dbt): dbt/olist/README.md

# DAG import test (what CI runs; parse first)
docker run --rm -u "$(id -u):0" -e HOME=/tmp -e PYTHONPATH=/repo/dags -v "$PWD:/repo" -w /repo "$IMG" \
  python -c 'from airflow.models import DagBag; b = DagBag("dags", include_examples=False); print(b.import_errors or "ok")'

# model docs check (what CI runs)
python3 scripts/check_model_docs.py dbt/olist

# lint (what CI runs; versions in .github/workflows/dags-pr.yml). Python image: the mirror ghcr.io/<org>/python
# (platform-images mirror/python; any python:3.12 works)
docker run --rm -u "$(id -u):0" -e HOME=/tmp -v "$PWD:/repo" -w /repo ghcr.io/<org>/python:<tag> sh -c \
  'pip -q install --user ruff==0.17.6 sqlfluff==4.5.0 && ~/.local/bin/ruff check dags scripts && ~/.local/bin/sqlfluff lint dbt/*/models'
```

Auto-fix formatting: `ruff check --fix dags scripts && ruff format dags scripts` and `sqlfluff fix dbt/*/models`.
