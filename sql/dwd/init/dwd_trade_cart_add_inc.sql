-- Source: bin/ods_to_dwd_init.sh | Task: dwd_trade_cart_add_inc
-- Required Hive variables: app, dt

set hive.exec.dynamic.partition.mode=nonstrict;
insert overwrite table ${hivevar:app}.dwd_trade_cart_add_inc partition (dt)
select data.id,
       data.user_id,
       data.sku_id,
       date_format(data.create_time, 'yyyy-MM-dd') date_id,
       data.create_time,
       data.sku_num,
       date_format(data.create_time, 'yyyy-MM-dd')
from ${hivevar:app}.ods_cart_info_inc
where dt = '${hivevar:dt}'
  and type = 'bootstrap-insert';
