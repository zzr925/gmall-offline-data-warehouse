-- Source: bin/ods_to_dwd_init.sh | Task: dwd_user_register_inc
-- Required Hive variables: app, dt

set hive.exec.dynamic.partition.mode=nonstrict;
insert overwrite table ${hivevar:app}.dwd_user_register_inc partition(dt)
select
    ui.user_id,
    date_format(create_time,'yyyy-MM-dd') date_id,
    create_time,
    channel,
    province_id,
    version_code,
    mid_id,
    brand,
    model,
    operate_system,
    date_format(create_time,'yyyy-MM-dd')
from
(
    select
        data.id user_id,
        data.create_time
    from ${hivevar:app}.ods_user_info_inc
    where dt='${hivevar:dt}'
    and type='bootstrap-insert'
)ui
left join
(
    select
        common.ar province_id,
        common.ba brand,
        common.ch channel,
        common.md model,
        common.mid mid_id,
        common.os operate_system,
        common.uid user_id,
        common.vc version_code
    from ${hivevar:app}.ods_log_inc
    where dt='${hivevar:dt}'
    and page.page_id='register'
    and common.uid is not null
)log
on ui.user_id=log.user_id;
