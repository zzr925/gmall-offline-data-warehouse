-- Source: bin/dwd_to_dws_1d.sh | Task: dws_trade_user_sku_order_1d
-- Required Hive variables: app, dt

set hive.vectorized.execution.enabled = false;
insert overwrite table ${hivevar:app}.dws_trade_user_sku_order_1d partition(dt='${hivevar:dt}')
select
    user_id,
    id,
    sku_name,
    category1_id,
    category1_name,
    category2_id,
    category2_name,
    category3_id,
    category3_name,
    tm_id,
    tm_name,
    order_count,
    order_num,
    order_original_amount,
    activity_reduce_amount,
    coupon_reduce_amount,
    order_total_amount
from
(
    select
        user_id,
        sku_id,
        count(*) order_count,
        sum(sku_num) order_num,
        sum(split_original_amount) order_original_amount,
        sum(nvl(split_activity_amount,0)) activity_reduce_amount,
        sum(nvl(split_coupon_amount,0)) coupon_reduce_amount,
        sum(split_total_amount) order_total_amount
    from ${hivevar:app}.dwd_trade_order_detail_inc
    where dt='${hivevar:dt}'
    group by user_id,sku_id
)od
left join
(
    select
        id,
        sku_name,
        category1_id,
        category1_name,
        category2_id,
        category2_name,
        category3_id,
        category3_name,
        tm_id,
        tm_name
    from ${hivevar:app}.dim_sku_full
    where dt='${hivevar:dt}'
)sku
on od.sku_id=sku.id;
set hive.vectorized.execution.enabled = true;
