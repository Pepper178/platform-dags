# dags/

Airflow's DAG folder (git-sync of branch `deploy/dev`, `subPath: dags`). Conventions: [../CONTRIBUTING.md](../CONTRIBUTING.md).

| File | What |
|---|---|
| `dbt_olist.py` + `dbt_olist.md` | Builds the dbt project `olist` daily at 02:00 UTC (Cosmos `DbtDag`: per model a `run` and a `test` task; tests that reference several models, e.g. `relationships`, are separate tasks after all of those models). |
| `common/cosmos_config.py` | Shared Cosmos config: project/profile paths, dbt executable `/opt/dbt-venv/bin/dbt`, manifest-based rendering, multi-parent tests detached (`should_detach_multiple_parents_tests`), `operator_args()` (artifact upload). |

## Adding a dbt DAG for another project

```python
from datetime import datetime
from pathlib import Path

from cosmos import DbtDag

from common.cosmos_config import EXECUTION_CONFIG, RENDER_CONFIG, operator_args, profile_config, project_config

dbt_<name> = DbtDag(
    dag_id="dbt_<name>",
    project_config=project_config("<name>"),      # dbt/<name>/ with its own profiles.yml
    profile_config=profile_config("<name>"),
    execution_config=EXECUTION_CONFIG,
    render_config=RENDER_CONFIG,
    operator_args=operator_args(),                 # no dbt deps at run time; artifacts to s3://dbt-artifacts
    schedule="0 3 * * *",
    start_date=datetime(2026, 11, 1),
    catchup=False,
    max_active_runs=1,
    default_args={"owner": "data-engineering", "pool": "dbt", "retries": 1},
    tags=["dbt", "<name>"],
    doc_md=(Path(__file__).parent / "dbt_<name>.md").read_text(),
)
```

The deploy workflow parses every `dbt/*/` project, so the new project's manifest is published automatically.

## How things are found at runtime

- The whole repo is checked out; the DAG folder is `<repo>/dags`, so dbt projects are at `<repo>/dbt/<name>`
  (`common.cosmos_config.REPO_ROOT`). `dags/` is on `sys.path`, which is why `from common...` works.
- Cosmos reads the graph from `dbt/<name>/target/manifest.json` (present only on `deploy/dev`); locally, run
  `dbt parse` first or the DAG fails to import.
- Task pods get `DBT_STARROCKS_PASSWORD` from the platform (Secret `dbt-starrocks`); nothing to configure in the DAG.
- Every dbt task uploads its dbt `target/` folder as a tarball (also when it fails) to
  `s3://dbt-artifacts/<dag_id>/<run_id>/<task_id>/<try_number>/` (kept 30 days). Use it to see exactly what ran:
  `run_results.json` (status, timing, failures per node), the compiled and executed SQL, the manifest of that run.
