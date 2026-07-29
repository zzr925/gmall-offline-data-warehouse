-- Source: bin/dwd_to_dws_1d.sh | Task: dws_tool_user_coupon_coupon_used_1d
-- Required Hive variables: app, dt

insert overwrite table ${hivevar:app}.dws_tool_user_coupon_coupon_used_1d partition(dt='${hivevar:dt}')
select
    user_id,
    coupon_id,
    coupon_name,
    coupon_type_code,
    coupon_type_name,
    benefit_rule,
    used_count
from
(
    select
        user_id,
        coupon_id,
        count(*) used_count
    from ${hivevar:app}.dwd_tool_coupon_used_inc
    where dt='${hivevar:dt}'
    group by user_id,coupon_id
)t1
left join
(
    select
        id,
        coupon_name,
        coupon_type_code,
        coupon_type_name,
        benefit_rule
    from ${hivevar:app}.dim_coupon_full
    where dt='${hivevar:dt}'
)t2
on t1.coupon_id=t2.id;
