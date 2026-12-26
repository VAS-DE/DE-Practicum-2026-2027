


UPDATE dwh.craftsman_report_datamart as updt SET
    -- craftsman_id, 
    craftsman_name                  = info.craftsman_name, 
    craftsman_address               = info.craftsman_address, 
    craftsman_birthday              = info.craftsman_birthday, 
    craftsman_email                 = info.craftsman_email, 
    craftsman_money                 = info.craftsman_money, 
    platform_money                  = info.platform_money, 
    count_order                     = info.count_order, 
    avg_price_order                 = info.avg_price_order, 
    avg_age_customer                = info.avg_age_customer, 
    top_product_category            = info.top_product_category, 
    median_time_order_completed     = info.median_time_order_completed, 
    count_order_created             = info.count_order_created, 
    count_order_in_progress         = info.count_order_in_progress, 
    count_order_delivery            = info.count_order_delivery, 
    count_order_done                = info.count_order_done, 
    count_order_not_done            = info.count_order_not_done, 
    report_period                   = info.report_period
FROM (    
    SELECT 
        craftsman_id, 
        craftsman_name, 
        craftsman_address, 
        craftsman_birthday, 
        craftsman_email, 
        craftsman_money, 
        platform_money, 
        count_order, 
        avg_price_order, 
        avg_age_customer, 
        top_product_category, 
        median_time_order_completed, 
        count_order_created, 
        count_order_in_progress, 
        count_order_delivery, 
        count_order_done, 
        count_order_not_done, 
        report_period
    from dwh.dwh_delta_update_result
    ) as info
where updt.craftsman_id=info.craftsman_id