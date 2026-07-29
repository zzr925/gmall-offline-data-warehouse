-- Source: bin/dwd_to_dws_1d.sh | Task: dws_trade_province_order_1d
-- Required Hive variables: app, dt

insert overwrite table ${hivevar:app}.dws_trade_province_order_1d partition(dt='${hivevar:dt}')
select
    province_id,
    province_name,
    area_code,
    iso_code,
    iso_3166_2,
    order_count_1d,
    order_original_amount_1d,
    activity_reduce_amount_1d,
    coupon_reduce_amount_1d,
    order_total_amount_1d
from
(
    select
        province_id,
        count(distinct(order_id)) order_count_1d,
        sum(split_original_amount) order_original_amount_1d,
        sum(nvl(split_activity_amount,0)) activity_reduce_amount_1d,
        sum(nvl(split_coupon_amount,0)) coupon_reduce_amount_1d,
        sum(split_total_amount) order_total_amount_1d
    from ${hivevar:app}.dwd_trade_order_detail_inc
    where dt='${hivevar:dt}'
    group by province_id
)o
left join
(
    select
        id,
        province_name,
        area_code,
        iso_code,
        iso_3166_2
    from ${hivevar:app}.dim_province_full
    where dt='${hivevar:dt}'
)p
on o.province_id=p.id;
