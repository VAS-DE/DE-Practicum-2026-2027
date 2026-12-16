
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
t_sou as (
select * from sou1
union all
select * from sou2
union all
select * from sou3)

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

/* заполнение таблицы фактов "Заказы" */
INSERT INTO dwh.f_order(
	product_id, -- идентификатор товара
	craftsman_id, -- идентификатор мастера
	customer_id, -- идентификатор заказчика
	order_created_date, -- дата создания заказа
	order_completion_date, -- дата выполнения заказа
	order_status, -- статус выполнения заказа (created, in progress, delivery, done)
	load_dttm -- дата и время загрузки
	)
select 
    src.product_id
    , dc.craftsman_id
    , dcust.customer_id
    , src.order_created_date
    , src.order_completion_date
    , src.order_status
    , dp.load_dttm as load_dttm
from tmp_sources src
join dwh.d_craftsman dc ON dc.craftsman_name = src.craftsman_name and dc.craftsman_email = src.craftsman_email 
join dwh.d_customer dcust ON dcust.customer_name = src.customer_name and dcust.customer_email = src.customer_email 
join dwh.d_product dp ON dp.product_name = src.product_name and dp.product_description = src.product_description and dp.product_price = src.product_price; 
/* запрос датасета для вставки */