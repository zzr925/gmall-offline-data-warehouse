# Gmall Offline Data Warehouse

基于 Hive 构建的电商离线数仓练习项目，按照 ODS、DIM、DWD、DWS、ADS 五层建模，将 MySQL 业务数据和用户行为日志加工为可供报表查询的分析指标。

> 项目代码、任务编排和验证截图均由本仓库维护；运行环境中的账号、原始数据和 DataX JSON 配置不纳入版本控制。

## 项目亮点

- 建立 ODS、DIM、DWD、DWS、ADS 五层 Hive 数仓，共 79 张外部表：31 张 ODS、9 张 DIM、10 张 DWD、13 张 DWS、16 张 ADS。
- 通过 Shell 脚本实现数据采集、分层加工与 ADS 报表导出；脚本支持使用 DataX 将业务数据写入 HDFS，并将 ADS 结果导出至 MySQL 报表库。
- 使用 DolphinScheduler 将链路拆分为 10 个 Shell 节点并配置依赖关系，具体设计见 [工作流说明](docs/dolphinscheduler-workflow.md)。
- 将全量业务数据、增量业务数据和行为日志分开处理，采集边界与验证要求见 [采集设计](docs/ingestion-design.md)。
- 输出渠道流量、用户留存、行为漏斗、省份交易、品牌复购、优惠券使用等 ADS 指标，代表性口径见 [指标字典](docs/metric-dictionary.md)。

## 数据链路

```mermaid
flowchart LR
  mysql["MySQL 业务库"] --> datax_in["DataX 导入"] --> hdfs["HDFS 原始数据"]
  log["用户行为日志"] --> hdfs
  hdfs --> ods["ODS"] --> dim["DIM"]
  ods --> dwd["DWD"] --> dws["DWS"] --> ads["ADS"]
  dim --> dws
  ads --> datax_out["DataX 导出"] --> report["MySQL 报表库"]
```

## 目录结构

```text
gmall-offline-data-warehouse/
├── sql/                         # 五层建表 DDL
│   ├── ods/
│   ├── dim/
│   ├── dwd/
│   ├── dws/
│   └── ads/
├── bin/                         # 数据采集、分层加工、导出脚本
└── docs/
    ├── dolphinscheduler-workflow.md  # 调度 DAG 与节点说明
    ├── ingestion-design.md            # 数据采集设计与边界
    ├── metric-dictionary.md          # 代表性 ADS 指标口径
    ├── evidence.md                   # 运行证据索引
    └── images/                       # 脱敏后的验证截图
```

## 建表与运行顺序

1. 按 `sql/ods`、`sql/dim`、`sql/dwd`、`sql/dws`、`sql/ads` 的顺序执行各层 `01_*_ddl.sql`，确保 Hive 库名与脚本中的 `APP=gmall` 一致。
2. 传入业务日期 `dt` 后，按 `mysql_to_hdfs_full` → `hdfs_to_ods_db` / `hdfs_to_ods_log` → `ods_to_dim` / `ods_to_dwd` → `dwd_to_dws_1d` → `dws_1d_to_dws_td` / `dws_1d_to_dws_nd` → `dws_to_ads` → `hdfs_to_mysql` 的依赖顺序执行。
3. 可通过 DolphinScheduler 统一编排，节点命令与依赖见 [工作流说明](docs/dolphinscheduler-workflow.md)。

`bin/` 中脚本依赖 Hadoop、Hive、DataX、MySQL 等组件。运行前需要在目标环境配置 `HADOOP_HOME`、`HIVE_HOME`、`DATAX_HOME`，并将脚本内的主机、路径、库名和日期参数调整为实际值。

## 验证证据

仓库附带了集群组件、HDFS 原始数据和 ADS 结果、DataX 导出、MySQL 报表查询及 DolphinScheduler 工作流定义的截图。每张图能证明的内容与边界见 [证据索引](docs/evidence.md)。

| 验证点 | 证据 |
| --- | --- |
| HDFS 已存在业务原始数据目录 | [截图](docs/images/03-hdfs-origin-data.png) |
| ADS 表对应的 HDFS 目录结构已创建 | [截图](docs/images/04-hdfs-ads-outputs.png) |
| `ads_order_by_province` 的 DataX 导出成功，102 条记录、0 错误 | [截图](docs/images/05-datax-export-success.png) |
| MySQL 报表侧可查询到 `ads_order_by_province` 的导出结果 | [截图](docs/images/06-mysql-report-verification.png) |
| DolphinScheduler 工作流节点与依赖 | [截图](docs/images/07-dolphinscheduler-workflow.png) |

## 说明

- 本仓库不包含原始业务数据、账号密码、安装包、运行日志和环境私有的 DataX JSON 配置。
- 截图用于展示测试环境中的配置和关键验证结果；完整运行结论仍应以对应日期的任务实例日志、Hive 分区和报表查询结果为准。
- 这是一个学习与实践项目，不将其描述为生产环境项目。
