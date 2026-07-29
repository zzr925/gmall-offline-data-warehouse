-- Source: bin/dws_to_ads.sh | Task: ads_new_order_user_stats
-- Required Hive variables: app, dt

insert overwrite table ${hivevar:app}.ads_new_order_user_stats
select * from ${hivevar:app}.ads_new_order_user_stats
union
select
    '${hivevar:dt}' dt,
    recent_days,
    count(*) new_order_user_count
from ${hivevar:app}.dws_trade_user_order_td lateral view explode(array(1,7,30)) tmp as recent_days
where dt='${hivevar:dt}'
and order_date_first>=date_add('${hivevar:dt}',-recent_days+1)
group by recent_days;
