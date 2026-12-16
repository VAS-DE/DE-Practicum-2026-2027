
DROP TABLE IF EXISTS dwh.dwh_update_delta;
CREATE TABLE IF NOT EXISTS dwh.dwh_update_delta AS (
	SELECT 	
			craftsman_id,
			craftsman_name,
			craftsman_address,
			craftsman_birthday,
			craftsman_email,
			order_id,
			product_id,
			product_price,
			product_type,
			customer_age,
			diff_order_date, 
			order_status,
			report_period,
			exist_craftsman_id,
			craftsman_load_dttm,
			customers_load_dttm,
			products_load_dttm
	FROM dwh.dwh_delta dd 
    WHERE exist_craftsman_id !=craftsman_id

);


-- SELECT * FROM dwh.dwh_update_delta;