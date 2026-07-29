-- Source: bin/ods_to_dwd_init.sh | Task: dwd_trade_cart_full
-- Required Hive variables: app, dt

insert overwrite table ${hivevar:app}.dwd_trade_cart_full partition(dt='${hivevar:dt}')
select
    id,
    user_id,
    sku_id,
    sku_name,
    sku_num
from ${hivevar:app}.ods_cart_info_full
where dt='${hivevar:dt}'
and is_ordered='0';
