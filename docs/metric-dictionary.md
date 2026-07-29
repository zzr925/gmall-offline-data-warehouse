# ADS 指标字典

ADS 层提供以下报表指标。`dt` 表示统计截止日期；`recent_days` 为 1、7 或 30 时分别表示最近 1、7 或 30 日。最终字段和加工逻辑以 `sql/ads/daily/` 中对应 SQL 为准。

| ADS 表 | 统计粒度 | 上游主题 | 主要口径/用途 |
| --- | --- | --- | --- |
| `ads_traffic_stats_by_channel` | `dt`、窗口、渠道 | 会话页面浏览 | 统计 UV、会话数、平均停留时长、平均浏览页数和跳出率，衡量渠道流量质量。 |
| `ads_page_path` | `dt`、起始页、目标页 | 页面浏览明细 | 统计页面跳转次数，用于分析常见访问路径。 |
| `ads_user_change` | `dt` | 用户登录至今汇总 | 输出流失用户数与回流用户数。 |
| `ads_user_retention` | `dt`、新增日期、留存天数 | 用户登录至今汇总 | 对新增用户分批计算留存人数、用户数和留存率。 |
| `ads_user_stats` | `dt`、窗口 | 用户注册和登录主题 | 统计新增用户数与活跃用户数。 |
| `ads_user_action` | `dt` | 流量、加购、下单、支付主题 | 输出首页浏览、商品详情浏览、加购、下单、支付人数，构成行为漏斗。 |
| `ads_new_order_user_stats` | `dt`、窗口 | 用户订单至今汇总 | 统计窗口内首次下单用户数。 |
| `ads_order_continuously_user_count` | `dt`、7 日窗口 | 用户订单 1 日汇总 | 统计近 7 日内连续 3 日下单用户数。 |
| `ads_repeat_purchase_by_tm` | `dt`、30 日窗口、品牌 | 用户商品订单 N 日汇总 | 按品牌计算复购率。 |
| `ads_order_stats_by_tm` | `dt`、窗口、品牌 | 用户商品订单 1 日/N 日汇总 | 统计品牌下单次数和下单用户数。 |
| `ads_order_stats_by_cate` | `dt`、窗口、三级品类 | 用户商品订单 1 日/N 日汇总 | 统计各级品类的下单次数和下单用户数。 |
| `ads_sku_cart_num_top3_by_cate` | `dt`、三级品类、SKU | 购物车全量与商品维度 | 计算各品类购物车商品数量 Top 3。 |
| `ads_sku_favor_count_top3_by_tm` | `dt`、品牌、SKU | 商品收藏 1 日与商品维度 | 计算各品牌商品收藏次数 Top 3。 |
| `ads_order_to_pay_interval_avg` | `dt` | 交易流程累计表 | 统计下单至支付的平均间隔秒数。 |
| `ads_order_by_province` | `dt`、窗口、省份 | 省份订单 1 日/N 日汇总 | 统计省份订单数与订单金额。 |
| `ads_coupon_stats` | `dt`、优惠券 | 用户优惠券使用 1 日汇总 | 统计优惠券使用次数和使用人数。 |

## 口径变更要求

变更任一 ADS 指标时，应同步修改对应 DML、ADS DDL、DataX 列映射、本指标字典和相关质量检查或对账 SQL，避免同名指标口径不一致。
