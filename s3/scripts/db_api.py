
from urllib.parse import urljoin
import json
import requests

API_host = 'https://de-start-sprint-etl-airflow-api.de.education-services.ru'
# API_method = 'healthcheck'
API_method = 'user_order_log'

# resp = requests.get(urljoin(API_host,API_method))
# resp = requests.post(urljoin(API_host,API_method))
# print(resp.json())

payload = {'limit': '10', 'offset': '0', 'sort_key': 'test'}

resp = requests.post(urljoin(API_host, API_method), data=json.dumps(payload))
resp.raise_for_status()
print(resp.text)
