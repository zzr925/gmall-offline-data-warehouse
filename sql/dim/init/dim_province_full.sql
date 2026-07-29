-- Source: bin/ods_to_dim_init.sh | Task: dim_province_full
-- Required Hive variables: app, dt

insert overwrite table ${hivevar:app}.dim_province_full partition(dt='${hivevar:dt}')
select
    province.id,
    province.name,
    province.area_code,
    province.iso_code,
    province.iso_3166_2,
    region_id,
    region_name
from
(
    select
        id,
        name,
        region_id,
        area_code,
        iso_code,
        iso_3166_2
    from ${hivevar:app}.ods_base_province_full
    where dt='${hivevar:dt}'
)province
left join
(
    select
        id,
        region_name
    from ${hivevar:app}.ods_base_region_full
    where dt='${hivevar:dt}'
)region
on province.region_id=region.id;
