-- Source: bin/ods_to_dim_init.sh | Task: dim_sku_full
-- Required Hive variables: app, dt

with
sku as
(
    select
        id,
        price,
        sku_name,
        sku_desc,
        weight,
        is_sale,
        spu_id,
        category3_id,
        tm_id,
        create_time
    from ${hivevar:app}.ods_sku_info_full
    where dt='${hivevar:dt}'
),
spu as
(
    select
        id,
        spu_name
    from ${hivevar:app}.ods_spu_info_full
    where dt='${hivevar:dt}'
),
c3 as
(
    select
        id,
        name,
        category2_id
    from ${hivevar:app}.ods_base_category3_full
    where dt='${hivevar:dt}'
),
c2 as
(
    select
        id,
        name,
        category1_id
    from ${hivevar:app}.ods_base_category2_full
    where dt='${hivevar:dt}'
),
c1 as
(
    select
        id,
        name
    from ${hivevar:app}.ods_base_category1_full
    where dt='${hivevar:dt}'
),
tm as
(
    select
        id,
        tm_name
    from ${hivevar:app}.ods_base_trademark_full
    where dt='${hivevar:dt}'
),
attr as
(
    select
        sku_id,
        collect_set(named_struct('attr_id',attr_id,'value_id',value_id,'attr_name',attr_name,'value_name',value_name)) attrs
    from ${hivevar:app}.ods_sku_attr_value_full
    where dt='${hivevar:dt}'
    group by sku_id
),
sale_attr as
(
    select
        sku_id,
        collect_set(named_struct('sale_attr_id',sale_attr_id,'sale_attr_value_id',sale_attr_value_id,'sale_attr_name',sale_attr_name,'sale_attr_value_name',sale_attr_value_name)) sale_attrs
    from ${hivevar:app}.ods_sku_sale_attr_value_full
    where dt='${hivevar:dt}'
    group by sku_id
)
insert overwrite table ${hivevar:app}.dim_sku_full partition(dt='${hivevar:dt}')
select
    sku.id,
    sku.price,
    sku.sku_name,
    sku.sku_desc,
    sku.weight,
    sku.is_sale,
    sku.spu_id,
    spu.spu_name,
    sku.category3_id,
    c3.name,
    c3.category2_id,
    c2.name,
    c2.category1_id,
    c1.name,
    sku.tm_id,
    tm.tm_name,
    attr.attrs,
    sale_attr.sale_attrs,
    sku.create_time
from sku
left join spu on sku.spu_id=spu.id
left join c3 on sku.category3_id=c3.id
left join c2 on c3.category2_id=c2.id
left join c1 on c2.category1_id=c1.id
left join tm on sku.tm_id=tm.id
left join attr on sku.id=attr.sku_id
left join sale_attr on sku.id=sale_attr.sku_id;
