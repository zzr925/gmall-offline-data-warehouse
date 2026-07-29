-- Source: bin/dws_1d_to_dws_td.sh | Task: dws_trade_user_order_td
-- Required Hive variables: app, dt

insert overwrite table ${hivevar:app}.dws_trade_user_order_td partition (dt = '${hivevar:dt}')
select nvl(old.user_id, new.user_id),
       if(old.user_id is not null, old.order_date_first, '${hivevar:dt}'),
       if(new.user_id is not null, '${hivevar:dt}', old.order_date_last),
       nvl(old.order_count_td, 0) + nvl(new.order_count_1d, 0),
       nvl(old.order_num_td, 0) + nvl(new.order_num_1d, 0),
       nvl(old.original_amount_td, 0) + nvl(new.order_original_amount_1d, 0),
       nvl(old.activity_reduce_amount_td, 0) + nvl(new.activity_reduce_amount_1d, 0),
       nvl(old.coupon_reduce_amount_td, 0) + nvl(new.coupon_reduce_amount_1d, 0),
       nvl(old.total_amount_td, 0) + nvl(new.order_total_amount_1d, 0)
from (
         select user_id,
                order_date_first,
                order_date_last,
                order_count_td,
                order_num_td,
                original_amount_td,
                activity_reduce_amount_td,
                coupon_reduce_amount_td,
                total_amount_td
         from ${hivevar:app}.dws_trade_user_order_td
         where dt = date_add('${hivevar:dt}', -1)
     ) old
         full outer join
     (
         select user_id,
                order_count_1d,
                order_num_1d,
                order_original_amount_1d,
                activity_reduce_amount_1d,
                coupon_reduce_amount_1d,
                order_total_amount_1d
         from ${hivevar:app}.dws_trade_user_order_1d
         where dt = '${hivevar:dt}'
     ) new
     on old.user_id = new.user_id;
