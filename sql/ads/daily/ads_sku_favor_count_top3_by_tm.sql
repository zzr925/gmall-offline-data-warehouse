-- Source: bin/dws_to_ads.sh | Task: ads_sku_favor_count_top3_by_tm
-- Required Hive variables: app, dt

insert overwrite table ${hivevar:app}.ads_sku_favor_count_top3_by_tm
select * from ${hivevar:app}.ads_sku_favor_count_top3_by_tm
union
select
    '${hivevar:dt}' dt,
    tm_id,
    tm_name,
    sku_id,
    sku_name,
    favor_add_count_1d,
    rk
from
(
    select
        tm_id,
        tm_name,
        sku_id,
        sku_name,
        favor_add_count_1d,
        rank() over (partition by tm_id order by favor_add_count_1d desc) rk
    from ${hivevar:app}.dws_interaction_sku_favor_add_1d
    where dt='${hivevar:dt}'
)t1
where rk<=3;
