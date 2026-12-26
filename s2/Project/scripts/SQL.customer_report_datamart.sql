

DROP TABLE IF EXISTS dwh.customer_report_datamart;
CREATE TABLE if NOT EXISTS dwh.customer_report_datamart (
    id bigint GENERATED ALWAYS AS IDENTITY not null primary key,
    customer_id int8 not null, 
    customer_name TEXT not null, 
    customer_address TEXT not null, 
    customer_birthday DATE not null, 
    customer_email TEXT not null, 
    customer_money NUMERIC(14,2) not null,
    platform_money NUMERIC(14,2) not null,
    count_order int8 not null,
    avg_price_order NUMERIC(14,2) not null,
    median_time_order_completed numeric(10,2),
    top_product_category TEXT not null,
    top_master_id int8 not null,
    count_order_created int8 not null, 
    count_order_in_progress int8 not null, 
    count_order_delivery int8 not null, 
    count_order_done int8 not null, 
    count_order_not_done int8 not null,
    report_period varchar not null
   
);


 DROP TABLE IF EXISTS dwh.load_dates_customer_report_datamart;

CREATE TABLE IF NOT EXISTS dwh.load_dates_customer_report_datamart (
    id BIGINT GENERATED ALWAYS AS IDENTITY NOT NULL,
    load_dttm DATE NOT NULL,
    CONSTRAINT load_dates_customer_report_datamart_pk PRIMARY KEY (id)
);


WITH
dwh_delta AS (
	SELECT 	
			dcs.customer_id AS customer_id,
			dcs.customer_name AS customer_name,
			dcs.customer_address AS customer_address,
			dcs.customer_birthday AS customer_birthday,
			dcs.customer_email AS customer_email,
			fo.order_id AS order_id,
			dp.product_id AS product_id,
			dp.product_price AS product_price,
			dp.product_type AS product_type,
			(fo.order_completion_date - fo.order_created_date) AS diff_order_date, 
			fo.order_status AS order_status,
			fo.craftsman_id as craftsman_id,
			TO_CHAR(fo.order_created_date, 'yyyy-mm') AS report_period,
			crd.customer_id AS exist_customer_id,
			dc.load_dttm AS craftsman_load_dttm,
			dcs.load_dttm AS customers_load_dttm,
			dp.load_dttm AS products_load_dttm
			FROM dwh.f_order fo 
				INNER JOIN dwh.d_craftsman AS dc ON fo.craftsman_id = dc.craftsman_id 
				INNER JOIN dwh.d_customer AS dcs ON fo.customer_id=dcs.customer_id 
				INNER JOIN dwh.d_product AS dp ON fo.product_id=dp.product_id
				LEFT JOIN dwh.customer_report_datamart AS crd ON fo.customer_id = crd.customer_id
					WHERE (fo.load_dttm > (SELECT COALESCE(MAX(load_dttm),'1900-01-01') FROM dwh.load_dates_customer_report_datamart)) OR
						(dc.load_dttm > (SELECT COALESCE(MAX(load_dttm),'1900-01-01') FROM dwh.load_dates_customer_report_datamart)) OR
				        (dcs.load_dttm > (SELECT COALESCE(MAX(load_dttm),'1900-01-01') FROM dwh.load_dates_customer_report_datamart)) OR
						(dp.load_dttm > (SELECT COALESCE(MAX(load_dttm),'1900-01-01') FROM dwh.load_dates_customer_report_datamart))
),
dwh_update_delta AS (
	SELECT 	
			customer_id,
			customer_name,
			customer_address,
			customer_birthday,
			customer_email,
			order_id,
			product_id,
			product_price,
			product_type,
			diff_order_date, 
			order_status,
			report_period,
			exist_customer_id,
			craftsman_load_dttm,
			customers_load_dttm,
			products_load_dttm
	FROM dwh_delta dd 
    WHERE exist_customer_id IS NOT NULL
),
dwh_delta_insert_result AS (
	SELECT  
			T5.customer_id AS customer_id,
			T5.customer_name AS customer_name,
			T5.customer_address AS customer_address,
			T5.customer_birthday AS customer_birthday,
			T5.customer_email AS customer_email,
			T5.customer_money AS customer_money,
			T5.platform_money AS platform_money,
			T5.count_order AS count_order,
			T5.avg_price_order AS avg_price_order,
            T5.median_time_order_completed AS median_time_order_completed,
			T5.product_type AS top_product_category,
			T5.craftsman_id as top_master_id,
			T5.count_order_created AS count_order_created,
			T5.count_order_in_progress AS count_order_in_progress,
			T5.count_order_delivery AS count_order_delivery,
			T5.count_order_done AS count_order_done,
			T5.count_order_not_done AS count_order_not_done,
			T5.report_period AS report_period 
			FROM (
				SELECT 	
                    T2.customer_id,                
                    T2.customer_name,
                    T2.customer_address,
                    T2.customer_birthday,
                    T2.customer_email,
                    T2.customer_money,
                    T2.platform_money,
                    T2.count_order,
                    T2.avg_price_order,
                    T2.median_time_order_completed,
                    T3.product_type,
                    T4.craftsman_id,
                    T2.count_order_created,
                    T2.count_order_in_progress,
                    T2.count_order_delivery,
                    T2.count_order_done,
                    T2.count_order_not_done,
                    T2.report_period

						FROM ( 
							SELECT 
									T1.customer_id, 
	                                T1.customer_name, 
	                                T1.customer_address, 
	                                T1.customer_birthday, 
	                                T1.customer_email,
	                                SUM(T1.product_price) * 0.9 as customer_money,
									SUM(T1.product_price) * 0.1 as platform_money,
									COUNT(T1.*) as count_order,
									AVG(T1.product_price) as avg_price_order,
									percentile_cont(0.5) WITHIN GROUP(ORDER BY T1.diff_order_date) as median_time_order_completed,
	                                sum(CASE WHEN T1.order_status = 'created' THEN 1 ELSE 0 END) AS count_order_created,
	                                sum(CASE WHEN T1.order_status = 'in progress' THEN 1 ELSE 0 END) AS count_order_in_progress,
	                                sum(CASE WHEN T1.order_status = 'delivery' THEN 1 ELSE 0 END) AS count_order_delivery,
	                                sum(CASE WHEN T1.order_status = 'done' THEN 1 ELSE 0 END) AS count_order_done,
	                                sum(CASE WHEN T1.order_status != 'done' THEN 1 ELSE 0 END) AS count_order_not_done,
	                                T1.report_period
								FROM dwh_delta AS T1
								WHERE T1.exist_customer_id is NULL
								GROUP BY T1.customer_id, T1.customer_name, T1.customer_address, T1.customer_birthday, T1.customer_email, T1.report_period
							) AS T2 
								INNER JOIN (
									SELECT 
                                        dd.customer_id, dd.product_type, COUNT(*) as count_product
                                        , row_number() OVER(partition by dd.customer_id order by count(*) DESC) as top_prod
                                    FROM dwh_delta AS dd
                                    GROUP BY dd.customer_id, dd.product_type
                                ) AS T3 ON T2.customer_id = T3.customer_id and T3.top_prod=1
                  
                                inner join (
	                                SELECT
	                                		adt.customer_id, adt.craftsman_id, COUNT(*) as count_master
	                                        , row_number() OVER(partition by adt.customer_id order by count(*) DESC) as top_master
	                                FROM dwh_delta AS adt
	                                GROUP BY adt.customer_id, adt.craftsman_id
                                ) as T4 on T2.customer_id = T4.customer_id and T4.top_master =1
								) as T5
),

dwh_delta_update_result AS (
	SELECT  
			T5.customer_id AS customer_id,
			T5.customer_name AS customer_name,
			T5.customer_address AS customer_address,
			T5.customer_birthday AS customer_birthday,
			T5.customer_email AS customer_email,
			T5.customer_money AS customer_money,
			T5.platform_money AS platform_money,
			T5.count_order AS count_order,
			T5.avg_price_order AS avg_price_order,
            T5.median_time_order_completed AS median_time_order_completed,
			T5.product_type AS top_product_category,
			T5.craftsman_id as top_master_id,
			T5.count_order_created AS count_order_created,
			T5.count_order_in_progress AS count_order_in_progress,
			T5.count_order_delivery AS count_order_delivery,
			T5.count_order_done AS count_order_done,
			T5.count_order_not_done AS count_order_not_done,
			T5.report_period AS report_period 
			FROM (
				SELECT 	
                    T2.customer_id,                
                    T2.customer_name,
                    T2.customer_address,
                    T2.customer_birthday,
                    T2.customer_email,
                    T2.customer_money,
                    T2.platform_money,
                    T2.count_order,
                    T2.avg_price_order,
                    T2.median_time_order_completed,
                    T3.product_type,
                    T4.craftsman_id,
                    T2.count_order_created,
                    T2.count_order_in_progress,
                    T2.count_order_delivery,
                    T2.count_order_done,
                    T2.count_order_not_done,
                    T2.report_period

						FROM ( 
							SELECT 
									T1.customer_id, 
	                                T1.customer_name, 
	                                T1.customer_address, 
	                                T1.customer_birthday, 
	                                T1.customer_email,
	                                SUM(T1.product_price) * 0.9 as customer_money,
									SUM(T1.product_price) * 0.1 as platform_money,
									COUNT(T1.*) as count_order,
									AVG(T1.product_price) as avg_price_order,
									percentile_cont(0.5) WITHIN GROUP(ORDER BY T1.diff_order_date) as median_time_order_completed,
	                                sum(CASE WHEN T1.order_status = 'created' THEN 1 ELSE 0 END) AS count_order_created,
	                                sum(CASE WHEN T1.order_status = 'in progress' THEN 1 ELSE 0 END) AS count_order_in_progress,
	                                sum(CASE WHEN T1.order_status = 'delivery' THEN 1 ELSE 0 END) AS count_order_delivery,
	                                sum(CASE WHEN T1.order_status = 'done' THEN 1 ELSE 0 END) AS count_order_done,
	                                sum(CASE WHEN T1.order_status != 'done' THEN 1 ELSE 0 END) AS count_order_not_done,
	                                T1.report_period
								FROM dwh_delta AS T1
								GROUP BY T1.customer_id, T1.customer_name, T1.customer_address, T1.customer_birthday, T1.customer_email, T1.report_period
							) AS T2 
								INNER JOIN (
									SELECT 
                                        dd.customer_id, dd.product_type, COUNT(*) as count_product
                                        , row_number() OVER(partition by dd.customer_id order by count(*) DESC) as top_prod
                                    FROM dwh_delta AS dd
                                    GROUP BY dd.customer_id, dd.product_type
                                ) AS T3 ON T2.customer_id = T3.customer_id and T3.top_prod=1
                  
                                inner join (
	                                SELECT
	                                		adt.customer_id, adt.craftsman_id, COUNT(*) as count_master
	                                        , row_number() OVER(partition by adt.customer_id order by count(*) DESC) as top_master
	                                FROM dwh_delta AS adt
	                                GROUP BY adt.customer_id, adt.craftsman_id
                                ) as T4 on T2.customer_id = T4.customer_id and T4.top_master =1
								) as T5
),
insert_delta AS (
INSERT INTO  dwh.customer_report_datamart(
		customer_id,
		customer_name,
		customer_address,
		customer_birthday,
		customer_email,
		customer_money,
		platform_money,
		count_order,
		avg_price_order,
		median_time_order_completed,
		top_product_category,
		top_master_id,
		count_order_created,
		count_order_in_progress,
		count_order_delivery,
		count_order_done,
		count_order_not_done,
		report_period 
    )
    SELECT 
		customer_id,
		customer_name,
		customer_address,
		customer_birthday,
		customer_email,
		customer_money,
		platform_money,
		count_order,
		avg_price_order,
		median_time_order_completed,
		top_product_category,
		top_master_id,
		count_order_created,
		count_order_in_progress,
		count_order_delivery,
		count_order_done,
		count_order_not_done,
		report_period 
    from dwh_delta_insert_result
),
update_delta AS (

UPDATE dwh.customer_report_datamart as updt SET

		-- customer_id,
		customer_name 				= info.customer_name,
		customer_address			= info.customer_address,
		customer_birthday			= info.customer_birthday,
		customer_email				= info.customer_email,
		customer_money				= info.customer_money,
		platform_money				= info.platform_money,
		count_order					= info.count_order,
		avg_price_order				= info.avg_price_order,
		median_time_order_completed	= info.median_time_order_completed,
		top_product_category		= info.top_product_category,
		top_master_id				= info.top_master_id,
		count_order_created			= info.count_order_created,
		count_order_in_progress		= info.count_order_in_progress,
		count_order_delivery		= info.count_order_delivery,
		count_order_done			= info.count_order_done,
		count_order_not_done		= info.count_order_not_done,
		report_period 				= info.report_period
FROM (    
    SELECT 
		customer_id,
		customer_name,
		customer_address,
		customer_birthday,
		customer_email,
		customer_money,
		platform_money,
		count_order,
		avg_price_order,
		median_time_order_completed,
		top_product_category,
		top_master_id,
		count_order_created,
		count_order_in_progress,
		count_order_delivery,
		count_order_done,
		count_order_not_done,
		report_period 
    from dwh_delta_update_result
    ) as info
where updt.customer_id=info.customer_id),
insert_load_date AS (
INSERT INTO dwh.load_dates_customer_report_datamart(load_dttm)
select GREATEST(
	COALESCE(MAX(craftsman_load_dttm), NOW()),
	COALESCE(MAX(customers_load_dttm), NOW()),
	COALESCE(MAX(products_load_dttm), NOW())
) from dwh_delta
)




SELECT 'increment datamart';