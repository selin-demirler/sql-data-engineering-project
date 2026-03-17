from datetime import datetime
from airflow import DAG
from airflow.operators.bash import BashOperator

with DAG(
    dag_id="sql_ecommerce_de_project",
    start_date=datetime(2025, 1, 1),
    schedule="@daily",
    catchup=False,
    tags=["sql", "data-engineering", "postgres"],
) as dag:
    run_project = BashOperator(
        task_id="run_sql_project",
        bash_command="docker exec -i sql_de_project_db psql -U postgres -d ecommerce_de < /project/run_all.sql",
    )
