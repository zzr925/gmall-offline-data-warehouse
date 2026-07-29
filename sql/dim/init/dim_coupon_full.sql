-- Source: bin/ods_to_dim_init.sh | Task: dim_coupon_full
-- Required Hive variables: app, dt

insert overwrite table ${hivevar:app}.dim_coupon_full partition(dt='${hivevar:dt}')
select
    id,
    coupon_name,
    coupon_type,
    coupon_dic.dic_name,
    condition_amount,
    condition_num,
    activity_id,
    benefit_amount,
    benefit_discount,
    case coupon_type
        when '3201' then concat('满',condition_amount,'元减',benefit_amount,'元')
        when '3202' then concat('满',condition_num,'件打', benefit_discount,' 折')
        when '3203' then concat('减',benefit_amount,'元')
    end benefit_rule,
    create_time,
    range_type,
    range_dic.dic_name,
    limit_num,
    taken_count,
    start_time,
    end_time,
    operate_time,
    expire_time
from
(
    select
        id,
        coupon_name,
        coupon_type,
        condition_amount,
        condition_num,
        activity_id,
        benefit_amount,
        benefit_discount,
        create_time,
        range_type,
        limit_num,
        taken_count,
        start_time,
        end_time,
        operate_time,
        expire_time
    from ${hivevar:app}.ods_coupon_info_full
    where dt='${hivevar:dt}'
)ci
left join
(
    select
        dic_code,
        dic_name
    from ${hivevar:app}.ods_base_dic_full
    where dt='${hivevar:dt}'
    and parent_code='32'
)coupon_dic
on ci.coupon_type=coupon_dic.dic_code
left join
(
    select
        dic_code,
        dic_name
    from ${hivevar:app}.ods_base_dic_full
    where dt='${hivevar:dt}'
    and parent_code='33'
)range_dic
on ci.range_type=range_dic.dic_code;
