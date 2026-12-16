
DROP TABLE IF EXISTS dwh.dwh_delta_insert_result;
CREATE TABLE IF NOT EXISTS dwh.dwh_delta_insert_result AS ( 
	SELECT  
			T4.craftsman_id AS craftsman_id,
			T4.craftsman_name AS craftsman_name,
			T4.craftsman_address AS craftsman_address,
			T4.craftsman_birthday AS craftsman_birthday,
			T4.craftsman_email AS craftsman_email,
			T4.craftsman_money AS craftsman_money,
			T4.platform_money AS platform_money,
			T4.count_order AS count_order,
			T4.avg_price_order AS avg_price_order,
			T4.avg_age_customer AS avg_age_customer,
			T4.product_type AS top_product_category,
			T4.median_time_order_completed AS median_time_order_completed,
			T4.count_order_created AS count_order_created,
			T4.count_order_in_progress AS count_order_in_progress,
			T4.count_order_delivery AS count_order_delivery,
			T4.count_order_done AS count_order_done,
			T4.count_order_not_done AS count_order_not_done,
			T4.report_period AS report_period 
			FROM (
				SELECT 	
                    T2.craftsman_id,                
                    T2.craftsman_name,
                    T2.craftsman_address,
                    T2.craftsman_birthday,
                    T2.craftsman_email,
                    T2.craftsman_money,
                    T2.platform_money,
                    T2.count_order,
                    T2.avg_price_order,
                    T2.avg_age_customer,
                    T2.median_time_order_completed,
                    T2.count_order_created,
                    T2.count_order_in_progress,
                    T2.count_order_delivery,
                    T2.count_order_done,
                    T2.count_order_not_done,
                    T2.report_period,
                    T3.product_type,
					RANK() OVER(PARTITION BY T2.craftsman_id ORDER BY count_product DESC) AS rank_count_product 
						FROM ( 
							SELECT 
								T1.craftsman_id, 
                                T1.craftsman_name, 
                                T1.craftsman_address, 
                                T1.craftsman_birthday, 
                                T1.craftsman_email,
                                SUM(T1.product_price) * 0.1 as craftsman_money,
								SUM(T1.product_price) * 0.1 as platform_money,
								COUNT(T1.*) as count_order,
								AVG(T1.product_price) as avg_price_order,
                                AVG(T1.customer_age) as avg_age_customer,
								percentile_cont(0.5) WITHIN GROUP(ORDER BY T1.diff_order_date) as median_time_order_completed,

                                sum(CASE WHEN T1.order_status = 'created' THEN 1 ELSE 0 END) AS count_order_created,
                                sum(CASE WHEN T1.order_status = 'in progress' THEN 1 ELSE 0 END) AS count_order_in_progress,
                                sum(CASE WHEN T1.order_status = 'delivery' THEN 1 ELSE 0 END) AS count_order_delivery,
                                sum(CASE WHEN T1.order_status = 'done' THEN 1 ELSE 0 END) AS count_order_done,
                                sum(CASE WHEN T1.order_status != 'done' THEN 1 ELSE 0 END) AS count_order_not_done,
                                T1.report_period
								FROM dwh.dwh_delta AS T1
									WHERE T1.exist_craftsman_id IS NULL
										GROUP BY T1.craftsman_id, T1.craftsman_name, T1.craftsman_address, T1.craftsman_birthday, T1.craftsman_email, T1.report_period
							) AS T2 
								INNER JOIN (
									SELECT 
                                        dd.craftsman_id, dd.product_type,
                                        COUNT(*) as count_product
                                        FROM dwh.dwh_delta AS dd
                                            GROUP BY dd.craftsman_id, dd.product_type
                                                ORDER BY count_product DESC
                                        ) AS T3 ON T2.craftsman_id = T3.craftsman_id
                                        ) AS T4 WHERE T4.rank_count_product = 1 ORDER BY report_period 
);

-- SELECT * FROM dwh.dwh_delta_insert_result;