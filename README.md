# Gmall Offline Data Warehouse

基于 Hive 的电商离线数据仓库项目，采用 ODS、DIM、DWD、DWS、ADS 五层架构。

## 目录结构

```text
gmall-offline-data-warehouse/
├── sql/                 # 五层建表 DDL
│   ├── ods/
│   ├── dim/
│   ├── dwd/
│   ├── dws/
│   └── ads/
└── bin/                 # 数据采集、分层装载、导出和集群运维脚本
```

## 建表顺序

依次执行 `sql/ods`、`sql/dim`、`sql/dwd`、`sql/dws`、`sql/ads` 中的 `01_*_ddl.sql`。

## 调度顺序

每日任务顺序：MySQL/日志数据采集 → ODS → DIM → DWD → DWS → ADS → MySQL 报表导出。

`bin/` 下脚本依赖 Hive、Hadoop、Kafka、MySQL、DataX 等大数据环境；运行前请根据实际集群修改主机名、路径、库名和日期参数。

## 分层概览

| 分层 | 表数量 | 作用 |
| --- | ---: | --- |
| ODS | 31 | 原始业务与日志数据贴源存储 |
| DIM | 9 | 商品、活动、优惠券、日期及用户等维度 |
| DWD | 10 | 交易、流量、互动、用户域明细事实 |
| DWS | 13 | 1 日、n 日、历史至今主题汇总 |
| ADS | 16 | 流量、用户、商品、交易和优惠券应用指标 |
