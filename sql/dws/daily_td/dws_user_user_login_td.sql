-- Source: bin/dws_1d_to_dws_td.sh | Task: dws_user_user_login_td
-- Required Hive variables: app, dt

insert overwrite table ${hivevar:app}.dws_user_user_login_td partition (dt = '${hivevar:dt}')
select nvl(old.user_id, new.user_id)                                        user_id,
       if(new.user_id is null, old.login_date_last, '${hivevar:dt}')           login_date_last,
       if(old.login_date_first is null, '${hivevar:dt}', old.login_date_first) login_date_first,
       nvl(old.login_count_td, 0) + nvl(new.login_count_1d, 0)              login_count_td
from (
         select user_id,
                login_date_last,
                login_date_first,
                login_count_td
         from ${hivevar:app}.dws_user_user_login_td
         where dt = date_add('${hivevar:dt}', -1)
     ) old
         full outer join
     (
         select user_id,
                count(*) login_count_1d
         from ${hivevar:app}.dwd_user_login_inc
         where dt = '${hivevar:dt}'
         group by user_id
     ) new
     on old.user_id = new.user_id;
