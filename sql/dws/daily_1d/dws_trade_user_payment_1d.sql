-- Source: bin/dwd_to_dws_1d.sh | Task: dws_trade_user_payment_1d
-- Required Hive variables: app, dt

insert overwrite table ${hivevar:app}.dws_trade_user_payment_1d partition(dt='${hivevar:dt}')
select
    user_id,
    count(distinct(order_id)),
    sum(sku_num),
    sum(split_payment_amount)
from ${hivevar:app}.dwd_trade_pay_detail_suc_inc
where dt='${hivevar:dt}'
group by user_id;
