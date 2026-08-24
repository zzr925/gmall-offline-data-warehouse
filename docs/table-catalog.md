# Hive 表目录

当前 DDL 共定义 79 张 Hive 外部表。表字段、类型、分区和 HDFS `LOCATION` 以 `sql/*/01_*_ddl.sql` 为准；下面只列出用途，便于查找。

## ODS（31 张）

| 表 | 用途 |
| --- | --- |
| `ods_log_inc` | 用户行为 JSON 日志 |
| `ods_activity_info_full`、`ods_activity_rule_full` | 活动及活动规则 |
| `ods_base_category1_full`、`ods_base_category2_full`、`ods_base_category3_full` | 一级至三级品类 |
| `ods_base_dic_full` | 编码字典 |
| `ods_base_province_full`、`ods_base_region_full` | 省份和地区 |
| `ods_base_trademark_full` | 品牌 |
| `ods_cart_info_full` | 购物车全量快照 |
| `ods_coupon_info_full` | 优惠券信息 |
| `ods_sku_attr_value_full`、`ods_sku_sale_attr_value_full` | 商品平台属性和销售属性 |
| `ods_sku_info_full`、`ods_spu_info_full` | SKU、SPU 商品信息 |
| `ods_promotion_pos_full`、`ods_promotion_refer_full` | 营销坑位和外部渠道 |
| `ods_cart_info_inc` | 购物车变更 |
| `ods_comment_info_inc` | 评论变更 |
| `ods_coupon_use_inc` | 优惠券领用变更 |
| `ods_favor_info_inc` | 收藏变更 |
| `ods_order_detail_inc` | 订单明细变更 |
| `ods_order_detail_activity_inc`、`ods_order_detail_coupon_inc` | 订单明细关联的活动和优惠券 |
| `ods_order_info_inc` | 订单变更 |
| `ods_order_refund_info_inc` | 订单退款变更 |
| `ods_order_status_log_inc` | 订单状态流水 |
| `ods_payment_info_inc` | 支付变更 |
| `ods_refund_payment_inc` | 退款支付变更 |
| `ods_user_info_inc` | 用户变更 |

## DIM（9 张）

| 表 | 用途 |
| --- | --- |
| `dim_sku_full` | SKU、SPU、品类和品牌维度 |
| `dim_coupon_full` | 优惠券维度 |
| `dim_activity_full` | 活动维度 |
| `dim_province_full` | 省份维度 |
| `dim_promotion_pos_full` | 营销坑位维度 |
| `dim_promotion_refer_full` | 外部营销渠道维度 |
| `dim_date` | 日期维度 |
| `tmp_dim_date_info` | 日期维度构建辅助表 |
| `dim_user_zip` | 用户拉链维度 |

## DWD（10 张）

| 表 | 用途 |
| --- | --- |
| `dwd_trade_cart_add_inc` | 加购事务明细 |
| `dwd_trade_order_detail_inc` | 下单事务明细 |
| `dwd_trade_pay_detail_suc_inc` | 支付成功事务明细 |
| `dwd_trade_cart_full` | 购物车周期快照 |
| `dwd_trade_trade_flow_acc` | 订单交易流程累积快照 |
| `dwd_tool_coupon_used_inc` | 优惠券使用事务明细 |
| `dwd_interaction_favor_add_inc` | 商品收藏事务明细 |
| `dwd_traffic_page_view_inc` | 页面浏览明细 |
| `dwd_user_register_inc` | 用户注册明细 |
| `dwd_user_login_inc` | 用户登录明细 |

## DWS（13 张）

| 表 | 用途 |
| --- | --- |
| `dws_trade_user_sku_order_1d` | 用户-SKU 单日下单汇总 |
| `dws_trade_user_order_1d` | 用户单日下单汇总 |
| `dws_trade_user_cart_add_1d` | 用户单日加购汇总 |
| `dws_trade_user_payment_1d` | 用户单日支付汇总 |
| `dws_trade_province_order_1d` | 省份单日订单汇总 |
| `dws_tool_user_coupon_coupon_used_1d` | 用户-优惠券单日使用汇总 |
| `dws_interaction_sku_favor_add_1d` | SKU 单日收藏汇总 |
| `dws_traffic_session_page_view_1d` | 会话单日页面浏览汇总 |
| `dws_traffic_page_visitor_page_view_1d` | 访客-页面单日浏览汇总 |
| `dws_trade_user_sku_order_nd` | 用户-SKU N 日下单汇总 |
| `dws_trade_province_order_nd` | 省份 N 日订单汇总 |
| `dws_trade_user_order_td` | 用户历史至今订单汇总 |
| `dws_user_user_login_td` | 用户历史至今登录汇总 |

## ADS（16 张）

| 表 | 用途 |
| --- | --- |
| `ads_traffic_stats_by_channel` | 渠道流量统计 |
| `ads_page_path` | 页面路径统计 |
| `ads_user_change` | 用户流失和回流统计 |
| `ads_user_retention` | 用户留存统计 |
| `ads_user_stats` | 用户新增和活跃统计 |
| `ads_user_action` | 用户行为漏斗 |
| `ads_new_order_user_stats` | 新增下单用户统计 |
| `ads_order_continuously_user_count` | 连续下单用户统计 |
| `ads_repeat_purchase_by_tm` | 品牌复购率 |
| `ads_order_stats_by_tm` | 品牌下单统计 |
| `ads_order_stats_by_cate` | 品类下单统计 |
| `ads_sku_cart_num_top3_by_cate` | 品类购物车商品 Top 3 |
| `ads_sku_favor_count_top3_by_tm` | 品牌收藏商品 Top 3 |
| `ads_order_to_pay_interval_avg` | 下单到支付平均间隔 |
| `ads_order_by_province` | 省份交易统计 |
| `ads_coupon_stats` | 优惠券使用统计 |
