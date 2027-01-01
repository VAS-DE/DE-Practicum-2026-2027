from datetime import datetime, timedelta

from airflow import DAG
from airflow.operators.bash import BashOperator
from airflow.utils.dates import days_ago

default_args = {
    'owner': 'VAS',
    'concurrency': 1,  # Максимальное количество единовременно работающих запусков задач
    'retries': 3,  # Количество перезапусков в случае падения DAG Run
    'retry_delay': timedelta(seconds=10),  # Время, через которое попытка запуска DAG повторится
}

with DAG(
        dag_id='add_bash_operator',
        default_args=default_args,
        start_date=days_ago(2),
        schedule_interval='@once',
        max_active_runs=1,
        catchup=False,
        tags=["BashOperator"]
) as dag:
    echo_date_task = BashOperator(
        task_id='echo_date',
        bash_command='date',
    )
    go2sleep_task = BashOperator(
        task_id='go2sleep',
        bash_command='sleep 5',
    )
    wakeup_task = BashOperator(
        task_id='wake_up',
        bash_command='echo goodmorning',
    )

wakeup_task >> go2sleep_task >> echo_date_task