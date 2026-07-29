-- Core DWD integrity checks. Each result should be zero before an ADS result is accepted.
-- Required Hive variables: app, dt

SELECT 'order_detail_null_id' AS check_name, COUNT(1) AS failed_records
FROM ${hivevar:app}.dwd_trade_order_detail_inc
WHERE dt = '${hivevar:dt}' AND id IS NULL
UNION ALL
SELECT 'order_detail_duplicate_id', COUNT(1)
FROM (
  SELECT id
  FROM ${hivevar:app}.dwd_trade_order_detail_inc
  WHERE dt = '${hivevar:dt}'
  GROUP BY id
  HAVING COUNT(1) > 1
) duplicated_order_detail
UNION ALL
SELECT 'payment_detail_null_id', COUNT(1)
FROM ${hivevar:app}.dwd_trade_pay_detail_suc_inc
WHERE dt = '${hivevar:dt}' AND id IS NULL
UNION ALL
SELECT 'payment_detail_negative_amount', COUNT(1)
FROM ${hivevar:app}.dwd_trade_pay_detail_suc_inc
WHERE dt = '${hivevar:dt}' AND split_payment_amount < 0;
