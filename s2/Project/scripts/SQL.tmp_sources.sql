
-- DROP TABLE IF EXISTS tmp_sources;

CREATE TEMP TABLE tmp_sources AS 

WITH sou1 as (
SELECT
    order_id,
    order_created_date,
    order_completion_date,
    order_status,
    craftsman_id,
    craftsman_name,
    craftsman_address,
    craftsman_birthday,
    craftsman_email,
    product_id,
    product_name,
    product_description,
    product_type,
    product_price,
    customer_id,
    customer_name,
    customer_address,
    customer_birthday,
    customer_email
FROM source1.craft_market_wide),
sou2 AS (
SELECT
    cu.order_id,
    cu.order_created_date,
    cu.order_completion_date,
    cu.order_status,
    ma.craftsman_id,
    ma.craftsman_name,
    ma.craftsman_address,
    ma.craftsman_birthday,
    ma.craftsman_email,
    ma.product_id,
    ma.product_name AS product_name,
    ma.product_description,
    ma.product_type,
    ma.product_price,
    cu.customer_id,
    cu.customer_name,
    cu.customer_address,
    cu.customer_birthday,
    cu.customer_email
FROM source2.craft_market_orders_customers AS cu
JOIN source2.craft_market_masters_products AS ma ON cu.craftsman_id = ma.craftsman_id and cu.product_id=ma.product_id
),
sou3 as (
select 
	cmo.order_id,
    cmo.order_created_date,
    cmo.order_completion_date,
    cmo.order_status,
    cmrf.craftsman_id,
    cmrf.craftsman_name,
    cmrf.craftsman_address,
    cmrf.craftsman_birthday,
    cmrf.craftsman_email,
    cmo.product_id,
    cmo.product_name,
    cmo.product_description,
    cmo.product_type,
    cmo.product_price,
    cmc.customer_id,
    cmc.customer_name,
    cmc.customer_address,
    cmc.customer_birthday,
    cmc.customer_email
from source3.craft_market_orders cmo 
join source3.craft_market_craftsmans cmrf on cmo.craftsman_id = cmrf.craftsman_id 
join source3.craft_market_customers cmc on cmo.customer_id = cmc.customer_id ),
sou4 as (
select 
	cpo.order_id,
    cpo.order_created_date,
    cpo.order_completion_date,
    cpo.order_status,
    cpo.craftsman_id,
    cpo.craftsman_name,
    cpo.craftsman_address,
    cpo.craftsman_birthday,
    cpo.craftsman_email,
    cpo.product_id,
    cpo.product_name,
    cpo.product_description,
    cpo.product_type,
    cpo.product_price,
    c.customer_id,
    c.customer_name,
    c.customer_address,
    c.customer_birthday,
    c.customer_email
from external_source.craft_products_orders cpo 
join external_source.customers c on cpo.customer_id = c.customer_id ),
t_sou as (
select * from sou1
union 
select * from sou2
union 
select * from sou3
union 
select * from sou4)

select 
    order_id,
    order_created_date,
    order_completion_date,
    order_status,
    craftsman_id,
    craftsman_name,
    craftsman_address,
    craftsman_birthday,
    craftsman_email,
    product_id,
    product_name,
    product_description,
    product_type,
    product_price,
    customer_id,
    customer_name,
    customer_address,
    customer_birthday,
    customer_email
from t_sou;


MERGE INTO dwh.d_craftsman d
USING (SELECT DISTINCT craftsman_name, craftsman_address, craftsman_birthday, craftsman_email FROM tmp_sources) t
ON d.craftsman_name=t.craftsman_name and d.craftsman_email=t.craftsman_email
WHEN MATCHED THEN
  UPDATE SET craftsman_name=t.craftsman_name, craftsman_email=t.craftsman_email, craftsman_address = t.craftsman_address, 
craftsman_birthday = t.craftsman_birthday, load_dttm = current_timestamp
WHEN NOT MATCHED THEN
  INSERT (craftsman_name, craftsman_address, craftsman_birthday, craftsman_email, load_dttm)
  VALUES (t.craftsman_name, t.craftsman_address, t.craftsman_birthday, t.craftsman_email, current_timestamp);


MERGE INTO dwh.d_product d
USING (SELECT DISTINCT product_name, product_description, product_type, product_price from tmp_sources) t
ON d.product_name=t.product_name and d.product_description=t.product_description and d.product_price=t.product_price
WHEN MATCHED THEN
  UPDATE SET product_name=t.product_name, product_description=t.product_description, product_type=t.product_type, product_price=t.product_price,  load_dttm=current_timestamp
WHEN NOT MATCHED THEN
  INSERT (product_name, product_description, product_type, product_price, load_dttm)
  VALUES (t.product_name, t.product_description, t.product_type, t.product_price, current_timestamp);


MERGE INTO dwh.d_customer d
USING (SELECT DISTINCT customer_name, customer_address, customer_birthday, customer_email from tmp_sources) t
ON d.customer_name=t.customer_name and d.customer_email=t.customer_email
WHEN MATCHED THEN
  UPDATE SET customer_name=t.customer_name, customer_address=t.customer_address, customer_birthday=t.customer_birthday, customer_email=t.customer_email, load_dttm=current_timestamp
WHEN NOT MATCHED THEN
  INSERT (customer_name, customer_address, customer_birthday, customer_email, load_dttm)
  VALUES (t.customer_name, t.customer_address, t.customer_birthday, t.customer_email, current_timestamp);

/* создание таблицы tmp_sources_fact */
DROP TABLE IF EXISTS tmp_sources_fact;
CREATE TEMP TABLE tmp_sources_fact AS 
SELECT  dp.product_id,
		dc.craftsman_id,
		dcust.customer_id,
		src.order_created_date,
		src.order_completion_date,
		src.order_status,
		current_timestamp 
FROM tmp_sources src
JOIN dwh.d_craftsman dc ON dc.craftsman_name = src.craftsman_name and dc.craftsman_email = src.craftsman_email 
JOIN dwh.d_customer dcust ON dcust.customer_name = src.customer_name and dcust.customer_email = src.customer_email 
JOIN dwh.d_product dp ON dp.product_name = src.product_name and dp.product_description = src.product_description and dp.product_price = src.product_price;

  /* обновление существующих записей и добавление новых в dwh.f_order */
MERGE INTO dwh.f_order f
USING tmp_sources_fact t
ON f.product_id = t.product_id AND f.craftsman_id = t.craftsman_id AND f.customer_id = t.customer_id AND f.order_created_date = t.order_created_date 
WHEN MATCHED THEN
  UPDATE SET order_completion_date = t.order_completion_date, order_status = t.order_status, load_dttm = current_timestamp
WHEN NOT MATCHED THEN
  INSERT (product_id, craftsman_id, customer_id, order_created_date, order_completion_date, order_status, load_dttm)
  VALUES (t.product_id, t.craftsman_id, t.customer_id, t.order_created_date, t.order_completion_date, t.order_status, current_timestamp);