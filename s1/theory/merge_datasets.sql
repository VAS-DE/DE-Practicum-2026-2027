
--drop table if exists temp_order_details;
--CREATE TEMPORARY TABLE temp_order_details as 
DROP TABLE IF EXISTS dwh.temp_order_details;
CREATE TABLE dwh.temp_order_details AS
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
    customer_name,
    customer_address,
    customer_birthday,
    customer_email
FROM source1.craft_market_wide;

WITH sou2 AS (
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
        cu.customer_name,
        cu.customer_address,
        cu.customer_birthday,
        cu.customer_email
    FROM source2.craft_market_orders_customers AS cu
    JOIN source2.craft_market_masters_products AS ma
        ON cu.craftsman_id = ma.craftsman_id
)

MERGE INTO dwh.temp_order_details AS t
USING sou2 AS s
    ON t.order_id = s.order_id
WHEN MATCHED THEN
    UPDATE SET
        order_completion_date = s.order_completion_date,
        order_status = s.order_status,
        product_price = s.product_price
WHEN NOT MATCHED THEN
    INSERT (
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
        customer_name,
        customer_address,
        customer_birthday,
        customer_email
    )
    VALUES (
        s.order_id,
        s.order_created_date,
        s.order_completion_date,
        s.order_status,
        s.craftsman_id,
        s.craftsman_name,
        s.craftsman_address,
        s.craftsman_birthday,
        s.craftsman_email,
        s.product_id,
        s.product_name,
        s.product_description,
        s.product_type,
        s.product_price,
        s.customer_name,
        s.customer_address,
        s.customer_birthday,
        s.customer_email
    );
with sou3 as (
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
    cmc.customer_name,
    cmc.customer_address,
    cmc.customer_birthday,
    cmc.customer_email
from source3.craft_market_orders cmo 
join source3.craft_market_craftsmans cmrf on cmo.craftsman_id = cmrf.craftsman_id 
join source3.craft_market_customers cmc on cmo.customer_id = cmc.customer_id )
MERGE INTO dwh.temp_order_details AS t
USING sou3 AS s
    ON t.order_id = s.order_id
WHEN MATCHED THEN
    UPDATE SET
        order_completion_date = s.order_completion_date,
        order_status = s.order_status,
        product_price = s.product_price
WHEN NOT MATCHED THEN
    INSERT (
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
        customer_name,
        customer_address,
        customer_birthday,
        customer_email
    )
    VALUES (
        s.order_id,
        s.order_created_date,
        s.order_completion_date,
        s.order_status,
        s.craftsman_id,
        s.craftsman_name,
        s.craftsman_address,
        s.craftsman_birthday,
        s.craftsman_email,
        s.product_id,
        s.product_name,
        s.product_description,
        s.product_type,
        s.product_price,
        s.customer_name,
        s.customer_address,
        s.customer_birthday,
        s.customer_email
    );
SELECT *
FROM dwh.temp_order_details;

