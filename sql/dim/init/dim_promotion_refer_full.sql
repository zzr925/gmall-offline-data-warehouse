-- Source: bin/ods_to_dim_init.sh | Task: dim_promotion_refer_full
-- Required Hive variables: app, dt

insert overwrite table ${hivevar:app}.dim_promotion_refer_full partition(dt='${hivevar:dt}')
select
    id,
    refer_name,
    create_time,
    operate_time
from ${hivevar:app}.ods_promotion_refer_full
where dt='${hivevar:dt}';
