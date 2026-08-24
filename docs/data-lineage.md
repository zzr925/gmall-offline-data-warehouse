# 数据血缘与分层设计

项目采用经典的五层离线数仓模型。每层只承担一类职责，SQL 按层和处理场景存放，便于单表重跑和定位问题。

```mermaid
flowchart TB
  mysql["MySQL 业务库"] --> full["DataX 全量"]
  mysql --> inc["Maxwell 增量"]
  log["用户行为日志"] --> collect["Flume"]
  full --> hdfs["HDFS 原始目录"]
  inc --> hdfs
  collect --> hdfs
  hdfs --> ods["ODS"]
  ods --> dim["DIM"]
  ods --> dwd["DWD"]
  dim --> dws["DWS"]
  dwd --> dws
  dws --> ads["ADS"]
  ads --> report["MySQL 报表库"]
```

## 分层职责

| 层 | 处理内容 | 代表表 |
| --- | --- | --- |
| ODS | 保留按日期到达的业务原始记录和 JSON 日志，不在装载阶段改变业务含义 | `ods_order_info_inc`、`ods_log_inc` |
| DIM | 维护商品、活动、优惠券、地区、营销和用户维度 | `dim_sku_full`、`dim_province_full`、`dim_user_zip` |
| DWD | 将 ODS 记录整理成交易、流量、用户、互动等明细事实 | `dwd_trade_order_detail_inc`、`dwd_traffic_page_view_inc` |
| DWS | 按主题和统计粒度汇总，提供 1 日、N 日及历史至今结果 | `dws_trade_user_order_1d`、`dws_trade_user_order_td` |
| ADS | 按报表需求组织最终指标，并提供 DataX 导出入口 | `ads_order_by_province`、`ads_user_retention` |

## 主题关系

- 交易域：订单、支付、加购、购物车、交易流程和优惠券使用；
- 流量域：页面浏览、访客和会话；
- 用户域：注册、登录和用户历史汇总；
- 互动域：商品收藏；
- 维度域：商品、品类、品牌、地区、活动和优惠券。

DIM 和 DWD 都直接读取 ODS。DWS 同时读取 DIM 和 DWD：DIM 提供名称、品类、品牌、省份等描述字段，DWD 提供事件和金额明细。ADS 主要读取 DWS，部分指标会结合多个 DWS 表或明细表。

## SQL 目录约定

```text
sql/
├── 00_database.sql
├── ods/01_ods_ddl.sql
├── dim/01_dim_ddl.sql
├── dwd/01_dwd_ddl.sql
├── dws/01_dws_ddl.sql
├── ads/01_ads_ddl.sql
├── dim/daily/、dim/init/
├── dwd/daily/、dwd/init/
├── dws/daily_1d/、dws/daily_nd/、dws/daily_td/、dws/init_td/
├── ads/daily/
└── checks/
```

`daily` 用于指定业务日期的日常加工，`init` 用于首次历史初始化。DWS 的目录名直接对应汇总范围：`daily_1d` 为单日，`daily_nd` 为滚动 N 日，`daily_td` 为历史至今，`init_td` 为历史至今表的首次初始化。

## 日期和重跑

所有分区字段均使用 `dt`。Shell 入口将日期作为 `--hivevar dt` 传给 Hive；未传日期时由 `common.sh` 解析为前一天。多数 DML 使用 `insert overwrite` 写入目标分区，因此重跑同一日期会刷新该日期结果，不会自动保留旧版本。
