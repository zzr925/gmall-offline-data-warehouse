-- Source: bin/dws_to_ads.sh | Task: ads_traffic_stats_by_channel
-- Required Hive variables: app, dt

insert overwrite table ${hivevar:app}.ads_traffic_stats_by_channel
select * from ${hivevar:app}.ads_traffic_stats_by_channel
union
select
    '${hivevar:dt}' dt,
    recent_days,
    channel,
    cast(count(distinct(mid_id)) as bigint) uv_count,
    cast(avg(during_time_1d)/1000 as bigint) avg_duration_sec,
    cast(avg(page_count_1d) as bigint) avg_page_count,
    cast(count(*) as bigint) sv_count,
    cast(sum(if(page_count_1d=1,1,0))/count(*) as decimal(16,2)) bounce_rate
from ${hivevar:app}.dws_traffic_session_page_view_1d lateral view explode(array(1,7,30)) tmp as recent_days
where dt>=date_add('${hivevar:dt}',-recent_days+1)
group by recent_days,channel;
