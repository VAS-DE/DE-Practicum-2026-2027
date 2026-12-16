


                        --      SCD0
-- ____________________________________________________________________________________________________________________
DROP TABLE IF EXISTS public.passport;
CREATE TABLE IF NOT EXISTS public.passport (
    id INT GENERATED ALWAYS AS IDENTITY NOT NULL,
    series INT NOT NULL,
    number INT NOT NULL,
    birthday DATE NOT NULL,
    birthplace TEXT NOT NULL,
    CONSTRAINT passport_pk PRIMARY KEY (id)

);
REVOKE UPDATE ON public.passport FROM de_sp1_20261126_048d94b619;
-- ____________________________________________________________________________________________________________________
                        --      SCD1
-- ____________________________________________________________________________________________________________________
UPDATE public.clients SET login = 'arthur_dent' WHERE client_id = 42
-- ____________________________________________________________________________________________________________________
                        --      SCD2
-- ____________________________________________________________________________________________________________________
DROP TABLE IF EXISTS public.clients, public.products, public.sales;
CREATE TABLE public.clients
(
    client_id INTEGER NOT NULL
        CONSTRAINT clients_pk PRIMARY KEY,
    name      TEXT    NOT NULL,
    login     TEXT    NOT NULL
);

CREATE TABLE public.products
(
    product_id INTEGER        NOT NULL
        CONSTRAINT products_pk PRIMARY KEY,
    name       TEXT           NOT NULL,
    price      NUMERIC(14, 2) NOT NULL
);

CREATE TABLE public.sales
(
    client_id  INTEGER        NOT NULL
        CONSTRAINT sales_clients_client_id_fk REFERENCES clients,
    product_id INTEGER        NOT NULL
        CONSTRAINT sales_products_product_id_fk REFERENCES products,
    amount     INTEGER        NOT NULL,
    total_sum  NUMERIC(14, 2) NOT NULL,
    CONSTRAINT sales_pk PRIMARY KEY (client_id, product_id)
);
-- Удалите внешний ключ из sales
-- Удалите первичный ключ из products
-- Добавьте новое поле id для суррогантного ключа в products
-- Сделайте данное поле первичным ключом
-- Добавьте дату начала действия записи в products
-- Добавьте дату окончания действия записи в products
-- Добавьте новый внешний ключ sales_products_id_fk в sales
ALTER TABLE sales DROP CONSTRAINT sales_products_product_id_fk;
ALTER TABLE products DROP CONSTRAINT products_pk;
ALTER TABLE products ADD COLUMN id INT GENERATED ALWAYS AS IDENTITY;
ALTER table products ADD CONSTRAINT products_pk PRIMARY KEY (id);
ALTER TABLE products ADD valid_from TIMESTAMPTZ;
ALTER TABLE products ADD valid_to TIMESTAMPTZ;
ALTER TABLE sales ADD CONSTRAINT sales_products_product_id_fk FOREIGN KEY (product_id) REFERENCES products;
-- ____________________________________________________________________________________________________________________
                        --      SCD3
-- ____________________________________________________________________________________________________________________
DROP TABLE IF EXISTS public.table_scd3;

CREATE TABLE IF NOT EXISTS public.table_scd3 (
    id INT GENERATED ALWAYS AS IDENTITY NOT NULL,
    inn INT NOT NULL,
    company_name TEXT NOT NULL,
	previous_company_name TEXT DEFAULT NULL,
    update_date DATE NOT NULL,
    CONSTRAINT table_scd3_pk PRIMARY KEY (id)
);
-- ____________________________________________________________________________________________________________________
                        --      SCD6
-- ____________________________________________________________________________________________________________________
DROP TABLE IF EXISTS public.table_scd6;

CREATE TABLE IF NOT EXISTS public.table_scd6 (
    id INT GENERATED ALWAYS AS IDENTITY NOT NULL,
    code TEXT NOT NULL,
    name TEXT NOT NULL,
    actual_status TEXT NOT NULL,
    historical_status TEXT NOT NULL,
    start_date TIMESTAMPTZ NOT NULL,
    end_date TIMESTAMPTZ NULL DEFAULT NULL,
    CONSTRAINT table_scd6_pk PRIMARY KEY(id, code)
);

INSERT INTO public.table_scd6(code, name, actual_status, historical_status, start_date) VALUES ('A1B2', 'Jhon', 'A1', 'A1', '2023-01-01');

-- проверка, что данные в таблице есть:
SELECT * FROM public.table_scd6;

-- результат
--id|code|name|actual_status|historical_status|start_date                   |end_date|
----+----+----+-------------+-----------------+-----------------------------+--------+
-- 1|A1B2|Jhon|A1           |A1               |2023-01-01 00:00:00.000 +0300|        |


INSERT INTO public.table_scd6(code, name, actual_status, historical_status, start_date) VALUES ('A1B2', 'Jhon', 'A2', 'A1', '2023-01-01');
UPDATE public.table_scd6 SET actual_status = 'A2', end_date = '2023-01-02' where id=1;

-- ____________________________________________________________________________________________________________________