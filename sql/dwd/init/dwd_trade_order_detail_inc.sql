-- Source: bin/ods_to_dwd_init.sh | Task: dwd_trade_order_detail_inc
-- Required Hive variables: app, dt

set hive.exec.dynamic.partition.mode=nonstrict;
insert overwrite table ${hivevar:app}.dwd_trade_order_detail_inc partition (dt)
select
    od.id,
    order_id,
    user_id,
    sku_id,
    province_id,
    activity_id,
    activity_rule_id,
    coupon_id,
    date_format(create_time, 'yyyy-MM-dd') date_id,
    create_time,
    sku_num,
    split_original_amount,
    nvl(split_activity_amount,0.0),
    nvl(split_coupon_amount,0.0),
    split_total_amount,
    date_format(create_time,'yyyy-MM-dd')
from
(
    select
        data.id,
        data.order_id,
        data.sku_id,
        data.create_time,
        data.sku_num,
        data.sku_num * data.order_price split_original_amount,
        data.split_total_amount,
        data.split_activity_amount,
        data.split_coupon_amount
    from ${hivevar:app}.ods_order_detail_inc
    where dt = '${hivevar:dt}'
    and type = 'bootstrap-insert'
) od
left join
(
    select
        data.id,
        data.user_id,
        data.province_id
    from ${hivevar:app}.ods_order_info_inc
    where dt = '${hivevar:dt}'
    and type = 'bootstrap-insert'
) oi
on od.order_id = oi.id
left join
(
    select
        data.order_detail_id,
        data.activity_id,
        data.activity_rule_id
    from ${hivevar:app}.ods_order_detail_activity_inc
    where dt = '${hivevar:dt}'
    and type = 'bootstrap-insert'
) act
on od.id = act.order_detail_id
left join
(
    select
        data.order_detail_id,
        data.coupon_id
    from ${hivevar:app}.ods_order_detail_coupon_inc
    where dt = '${hivevar:dt}'
    and type = 'bootstrap-insert'
) cou
on od.id = cou.order_detail_id;
