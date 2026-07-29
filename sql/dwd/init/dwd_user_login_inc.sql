-- Source: bin/ods_to_dwd_init.sh | Task: dwd_user_login_inc
-- Required Hive variables: app, dt

insert overwrite table ${hivevar:app}.dwd_user_login_inc partition (dt = '${hivevar:dt}')
select user_id,
       date_format(from_utc_timestamp(ts, 'GMT+8'), 'yyyy-MM-dd')          date_id,
       date_format(from_utc_timestamp(ts, 'GMT+8'), 'yyyy-MM-dd HH:mm:ss') login_time,
       channel,
       province_id,
       version_code,
       mid_id,
       brand,
       model,
       operate_system
from (
         select user_id,
                channel,
                province_id,
                version_code,
                mid_id,
                brand,
                model,
                operate_system,
                ts
         from (select common.uid user_id,
                      common.ch  channel,
                      common.ar  province_id,
                      common.vc  version_code,
                      common.mid mid_id,
                      common.ba  brand,
                      common.md  model,
                      common.os  operate_system,
                      ts,
                      row_number() over (partition by common.sid order by ts) rn
               from ${hivevar:app}.ods_log_inc
               where dt = '${hivevar:dt}'
                 and page is not null
                 and common.uid is not null) t1
         where rn = 1
     ) t2;
