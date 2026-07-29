-- Source: bin/dws_1d_to_dws_nd.sh | Task: dws_trade_province_order_nd
-- Required Hive variables: app, dt

insert overwrite table ${hivevar:app}.dws_trade_province_order_nd partition(dt='${hivevar:dt}')
select
    province_id,
    province_name,
    area_code,
    iso_code,
    iso_3166_2,
    sum(if(dt>=date_add('${hivevar:dt}',-6),order_count_1d,0)),
    sum(if(dt>=date_add('${hivevar:dt}',-6),order_original_amount_1d,0)),
    sum(if(dt>=date_add('${hivevar:dt}',-6),activity_reduce_amount_1d,0)),
    sum(if(dt>=date_add('${hivevar:dt}',-6),coupon_reduce_amount_1d,0)),
    sum(if(dt>=date_add('${hivevar:dt}',-6),order_total_amount_1d,0)),
    sum(order_count_1d),
    sum(order_original_amount_1d),
    sum(activity_reduce_amount_1d),
    sum(coupon_reduce_amount_1d),
    sum(order_total_amount_1d)
from ${hivevar:app}.dws_trade_province_order_1d
where dt>=date_add('${hivevar:dt}',-29)
and dt<='${hivevar:dt}'
group by province_id,province_name,area_code,iso_code,iso_3166_2;
