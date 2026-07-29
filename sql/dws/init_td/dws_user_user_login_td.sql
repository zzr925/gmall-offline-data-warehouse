-- Source: bin/dws_1d_to_dws_td_init.sh | Task: dws_user_user_login_td
-- Required Hive variables: app, dt

insert overwrite table ${hivevar:app}.dws_user_user_login_td partition (dt = '${hivevar:dt}')
select u.id                                                         user_id,
       nvl(login_date_last, date_format(create_time, 'yyyy-MM-dd')) login_date_last,
       date_format(create_time, 'yyyy-MM-dd')                       login_date_first,
       nvl(login_count_td, 1)                                       login_count_td
from (
         select id,
                create_time
         from ${hivevar:app}.dim_user_zip
         where dt = '9999-12-31'
     ) u
         left join
     (
         select user_id,
                max(dt)  login_date_last,
                count(*) login_count_td
         from ${hivevar:app}.dwd_user_login_inc
         group by user_id
     ) l
     on u.id = l.user_id;
