-- Source: bin/dws_to_ads.sh | Task: ads_page_path
-- Required Hive variables: app, dt

insert overwrite table ${hivevar:app}.ads_page_path
select * from ${hivevar:app}.ads_page_path
union
select
    '${hivevar:dt}' dt,
    source,
    nvl(target,'null'),
    count(*) path_count
from
(
    select
        concat('step-',rn,':',page_id) source,
        concat('step-',rn+1,':',next_page_id) target
    from
    (
        select
            page_id,
            lead(page_id,1,null) over(partition by session_id order by view_time) next_page_id,
            row_number() over (partition by session_id order by view_time) rn
        from ${hivevar:app}.dwd_traffic_page_view_inc
        where dt='${hivevar:dt}'
    )t1
)t2
group by source,target;
