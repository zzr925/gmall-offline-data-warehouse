-- Source: bin/ods_to_dwd_init.sh | Task: dwd_tool_coupon_used_inc
-- Required Hive variables: app, dt

set hive.exec.dynamic.partition.mode=nonstrict;
insert overwrite table ${hivevar:app}.dwd_tool_coupon_used_inc partition(dt)
select
    data.id,
    data.coupon_id,
    data.user_id,
    data.order_id,
    date_format(data.used_time,'yyyy-MM-dd') date_id,
    data.used_time,
    date_format(data.used_time,'yyyy-MM-dd')
from ${hivevar:app}.ods_coupon_use_inc
where dt='${hivevar:dt}'
and type='bootstrap-insert'
and data.used_time is not null;
