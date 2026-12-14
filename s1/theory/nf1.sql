/* создание таблицы nf_lesson.craft_market_wide_1nf */

DROP TABLE IF EXISTS nf_lesson.craft_market_wide_1nf;
CREATE TABLE nf_lesson.craft_market_wide_1nf AS
SELECT
	id
	, craftsman_id 
	, (regexp_split_to_array(craftsman_name, '\s+'))[1] as craftsman_name
	, (regexp_split_to_array(craftsman_name, '\s+'))[2] as craftsman_surname
	, (regexp_match(craftsman_address, '\d+'))[1] as craftsman_address_building
	, (regexp_match(craftsman_address, '[a-zA-Z]+[a-zA-Z\s]+'))[1] as craftsman_address_street
	, craftsman_birthday, craftsman_email 
	, product_id, product_name, product_description, product_type, product_price
	, order_id, order_created_date, order_completion_date, order_status
	, customer_id 
	, (regexp_split_to_array(customer_name, '\s+'))[1] as customer_name
	, (regexp_split_to_array(customer_name, '\s+'))[2] as customer_surname
	, (regexp_match(customer_address, '\d+'))[1] as customer_address_building
	, (regexp_match(customer_address, '[a-zA-Z]+[a-zA-Z\s]+'))[1] as customer_address_street
	, customer_birthday, customer_email
FROM source1.craft_market_wide;

ALTER TABLE nf_lesson.craft_market_wide_1nf ADD CONSTRAINT pk_craft_market_wide_1nf PRIMARY KEY (id);