"""dbt_olist: builds the olist dbt project (stg -> marts -> cube -> rpt) in catalog `warehouse`.

Docs: dbt_olist.md (shown on the DAG page in the Airflow UI).
"""

from __future__ import annotations

from datetime import datetime, timedelta
from pathlib import Path

from airflow.sdk import Variable
from cosmos import DbtDag

from common.cosmos_config import EXECUTION_CONFIG, RENDER_CONFIG, operator_args, profile_config, project_config

DOC_MD = (Path(__file__).parent / "dbt_olist.md").read_text()

dbt_olist = DbtDag(
    dag_id="dbt_olist",
    project_config=project_config("olist"),
    profile_config=profile_config("olist"),
    execution_config=EXECUTION_CONFIG,
    render_config=RENDER_CONFIG,
    operator_args=operator_args(),
    schedule=Variable.get("dbt_olist_schedule", None),
    start_date=datetime(2026, 11, 1),
    catchup=False,
    max_active_runs=1,
    default_args={
        "owner": "data-engineering",
        "pool": "dbt",
        "retries": 1,
        "retry_delay": timedelta(minutes=2),
    },
    tags=["dbt", "olist", "layer:stg", "layer:marts", "layer:cube", "layer:rpt"],
    doc_md=DOC_MD,
)
