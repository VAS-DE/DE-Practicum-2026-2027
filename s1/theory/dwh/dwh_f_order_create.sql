

DROP TABLE IF EXISTS dwh.f_order cascade;
-- drop type if exists dwh.order_status_enum cascade;
-- CREATE TYPE dwh.order_status_enum AS ENUM ('created', 'in_progress', 'delivery', 'done');
CREATE TABLE dwh.f_order (
    order_id BIGINT GENERATED ALWAYS AS IDENTITY NOT null,
    product_id int8 NOT null,
    craftsman_id int8 NOT null,
    customer_id int8 NOT null,
    order_created_date date NOT null,
    order_completion_date date NOT null,
    -- order_status dwh.order_status_enum DEFAULT 'created'::dwh.order_status_enum,
    order_status VARCHAR(30) NOT null,
	load_dttm TIMESTAMP NOT null, 
    constraint orders_pk primary key(order_id), -- первичный ключ orders_pk
    constraint orders_product_fk foreign key (product_id) references dwh.d_product(product_id) ON DELETE restrict, 
    constraint orders_craftsman_fk foreign key (craftsman_id) references dwh.d_craftsman(craftsman_id) ON DELETE restrict, 
    constraint orders_customer_fk foreign key (customer_id) references dwh.d_customer(customer_id) ON DELETE restrict 
);


COMMENT ON TABLE dwh.f_order IS 'фактовая таблица с заказами';
COMMENT ON COLUMN dwh.f_order.order_id IS 'идентификатор заказа';
COMMENT ON COLUMN dwh.f_order.product_id IS 'идентификатор товара ручной работы';
COMMENT ON COLUMN dwh.f_order.craftsman_id IS 'идентификатор мастера';
COMMENT ON COLUMN dwh.f_order.customer_id IS 'идентификатор заказчика';
COMMENT ON COLUMN dwh.f_order.order_created_date IS 'дата создания заказа';
COMMENT ON COLUMN dwh.f_order.order_completion_date IS 'дата выполнения заказа';
COMMENT ON COLUMN dwh.f_order.order_status IS 'статус выполнения заказа (created, in progress, delivery, done)';
COMMENT ON COLUMN dwh.f_order.load_dttm IS 'дата и время загрузки';

