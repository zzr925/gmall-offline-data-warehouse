-- Compare the two sides of the province-order metric before publishing the reporting export.
-- Required Hive variables: app, dt

SELECT 'dws_trade_province_order_1d' AS metric_source,
       CAST(SUM(order_total_amount_1d) AS DECIMAL(20, 2)) AS order_total_amount
FROM ${hivevar:app}.dws_trade_province_order_1d
WHERE dt = '${hivevar:dt}'
UNION ALL
SELECT 'ads_order_by_province_recent_1d',
       CAST(SUM(order_total_amount) AS DECIMAL(20, 2))
FROM ${hivevar:app}.ads_order_by_province
WHERE dt = '${hivevar:dt}' AND recent_days = 1;
