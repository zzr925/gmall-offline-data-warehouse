-- Source: bin/dws_1d_to_dws_td_init.sh | Task: dws_trade_user_order_td
-- Required Hive variables: app, dt

insert overwrite table ${hivevar:app}.dws_trade_user_order_td partition(dt='${hivevar:dt}')
select
    user_id,
    min(dt) login_date_first,
    max(dt) login_date_last,
    sum(order_count_1d) order_count,
    sum(order_num_1d) order_num,
    sum(order_original_amount_1d) original_amount,
    sum(activity_reduce_amount_1d) activity_reduce_amount,
    sum(coupon_reduce_amount_1d) coupon_reduce_amount,
    sum(order_total_amount_1d) total_amount
from ${hivevar:app}.dws_trade_user_order_1d
group by user_id;
