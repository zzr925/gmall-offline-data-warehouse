-- Source: bin/ods_to_dim_init.sh | Task: dim_activity_full
-- Required Hive variables: app, dt

insert overwrite table ${hivevar:app}.dim_activity_full partition(dt='${hivevar:dt}')
select
    rule.id,
    info.id,
    activity_name,
    rule.activity_type,
    dic.dic_name,
    activity_desc,
    start_time,
    end_time,
    create_time,
    condition_amount,
    condition_num,
    benefit_amount,
    benefit_discount,
    case rule.activity_type
        when '3101' then concat('满',condition_amount,'元减',benefit_amount,'元')
        when '3102' then concat('满',condition_num,'件打', benefit_discount,' 折')
        when '3103' then concat('打', benefit_discount,'折')
    end benefit_rule,
    benefit_level
from
(
    select
        id,
        activity_id,
        activity_type,
        condition_amount,
        condition_num,
        benefit_amount,
        benefit_discount,
        benefit_level
    from ${hivevar:app}.ods_activity_rule_full
    where dt='${hivevar:dt}'
)rule
left join
(
    select
        id,
        activity_name,
        activity_type,
        activity_desc,
        start_time,
        end_time,
        create_time
    from ${hivevar:app}.ods_activity_info_full
    where dt='${hivevar:dt}'
)info
on rule.activity_id=info.id
left join
(
    select
        dic_code,
        dic_name
    from ${hivevar:app}.ods_base_dic_full
    where dt='${hivevar:dt}'
    and parent_code='31'
)dic
on rule.activity_type=dic.dic_code;
