-- Source: bin/dws_to_ads.sh | Task: ads_coupon_stats
-- Required Hive variables: app, dt

insert overwrite table ${hivevar:app}.ads_coupon_stats
select * from ${hivevar:app}.ads_coupon_stats
union
select
    '${hivevar:dt}' dt,
    coupon_id,
    coupon_name,
    cast(sum(used_count_1d) as bigint),
    cast(count(*) as bigint)
from ${hivevar:app}.dws_tool_user_coupon_coupon_used_1d
where dt='${hivevar:dt}'
group by coupon_id,coupon_name;
