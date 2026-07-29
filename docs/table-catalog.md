# Hive 表目录

本目录由五层 DDL 自动整理。表结构、字段类型和 HDFS 位置以对应 `01_*_ddl.sql` 为准。

## ODS（31 张）

| 表名 | 说明 |
| --- | --- |
| `ods_log_inc` | 用户行为日志增量表 |
| `ods_activity_info_full` | 活动信息表 |
| `ods_activity_rule_full` | 活动规则表 |
| `ods_base_category1_full` | 一级品类表 |
| `ods_base_category2_full` | 二级品类表 |
| `ods_base_category3_full` | 三级品类表 |
| `ods_base_dic_full` | 编码字典表 |
| `ods_base_province_full` | 省份表 |
| `ods_base_region_full` | 地区表 |
| `ods_base_trademark_full` | 品牌表 |
| `ods_cart_info_full` | 购物车全量表 |
| `ods_coupon_info_full` | 优惠券信息表 |
| `ods_sku_attr_value_full` | 商品平台属性表 |
| `ods_sku_info_full` | 商品表 |
| `ods_sku_sale_attr_value_full` | 商品销售属性值表 |
| `ods_spu_info_full` | SPU表 |
| `ods_promotion_pos_full` | 营销坑位表 |
| `ods_promotion_refer_full` | 营销渠道表 |
| `ods_cart_info_inc` | 购物车增量表 |
| `ods_comment_info_inc` | 评论表 |
| `ods_coupon_use_inc` | 优惠券领用表 |
| `ods_favor_info_inc` | 收藏表 |
| `ods_order_detail_inc` | 订单明细表 |
| `ods_order_detail_activity_inc` | 订单明细活动关联表 |
| `ods_order_detail_coupon_inc` | 订单明细优惠券关联表 |
| `ods_order_info_inc` | 订单表 |
| `ods_order_refund_info_inc` | 退单表 |
| `ods_order_status_log_inc` | 订单状态流水表 |
| `ods_payment_info_inc` | 支付表 |
| `ods_refund_payment_inc` | 退款表 |
| `ods_user_info_inc` | 用户表 |

## DIM（9 张）

| 表名 | 说明 |
| --- | --- |
| `dim_sku_full` | 商品维度表 |
| `dim_coupon_full` | 优惠券维度表 |
| `dim_activity_full` | 活动维度表 |
| `dim_province_full` | 地区维度表 |
| `dim_promotion_pos_full` | 营销坑位维度表 |
| `dim_promotion_refer_full` | 营销渠道维度表 |
| `dim_date` | 日期维度表 |
| `tmp_dim_date_info` | 时间维度表 |
| `dim_user_zip` | 用户维度表 |

## DWD（10 张）

| 表名 | 说明 |
| --- | --- |
| `dwd_trade_cart_add_inc` | 交易域加购事务事实表 |
| `dwd_trade_order_detail_inc` | 交易域下单事务事实表 |
| `dwd_trade_pay_detail_suc_inc` | 交易域支付成功事务事实表 |
| `dwd_trade_cart_full` | 交易域购物车周期快照事实表 |
| `dwd_trade_trade_flow_acc` | 交易域交易流程累积快照事实表 |
| `dwd_tool_coupon_used_inc` | 优惠券使用（支付）事务事实表 |
| `dwd_interaction_favor_add_inc` | 互动域收藏商品事务事实表 |
| `dwd_traffic_page_view_inc` | 流量域页面浏览事务事实表 |
| `dwd_user_register_inc` | 用户域用户注册事务事实表 |
| `dwd_user_login_inc` | 用户域用户登录事务事实表 |

## DWS（13 张）

| 表名 | 说明 |
| --- | --- |
| `dws_trade_user_sku_order_1d` | 交易域用户商品粒度订单最近1日汇总表 |
| `dws_trade_user_order_1d` | 交易域用户粒度订单最近1日汇总表 |
| `dws_trade_user_cart_add_1d` | 交易域用户粒度加购最近1日汇总表 |
| `dws_trade_user_payment_1d` | 交易域用户粒度支付最近1日汇总表 |
| `dws_trade_province_order_1d` | 交易域省份粒度订单最近1日汇总表 |
| `dws_tool_user_coupon_coupon_used_1d` | 工具域用户优惠券粒度优惠券使用(支付)最近1日汇总表 |
| `dws_interaction_sku_favor_add_1d` | 互动域商品粒度收藏商品最近1日汇总表 |
| `dws_traffic_session_page_view_1d` | 流量域会话粒度页面浏览最近1日汇总表 |
| `dws_traffic_page_visitor_page_view_1d` | 流量域访客页面粒度页面浏览最近1日汇总表 |
| `dws_trade_user_sku_order_nd` | 交易域用户商品粒度订单最近n日汇总表 |
| `dws_trade_province_order_nd` | 交易域省份粒度订单最近n日汇总表 |
| `dws_trade_user_order_td` | 交易域用户粒度订单历史至今汇总表 |
| `dws_user_user_login_td` | 用户域用户粒度登录历史至今汇总表 |

## ADS（16 张）

| 表名 | 说明 |
| --- | --- |
| `ads_traffic_stats_by_channel` | 各渠道流量统计 |
| `ads_page_path` | 页面浏览路径分析 |
| `ads_user_change` | 用户变动统计 |
| `ads_user_retention` | 用户留存率 |
| `ads_user_stats` | 用户新增活跃统计 |
| `ads_user_action` | 用户行为漏斗分析 |
| `ads_new_order_user_stats` | 新增下单用户统计 |
| `ads_order_continuously_user_count` | 最近7日内连续3日下单用户数统计 |
| `ads_repeat_purchase_by_tm` | 最近30日各品牌复购率统计 |
| `ads_order_stats_by_tm` | 各品牌商品下单统计 |
| `ads_order_stats_by_cate` | 各品类商品下单统计 |
| `ads_sku_cart_num_top3_by_cate` | 各品类商品购物车存量Top3 |
| `ads_sku_favor_count_top3_by_tm` | 各品牌商品收藏次数Top3 |
| `ads_order_to_pay_interval_avg` | 下单到支付时间间隔平均值统计 |
| `ads_order_by_province` | 各省份交易统计 |
| `ads_coupon_stats` | 优惠券使用统计 |
