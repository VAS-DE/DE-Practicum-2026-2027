

insert_load_date AS (
INSERT INTO dwh.load_dates_craftsman_report_datamart(load_dttm)
select GREATEST(
	COALESCE(MAX(craftsman_load_dttm), NOW()),
	COALESCE(MAX(customers_load_dttm), NOW()),
	COALESCE(MAX(products_load_dttm), NOW())
) from dwh_delta

