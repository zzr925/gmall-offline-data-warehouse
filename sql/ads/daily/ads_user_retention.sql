-- Source: bin/dws_to_ads.sh | Task: ads_user_retention
-- Required Hive variables: app, dt

insert overwrite table ${hivevar:app}.ads_user_retention
select * from ${hivevar:app}.ads_user_retention
union
select '${hivevar:dt}' dt,
       login_date_first create_date,
       datediff('${hivevar:dt}', login_date_first) retention_day,
       sum(if(login_date_last = '${hivevar:dt}', 1, 0)) retention_count,
       count(*) new_user_count,
       cast(sum(if(login_date_last = '${hivevar:dt}', 1, 0)) / count(*) * 100 as decimal(16, 2)) retention_rate
from (
         select user_id,
                login_date_last,
                login_date_first
         from ${hivevar:app}.dws_user_user_login_td
         where dt = '${hivevar:dt}'
           and login_date_first >= date_add('${hivevar:dt}', -7)
           and login_date_first < '${hivevar:dt}'
     ) t1
group by login_date_first;
