# 数据血缘与分层设计

项目采用五层分层模型：ODS 保留原始输入，DIM 和 DWD 分别承担维度与明细事实，DWS 汇总主题指标，ADS 面向报表输出。

```mermaid
flowchart TB
  subgraph source[数据源]
    db["MySQL 业务数据"]
    log["用户行为日志"]
  end
  subgraph warehouse[Hive 离线数仓]
    ods["ODS: 原始数据镜像"]
    dim["DIM: 商品、用户、活动、优惠券、地区"]
    dwd["DWD: 交易、流量、用户、互动明细"]
    dws["DWS: 用户、商品、省份、会话主题汇总"]
    ads["ADS: 报表指标"]
  end
  db --> ods
  log --> ods
  ods --> dim
  ods --> dwd
  dim --> dws
  dwd --> dws
  dws --> ads
```

| 层级 | 主要职责 | 代表性对象 |
| --- | --- | --- |
| ODS | 按日期保留结构化业务数据和 JSON 行为日志。 | `ods_order_info_inc`、`ods_log_inc` |
| DIM | 处理商品、地区、活动、优惠券和拉链用户等维度。 | `dim_sku_full`、`dim_user_zip` |
| DWD | 将业务变更与日志拆为交易、流量、用户、互动事实。 | `dwd_trade_order_detail_inc`、`dwd_traffic_page_view_inc` |
| DWS | 面向用户、商品、省份、会话等主题进行 1 日、N 日和历史至今汇总。 | `dws_trade_province_order_1d`、`dws_user_user_login_td` |
| ADS | 为分析和报表提供宽口径指标结果。 | `ads_order_by_province`、`ads_user_retention` |

所有 DML SQL 均位于与其层级对应的目录。`daily` 用于每日处理，`init` 用于首次历史初始化；DWS 再按 `daily_1d`、`daily_nd`、`daily_td` 和 `init_td` 区分汇总场景。
