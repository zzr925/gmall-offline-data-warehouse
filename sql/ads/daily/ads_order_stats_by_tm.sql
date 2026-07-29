-- Source: bin/dws_to_ads.sh | Task: ads_order_stats_by_tm
-- Required Hive variables: app, dt

insert overwrite table ${hivevar:app}.ads_order_stats_by_tm
select * from ${hivevar:app}.ads_order_stats_by_tm
union
select
    '${hivevar:dt}' dt,
    recent_days,
    tm_id,
    tm_name,
    order_count,
    order_user_count
from
(
    select
        1 recent_days,
        tm_id,
        tm_name,
        sum(order_count_1d) order_count,
        count(distinct(user_id)) order_user_count
    from ${hivevar:app}.dws_trade_user_sku_order_1d
    where dt='${hivevar:dt}'
    group by tm_id,tm_name
    union all
    select
        recent_days,
        tm_id,
        tm_name,
        sum(order_count),
        count(distinct(if(order_count>0,user_id,null)))
    from
    (
        select
            recent_days,
            user_id,
            tm_id,
            tm_name,
            case recent_days
                when 7 then order_count_7d
                when 30 then order_count_30d
            end order_count
        from ${hivevar:app}.dws_trade_user_sku_order_nd lateral view explode(array(7,30)) tmp as recent_days
        where dt='${hivevar:dt}'
    )t1
    group by recent_days,tm_id,tm_name
)odr;
