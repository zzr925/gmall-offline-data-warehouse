-- Source: bin/dws_1d_to_dws_nd.sh | Task: dws_trade_user_sku_order_nd
-- Required Hive variables: app, dt

insert overwrite table ${hivevar:app}.dws_trade_user_sku_order_nd partition(dt='${hivevar:dt}')
select
    user_id,
    sku_id,
    sku_name,
    category1_id,
    category1_name,
    category2_id,
    category2_name,
    category3_id,
    category3_name,
    tm_id,
    tm_name,
    sum(if(dt>=date_add('${hivevar:dt}',-6),order_count_1d,0)),
    sum(if(dt>=date_add('${hivevar:dt}',-6),order_num_1d,0)),
    sum(if(dt>=date_add('${hivevar:dt}',-6),order_original_amount_1d,0)),
    sum(if(dt>=date_add('${hivevar:dt}',-6),activity_reduce_amount_1d,0)),
    sum(if(dt>=date_add('${hivevar:dt}',-6),coupon_reduce_amount_1d,0)),
    sum(if(dt>=date_add('${hivevar:dt}',-6),order_total_amount_1d,0)),
    sum(order_count_1d),
    sum(order_num_1d),
    sum(order_original_amount_1d),
    sum(activity_reduce_amount_1d),
    sum(coupon_reduce_amount_1d),
    sum(order_total_amount_1d)
from ${hivevar:app}.dws_trade_user_sku_order_1d
where dt>=date_add('${hivevar:dt}',-30)
group by  user_id,sku_id,sku_name,category1_id,category1_name,category2_id,category2_name,category3_id,category3_name,tm_id,tm_name;
