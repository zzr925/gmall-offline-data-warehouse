-- Source: bin/ods_to_dwd.sh | Task: dwd_interaction_favor_add_inc
-- Required Hive variables: app, dt

insert overwrite table ${hivevar:app}.dwd_interaction_favor_add_inc partition(dt='${hivevar:dt}')
select
    data.id,
    data.user_id,
    data.sku_id,
    date_format(data.create_time,'yyyy-MM-dd') date_id,
    data.create_time
from ${hivevar:app}.ods_favor_info_inc
where dt='${hivevar:dt}'
and type = 'insert';
