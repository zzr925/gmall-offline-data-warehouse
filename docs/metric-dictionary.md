# ADS 指标字典

以下口径依据 `sql/ads/01_ads_ddl.sql` 与 `bin/dws_to_ads.sh` 整理，列出能够代表项目建模、窗口计算和业务分析能力的指标。`dt` 为统计截止日期；`recent_days` 取 1、7、30 时分别表示最近 1、7、30 天。

| ADS 表 | 统计粒度 | 上游表 | 核心口径 | 业务用途 |
| --- | --- | --- | --- | --- |
| `ads_traffic_stats_by_channel` | `dt`、`recent_days`、`channel` | `dws_traffic_session_page_view_1d` | UV 为去重 `mid_id`；会话数为记录数；平均停留时长为 `avg(during_time_1d) / 1000`；跳出率为单页会话数除以会话总数。 | 比较各渠道的获客规模与访问质量。 |
| `ads_user_action` | `dt` | 流量页面、加购、下单、支付主题 DWS 表 | 汇总首页浏览、商品详情浏览、加购、下单、支付的当日人数。 | 观察从浏览到支付的用户行为漏斗。 |
| `ads_order_by_province` | `dt`、`recent_days`、省份 | `dws_trade_province_order_1d`、`dws_trade_province_order_nd` | 1 日取日订单数和订单金额；7/30 日取对应滚动窗口字段。 | 支持按省份比较交易规模和金额。 |
| `ads_user_retention` | `dt`、用户新增日期 | `dws_user_user_login_td` | 对最近 7 日新增用户按首登日期分组；当日仍登录的用户数除以该批新增用户数，得到留存率。 | 分析不同新增批次的短期留存表现。 |
| `ads_repeat_purchase_by_tm` | `dt`、品牌 | `dws_trade_user_sku_order_nd` | 最近 30 日内，同一品牌下订单次数不少于 2 的用户数除以订单次数不少于 1 的用户数。 | 评估品牌复购表现。 |
| `ads_coupon_stats` | `dt`、优惠券 | `dws_tool_user_coupon_coupon_used_1d` | 优惠券使用次数为 `sum(used_count_1d)`，使用人数为按优惠券分组的用户记录数。 | 分析优惠券使用规模和覆盖人群。 |

## 口径复核入口

- ADS 表字段与存储路径：[01_ads_ddl.sql](../sql/ads/01_ads_ddl.sql)
- ADS 加工逻辑：[dws_to_ads.sh](../bin/dws_to_ads.sh)
- ADS 导出逻辑：[hdfs_to_mysql.sh](../bin/hdfs_to_mysql.sh)

执行口径变更前，应同步调整 DDL、加工脚本、导出配置和下游报表字段，避免同名指标出现不一致的统计范围。
