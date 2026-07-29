-- Source: bin/dwd_to_dws_1d.sh | Task: dws_trade_user_cart_add_1d
-- Required Hive variables: app, dt

insert overwrite table ${hivevar:app}.dws_trade_user_cart_add_1d partition(dt='${hivevar:dt}')
select
    user_id,
    count(*),
    sum(sku_num)
from ${hivevar:app}.dwd_trade_cart_add_inc
where dt='${hivevar:dt}'
group by user_id;
