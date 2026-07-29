-- Source: bin/dws_to_ads.sh | Task: ads_order_continuously_user_count
-- Required Hive variables: app, dt

insert overwrite table ${hivevar:app}.ads_order_continuously_user_count
select * from ${hivevar:app}.ads_order_continuously_user_count
union
select
    '${hivevar:dt}',
    7,
    count(distinct(user_id))
from
(
    select
        user_id,
        datediff(lead(dt,2,'9999-12-31') over(partition by user_id order by dt),dt) diff
    from ${hivevar:app}.dws_trade_user_order_1d
    where dt>=date_add('${hivevar:dt}',-6)
)t1
where diff=2;
