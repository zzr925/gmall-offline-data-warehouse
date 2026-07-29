-- Source: bin/dwd_to_dws_1d.sh | Task: dws_traffic_session_page_view_1d
-- Required Hive variables: app, dt

insert overwrite table ${hivevar:app}.dws_traffic_session_page_view_1d partition(dt='${hivevar:dt}')
select
    session_id,
    mid_id,
    brand,
    model,
    operate_system,
    version_code,
    channel,
    sum(during_time),
    count(*)
from ${hivevar:app}.dwd_traffic_page_view_inc
where dt='${hivevar:dt}'
group by session_id,mid_id,brand,model,operate_system,version_code,channel;
