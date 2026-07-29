-- Source: bin/dwd_to_dws_1d.sh | Task: dws_trade_user_order_1d
-- Required Hive variables: app, dt

insert overwrite table ${hivevar:app}.dws_trade_user_order_1d partition(dt='${hivevar:dt}')
select
    user_id,
    count(distinct(order_id)),
    sum(sku_num),
    sum(split_original_amount),
    sum(nvl(split_activity_amount,0)),
    sum(nvl(split_coupon_amount,0)),
    sum(split_total_amount)
from ${hivevar:app}.dwd_trade_order_detail_inc
where dt='${hivevar:dt}'
group by user_id;
