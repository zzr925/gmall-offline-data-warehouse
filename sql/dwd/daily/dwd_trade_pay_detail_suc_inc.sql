-- Source: bin/ods_to_dwd.sh | Task: dwd_trade_pay_detail_suc_inc
-- Required Hive variables: app, dt

insert overwrite table ${hivevar:app}.dwd_trade_pay_detail_suc_inc partition (dt='${hivevar:dt}')
select
    od.id,
    od.order_id,
    user_id,
    sku_id,
    province_id,
    activity_id,
    activity_rule_id,
    coupon_id,
    payment_type,
    pay_dic.dic_name,
    date_format(callback_time,'yyyy-MM-dd') date_id,
    callback_time,
    sku_num,
    split_original_amount,
    nvl(split_activity_amount,0.0),
    nvl(split_coupon_amount,0.0),
    split_total_amount
from
(
    select
        data.id,
        data.order_id,
        data.sku_id,
        data.sku_num,
        data.sku_num * data.order_price split_original_amount,
        data.split_total_amount,
        data.split_activity_amount,
        data.split_coupon_amount
    from ${hivevar:app}.ods_order_detail_inc
    where (dt = '${hivevar:dt}' or dt = date_add('${hivevar:dt}',-1))
    and (type = 'insert' or type = 'bootstrap-insert')
) od
join
(
    select
        data.user_id,
        data.order_id,
        data.payment_type,
        data.callback_time
    from ${hivevar:app}.ods_payment_info_inc
    where dt='${hivevar:dt}'
    and type='update'
    and array_contains(map_keys(old),'payment_status')
    and data.payment_status='1602'
) pi
on od.order_id=pi.order_id
left join
(
    select
        data.id,
        data.province_id
    from ${hivevar:app}.ods_order_info_inc
    where (dt = '${hivevar:dt}' or dt = date_add('${hivevar:dt}',-1))
    and (type = 'insert' or type = 'bootstrap-insert')
) oi
on od.order_id = oi.id
left join
(
    select
        data.order_detail_id,
        data.activity_id,
        data.activity_rule_id
    from ${hivevar:app}.ods_order_detail_activity_inc
    where (dt = '${hivevar:dt}' or dt = date_add('${hivevar:dt}',-1))
    and (type = 'insert' or type = 'bootstrap-insert')
) act
on od.id = act.order_detail_id
left join
(
    select
        data.order_detail_id,
        data.coupon_id
    from ${hivevar:app}.ods_order_detail_coupon_inc
    where (dt = '${hivevar:dt}' or dt = date_add('${hivevar:dt}',-1))
    and (type = 'insert' or type = 'bootstrap-insert')
) cou
on od.id = cou.order_detail_id
left join
(
    select
        dic_code,
        dic_name
    from ${hivevar:app}.ods_base_dic_full
    where dt='${hivevar:dt}'
    and parent_code='11'
) pay_dic
on pi.payment_type=pay_dic.dic_code;
