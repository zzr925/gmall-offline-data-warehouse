-- Source: bin/dwd_to_dws_1d.sh | Task: dws_interaction_sku_favor_add_1d
-- Required Hive variables: app, dt

insert overwrite table ${hivevar:app}.dws_interaction_sku_favor_add_1d partition(dt='${hivevar:dt}')
select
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
    favor_add_count
from
(
    select
        sku_id,
        count(*) favor_add_count
    from ${hivevar:app}.dwd_interaction_favor_add_inc
    where dt='${hivevar:dt}'
    group by sku_id
)favor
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
on favor.sku_id=sku.id;
