-- Source: bin/ods_to_dim_init.sh | Task: dim_promotion_pos_full
-- Required Hive variables: app, dt

insert overwrite table ${hivevar:app}.dim_promotion_pos_full partition(dt='${hivevar:dt}')
select
    id,
    pos_location,
    pos_type,
    promotion_type,
    create_time,
    operate_time
from ${hivevar:app}.ods_promotion_pos_full
where dt='${hivevar:dt}';
