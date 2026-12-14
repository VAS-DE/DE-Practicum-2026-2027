

/* Создание измерения "Товары" */
DROP TABLE IF EXISTS model_lesson.d_product;
CREATE TABLE model_lesson.d_product (
produt_id  BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY--идентификатор товара
, product_name  TEXT NOT NULL--наименование товара
);

/* Создание измерения "Магазины" */
DROP TABLE IF EXISTS model_lesson.d_shop;
CREATE TABLE model_lesson.d_shop (
shop_id  BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY --идентификатор магазина
, shop_name  TEXT NOT NULL --название магазина
, shop_address  JSON NOT NULL --адрес магазина
);

/* Создание измерения "Покупатели" */
DROP TABLE IF EXISTS model_lesson.d_customer;
CREATE TABLE model_lesson.d_customer (
customer_id  BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY --идентификатор покупателя
, customer_name  TEXT NOT NULL --имя покупателя
, customer_phone_number  TEXT NOT NULL --номер телефона покупателя
, customer_address	JSON NOT NULL --адрес покупателя
);

DROP TABLE IF EXISTS model_lesson.f_order;
CREATE TABLE model_lesson.f_order (
	order_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY --идентификатор заказа
  , create_dttm TIMESTAMP NOT NULL--дата создания заказа
  , shop_id BIGINT  NOT NULL--идентификатор магазина
  , product_id BIGINT NOT NULL--идентификатор товара
  , item_count INT NOT NULL--количество единиц товара
  , customer_id BIGINT NOT NULL--идентификатор покупателя
  , order_status TEXT NOT NULL--статус заказа
  , constraint fk_product foreign key (product_id) references model_lesson.d_product(product_id)--внешний ключ fk_product
  , constraint fk_shop foreign key (shop_id) references model_lesson.d_shop(shop_id)--внешний ключ fk_shop
  , constraint fk_customer foreign key (customer_id) references model_lesson.d_customer(customer_id)--внешний ключ fk_customer
);

/* Создание измерения "Адреса" */
DROP TABLE IF EXISTS model_lesson.d_address;
CREATE TABLE model_lesson.d_address (
	address_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY--идентификатор адреса
  , address_json JSON NOT NULL--адрес в формате JSON
  , city text NOT NULL--город
  , street text NOT NULL--улица
  , house text NOT NULL--номер дома
  , post_index text NOT NULL--почтовый индекс
);

/*Переименование столбца в model_lesson.d_shop*/
ALTER TABLE model_lesson.d_shop RENAME COLUMN shop_address TO shop_address_id;
/*Изменение типа столбца в model_lesson.d_shop*/
ALTER TABLE model_lesson.d_shop alter COLUMN shop_address_id TYPE BIGINT USING NULL::BIGINT;
/*Добавление внешнего ключа для model_lesson.d_shop*/
ALTER TABLE model_lesson.d_shop add constraint fk_shop_address FOREIGN KEY (shop_address_id) REFERENCES model_lesson.d_address(address_id);

/*Переименование столбца в model_lesson.d_customer*/
ALTER TABLE model_lesson.d_customer RENAME COLUMN customer_address TO customer_address_id; 
/*Изменение типа столбца в model_lesson.d_customer*/
ALTER TABLE model_lesson.d_customer alter COLUMN customer_address_id TYPE BIGINT USING NULL::BIGINT;
/*Добавление внешнего ключа для model_lesson.d_customer*/
ALTER TABLE model_lesson.d_customer add constraint fk_customer_address FOREIGN KEY (customer_address_id) REFERENCES model_lesson.d_address(address_id);

/* Заполнение таблицы model_lesson.d_address */
TRUNCATE table model_lesson.d_address CASCADE;
with t_address as 
(select customer_address::JSONB from source4.order where customer_address  is not null 
UNION ALL
select shop_address::JSONB from source4.order where shop_address is not null)
INSERT INTO model_lesson.d_address (address_json, city, street, house, post_index)
SELECT 
      customer_address AS address_json,
  (customer_address ->> 'cityName')::text AS city,
  (customer_address ->> 'street')::text AS street,
  (customer_address ->> 'house')::text AS house,
  (customer_address ->> 'postIndex')::text AS post_index
FROM t_address;


/* Заполнение таблицы model_lesson.d_product */
TRUNCATE table model_lesson.d_product CASCADE;
INSERT INTO model_lesson.d_product (product_name)
SELECT DISTINCT 
  product_name
from source4.order;

/* Заполнение таблицы model_lesson.d_shop */
TRUNCATE table model_lesson.d_shop CASCADE;
INSERT INTO model_lesson.d_shop (shop_name, shop_address_id)
SELECT DISTINCT
  o.shop_name
  , a.address_id
from source4.order as o
join model_lesson.d_address as a ON o.shop_address::text=a.address_json::text;

/* Заполнение таблицы model_lesson.d_customer */
TRUNCATE table model_lesson.d_customer CASCADE;
INSERT INTO model_lesson.d_customer (customer_name, customer_phone_number, customer_address_id)
SELECT DISTINCT
  o.customer_name
  , o.customer_phone_number
  , a.address_id
from source4.order as o
join model_lesson.d_address as a ON o.customer_address::text=a.address_json::text;



/* Заполнение таблицы model_lesson.f_order */
INSERT INTO model_lesson.f_order (create_dttm, shop_id, product_id, item_count, customer_id, order_status)
SELECT 
  o.create_dttm
  , s.shop_id
  , p.product_id
  , o.item_count
  , c.customer_id
  , o.order_status
FROM source4.order o
  JOIN model_lesson.d_address shop_a ON o.shop_address::text=shop_a.address_json::text
  JOIN model_lesson.d_address customer_a ON  o.customer_address::text=customer_a.address_json::text
  JOIN model_lesson.d_product p ON o.product_name=p.product_name
  JOIN model_lesson.d_shop s ON o.shop_name=s.shop_name and shop_a.address_id=s.shop_address_id
  JOIN model_lesson.d_customer c ON o.customer_name=c.customer_name 
    and o.customer_phone_number=c.customer_phone_number 
    and customer_a.address_id=c.customer_address_id