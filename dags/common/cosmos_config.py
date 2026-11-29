"""Shared Cosmos configuration for dbt projects in this repo.

git-sync checks out the whole repo; Airflow's DAG folder is <repo>/dags, so dbt projects live at <repo>/dbt/<name>.
Cosmos reads the dbt graph from target/manifest.json (written by CI to branch deploy/dev) instead of running
`dbt ls` at parse time, and runs dbt from the separate venv baked into the Airflow image.
"""

from __future__ import annotations

from pathlib import Path

from cosmos import ExecutionConfig, ProfileConfig, ProjectConfig, RenderConfig
from cosmos.constants import ExecutionMode, LoadMode
from cosmos.io import upload_to_aws_s3

REPO_ROOT = Path(__file__).resolve().parents[2]
DBT_EXECUTABLE = "/opt/dbt-venv/bin/dbt"


def dbt_project_path(name: str) -> Path:
    """Path of dbt project `name` (dbt/<name>) in the synced repo."""
    return REPO_ROOT / "dbt" / name


def project_config(name: str) -> ProjectConfig:
    path = dbt_project_path(name)
    return ProjectConfig(dbt_project_path=path, manifest_path=path / "target" / "manifest.json")


def profile_config(name: str, target: str = "dev") -> ProfileConfig:
    """profiles.yml shipped inside the project; the password comes from env DBT_STARROCKS_PASSWORD."""
    return ProfileConfig(
        profile_name=name,
        target_name=target,
        profiles_yml_filepath=dbt_project_path(name) / "profiles.yml",
    )


EXECUTION_CONFIG = ExecutionConfig(execution_mode=ExecutionMode.LOCAL, dbt_executable_path=DBT_EXECUTABLE)
# Tests that reference several models (e.g. `relationships` from a fact to a dimension) get their own task that
# runs after ALL of those models. Without this, Cosmos attaches such a test to one parent's test task, which then
# fails on an empty warehouse ("Unknown table") or checks a stale table on later runs.
RENDER_CONFIG = RenderConfig(load_method=LoadMode.DBT_MANIFEST, should_detach_multiple_parents_tests=True)

# Run artifacts: after every dbt task (also when it fails), Cosmos uploads the task's dbt target/ folder
# (run_results.json, manifest.json, compiled and run SQL) as one tarball to
# s3://dbt-artifacts/<dag_id>/<run_id>/<task_id>/<try_number>/. Connection silo_logs = Airflow's Silo user
# (also used for task logs). Objects expire after 30 days (platform-infra manifests/storage).
ARTIFACTS_BUCKET = "dbt-artifacts"
ARTIFACTS_CONN_ID = "silo_logs"


def operator_args(**extra) -> dict:
    """operator_args for every dbt DAG: no `dbt deps` at run time, artifacts uploaded to s3://dbt-artifacts."""
    return {
        "install_deps": False,
        "callback": upload_to_aws_s3,
        "callback_args": {"aws_conn_id": ARTIFACTS_CONN_ID, "bucket_name": ARTIFACTS_BUCKET, "use_tarball": True},
        **extra,
    }
