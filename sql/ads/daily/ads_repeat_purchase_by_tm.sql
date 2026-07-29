-- Source: bin/dws_to_ads.sh | Task: ads_repeat_purchase_by_tm
-- Required Hive variables: app, dt

insert overwrite table ${hivevar:app}.ads_repeat_purchase_by_tm
select * from ${hivevar:app}.ads_repeat_purchase_by_tm
union
select
    '${hivevar:dt}',
    30,
    tm_id,
    tm_name,
    cast(sum(if(order_count>=2,1,0))/sum(if(order_count>=1,1,0)) as decimal(16,2))
from
(
    select
        user_id,
        tm_id,
        tm_name,
        sum(order_count_30d) order_count
    from ${hivevar:app}.dws_trade_user_sku_order_nd
    where dt='${hivevar:dt}'
    group by user_id, tm_id,tm_name
)t1
group by tm_id,tm_name;
