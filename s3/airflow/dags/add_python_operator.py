
from datetime import datetime, timedelta

from airflow import DAG
from airflow.operators.python import PythonOperator  # Импортируем оператор

default_args = {
    'owner': 'VAS',
    'concurrency': 1,
    'retries': 2,
    'retry_delay': timedelta(seconds=5),
}


def print_weekday(**kwargs):
    date = kwargs['date']
    day = datetime.strptime(date, '%Y-%m-%d')
    # day = datetime.strptime(date, '%d.%m.%Y')
    weekday = day.weekday()
    print('current weekday number is: ', weekday)

def print_dagrun(**kwargs):  # Метод для вывода информации на экран
    dag_run = kwargs['dag']  # Подберите нужный ключ 
    print('dagrun is: ', dag_run.dag_id)


with DAG(
        dag_id='add_python_operator',
        default_args=default_args,
        start_date=datetime(2026, 12, 31),
        max_active_runs=1,
        catchup=False,  # Заменяем этот параметр
        # schedule_interval='@daily',
        schedule_interval='@once',
        tags=["PythonOperator"],
) as dag: 
    # weekday_task = PythonOperator(
    #     task_id='weekday_task',
    #     python_callable=print_weekday,
    #     op_kwargs={'date': '01.01.2000'}) 
    weekday_task = PythonOperator(task_id='weekday_task',
                                  python_callable=print_weekday,
                                  op_kwargs={'date':'{{ ds }}'}) 

    dagrun_task = PythonOperator(task_id='dagrun_task',
                                 python_callable=print_dagrun  # Передайте аргументы в op_kwargs
                                 )

    weekday_task

    dagrun_task