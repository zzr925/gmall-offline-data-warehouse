-- Source: bin/dws_to_ads.sh | Task: ads_sku_cart_num_top3_by_cate
-- Required Hive variables: app, dt

set hive.mapjoin.optimized.hashtable=false;
insert overwrite table ${hivevar:app}.ads_sku_cart_num_top3_by_cate
select * from ${hivevar:app}.ads_sku_cart_num_top3_by_cate
union
select
    '${hivevar:dt}' dt,
    category1_id,
    category1_name,
    category2_id,
    category2_name,
    category3_id,
    category3_name,
    sku_id,
    sku_name,
    cart_num,
    rk
from
(
    select
        sku_id,
        sku_name,
        category1_id,
        category1_name,
        category2_id,
        category2_name,
        category3_id,
        category3_name,
        cart_num,
        rank() over (partition by category1_id,category2_id,category3_id order by cart_num desc) rk
    from
    (
        select
            sku_id,
            sum(sku_num) cart_num
        from ${hivevar:app}.dwd_trade_cart_full
        where dt='${hivevar:dt}'
        group by sku_id
    )cart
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
            category3_name
        from ${hivevar:app}.dim_sku_full
        where dt='${hivevar:dt}'
    )sku
    on cart.sku_id=sku.id
)t1
where rk<=3;
set hive.mapjoin.optimized.hashtable=true;
