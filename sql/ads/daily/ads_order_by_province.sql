-- Source: bin/dws_to_ads.sh | Task: ads_order_by_province
-- Required Hive variables: app, dt

insert overwrite table ${hivevar:app}.ads_order_by_province
select * from ${hivevar:app}.ads_order_by_province
union
select
    '${hivevar:dt}' dt,
    1 recent_days,
    province_id,
    province_name,
    area_code,
    iso_code,
    iso_3166_2,
    order_count_1d,
    order_total_amount_1d
from ${hivevar:app}.dws_trade_province_order_1d
where dt='${hivevar:dt}'
union
select
    '${hivevar:dt}' dt,
    recent_days,
    province_id,
    province_name,
    area_code,
    iso_code,
    iso_3166_2,
    case recent_days
        when 7 then order_count_7d
        when 30 then order_count_30d
    end order_count,
    case recent_days
        when 7 then order_total_amount_7d
        when 30 then order_total_amount_30d
    end order_total_amount
from ${hivevar:app}.dws_trade_province_order_nd lateral view explode(array(7,30)) tmp as recent_days
where dt='${hivevar:dt}';
