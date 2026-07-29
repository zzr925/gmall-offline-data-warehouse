-- Source: bin/ods_to_dwd_init.sh | Task: dwd_interaction_favor_add_inc
-- Required Hive variables: app, dt

set hive.exec.dynamic.partition.mode=nonstrict;
insert overwrite table ${hivevar:app}.dwd_interaction_favor_add_inc partition(dt)
select
    data.id,
    data.user_id,
    data.sku_id,
    date_format(data.create_time,'yyyy-MM-dd') date_id,
    data.create_time,
    date_format(data.create_time,'yyyy-MM-dd')
from ${hivevar:app}.ods_favor_info_inc
where dt='${hivevar:dt}'
and type = 'bootstrap-insert';
