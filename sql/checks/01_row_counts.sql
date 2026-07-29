-- Daily row-count checkpoint. A zero count requires a business decision; it is not auto-corrected.
-- Required Hive variables: app, dt

SELECT 'ods_log_inc' AS table_name, COUNT(1) AS row_count
FROM ${hivevar:app}.ods_log_inc
WHERE dt = '${hivevar:dt}'
UNION ALL
SELECT 'dwd_trade_order_detail_inc', COUNT(1)
FROM ${hivevar:app}.dwd_trade_order_detail_inc
WHERE dt = '${hivevar:dt}'
UNION ALL
SELECT 'dwd_trade_pay_detail_suc_inc', COUNT(1)
FROM ${hivevar:app}.dwd_trade_pay_detail_suc_inc
WHERE dt = '${hivevar:dt}'
UNION ALL
SELECT 'dws_trade_user_order_1d', COUNT(1)
FROM ${hivevar:app}.dws_trade_user_order_1d
WHERE dt = '${hivevar:dt}'
UNION ALL
SELECT 'dws_trade_province_order_1d', COUNT(1)
FROM ${hivevar:app}.dws_trade_province_order_1d
WHERE dt = '${hivevar:dt}'
UNION ALL
SELECT 'ads_order_by_province', COUNT(1)
FROM ${hivevar:app}.ads_order_by_province
WHERE dt = '${hivevar:dt}';
