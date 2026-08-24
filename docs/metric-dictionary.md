# ADS 指标字典

ADS 表面向报表和分析使用。`dt` 是统计日期，`recent_days` 表示统计窗口；不同表支持的窗口不同，以对应 DDL 和 SQL 为准。

| 表 | 粒度 | 主要字段或指标 | 统计窗口 |
| --- | --- | --- | --- |
| `ads_traffic_stats_by_channel` | 日期、渠道 | UV、会话数、平均停留秒数、平均浏览页数、跳出率 | 1/7/30 日 |
| `ads_page_path` | 日期、起始页、目标页 | 页面跳转次数 | 单日 |
| `ads_user_change` | 日期 | 流失用户数、回流用户数 | 单日 |
| `ads_user_retention` | 日期、新增日期、留存天数 | 留存人数、新增人数、留存率 | 由新增日期和统计日期决定 |
| `ads_user_stats` | 日期、窗口 | 新增用户数、活跃用户数 | 1/7/30 日 |
| `ads_user_action` | 日期 | 首页、商品详情、加购、下单、支付人数 | 单日 |
| `ads_new_order_user_stats` | 日期、窗口 | 窗口内新增下单用户数 | 1/7/30 日 |
| `ads_order_continuously_user_count` | 日期、窗口 | 近 7 日内连续 3 日下单用户数 | 7 日 |
| `ads_repeat_purchase_by_tm` | 日期、品牌、窗口 | 品牌复购率 | 30 日 |
| `ads_order_stats_by_tm` | 日期、品牌、窗口 | 下单数、下单人数 | 1/7/30 日 |
| `ads_order_stats_by_cate` | 日期、三级品类、窗口 | 下单数、下单人数 | 1/7/30 日 |
| `ads_sku_cart_num_top3_by_cate` | 日期、品类、SKU | 购物车商品数量及品类内排名 | 当前购物车快照 |
| `ads_sku_favor_count_top3_by_tm` | 日期、品牌、SKU | 收藏次数及品牌内排名 | 单日收藏 |
| `ads_order_to_pay_interval_avg` | 日期 | 下单到支付平均间隔，单位秒 | 累计交易流程 |
| `ads_order_by_province` | 日期、省份、窗口 | 订单数、订单金额 | 1/7/30 日 |
| `ads_coupon_stats` | 日期、优惠券 | 使用次数、使用人数 | 单日 |

## 口径说明

- 订单数、下单人数和订单金额分别由字段 `order_count`、`order_user_count`、`order_total_amount` 表示，不要混用。
- `ads_order_continuously_user_count` 的“连续”由近 7 日订单明细计算，目标是连续 3 日下单人数。
- `ads_repeat_purchase_by_tm` 按品牌统计 30 日内复购率，具体分子、分母见 [`sql/ads/daily/ads_repeat_purchase_by_tm.sql`](../sql/ads/daily/ads_repeat_purchase_by_tm.sql)。
- 流量表的停留时长在 ADS 中转换为秒；跳出率按会话只有一个页面计算。
- `ads_user_retention` 的留存率由留存人数除以对应新增用户数得到，新增日期和留存天数同时构成结果粒度。

## 变更要求

修改指标时，至少同步检查以下内容：

1. ADS DDL 的字段、类型和注释；
2. `sql/ads/daily/` 中的加工 SQL；
3. 上游 DWS 或 DWD 的字段和口径；
4. DataX 导出作业的列映射；
5. 本文档及 `sql/checks/` 中的校验。

以 SQL 实际实现为最终口径，本文用于快速查找，不替代字段定义。
