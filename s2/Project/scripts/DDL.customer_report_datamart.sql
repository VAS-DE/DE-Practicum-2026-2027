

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