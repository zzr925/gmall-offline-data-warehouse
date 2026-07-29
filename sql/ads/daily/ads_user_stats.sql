-- Source: bin/dws_to_ads.sh | Task: ads_user_stats
-- Required Hive variables: app, dt

insert overwrite table ${hivevar:app}.ads_user_stats
select * from ${hivevar:app}.ads_user_stats
union
select '${hivevar:dt}' dt,
       recent_days,
       sum(if(login_date_first >= date_add('${hivevar:dt}', -recent_days + 1), 1, 0)) new_user_count,
       count(*) active_user_count
from ${hivevar:app}.dws_user_user_login_td lateral view explode(array(1, 7, 30)) tmp as recent_days
where dt = '${hivevar:dt}'
  and login_date_last >= date_add('${hivevar:dt}', -recent_days + 1)
group by recent_days;
