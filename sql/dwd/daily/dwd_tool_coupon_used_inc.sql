-- Source: bin/ods_to_dwd.sh | Task: dwd_tool_coupon_used_inc
-- Required Hive variables: app, dt

insert overwrite table ${hivevar:app}.dwd_tool_coupon_used_inc partition(dt='${hivevar:dt}')
select
    data.id,
    data.coupon_id,
    data.user_id,
    data.order_id,
    date_format(data.used_time,'yyyy-MM-dd') date_id,
    data.used_time
from ${hivevar:app}.ods_coupon_use_inc
where dt='${hivevar:dt}'
and type='update'
and array_contains(map_keys(old),'used_time');
