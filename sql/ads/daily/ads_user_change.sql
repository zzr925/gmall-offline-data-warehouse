-- Source: bin/dws_to_ads.sh | Task: ads_user_change
-- Required Hive variables: app, dt

insert overwrite table ${hivevar:app}.ads_user_change
select * from ${hivevar:app}.ads_user_change
union
select
    churn.dt,
    user_churn_count,
    user_back_count
from
(
    select
        '${hivevar:dt}' dt,
        count(*) user_churn_count
    from ${hivevar:app}.dws_user_user_login_td
    where dt='${hivevar:dt}'
    and login_date_last=date_add('${hivevar:dt}',-7)
)churn
join
(
    select
        '${hivevar:dt}' dt,
        count(*) user_back_count
    from
    (
        select
            user_id,
            login_date_last
        from ${hivevar:app}.dws_user_user_login_td
        where dt='${hivevar:dt}'
        and login_date_last = '${hivevar:dt}'
    )t1
    join
    (
        select
            user_id,
            login_date_last login_date_previous
        from ${hivevar:app}.dws_user_user_login_td
        where dt=date_add('${hivevar:dt}',-1)
    )t2
    on t1.user_id=t2.user_id
    where datediff(login_date_last,login_date_previous)>=8
)back
on churn.dt=back.dt;
