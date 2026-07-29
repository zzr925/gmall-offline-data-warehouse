# Gmall Offline Data Warehouse

基于 Hive 构建的电商离线数据仓库个人开发项目。项目以 MySQL 业务数据和用户行为日志为输入，使用 ODS、DIM、DWD、DWS、ADS 五层模型完成采集、分层加工、指标产出与 MySQL 报表导出。

> 项目用于展示离线数仓的建模、加工、调度与验证实践，不宣称为生产系统。仓库不包含业务原始数据、环境账号密码、安装包或真实 DataX/Flume/Maxwell 配置。

## 项目概述

项目实现离线数仓主链路，并将 Hive SQL 从 Shell 脚本中拆分为独立文件，补充配置模板、运行入口、数据质量校验和项目文档，以清晰呈现分层建模、调度依赖和指标口径。

## 项目能力

- 建立 79 张 Hive 外部表：ODS 31 张、DIM 9 张、DWD 10 张、DWS 13 张、ADS 16 张。
- 将 65 个 Hive DML 任务按初始化、日常任务、主题域和目标表拆分；Shell 仅负责日期参数、任务选择和调度调用。
- 覆盖全量业务数据导入、增量业务数据落盘、日志装载、分层加工、ADS 导出和补数流程。
- 提供核心表行数、DWD 主键/金额完整性、DWS 与 ADS 省份交易金额对账三类检查 SQL。
- 提供 DolphinScheduler 的 10 节点 Shell DAG 复建清单，以及 DataX 脱敏配置模板。

## 数据链路

```mermaid
flowchart LR
  mysql["MySQL 业务库"] --> full["DataX 全量同步"] --> hdfs_db["HDFS 原始业务数据"]
  mysql --> maxwell["Maxwell 增量采集"] --> kafka["Kafka"] --> flume_db["Flume"] --> hdfs_db
  app_log["用户行为日志"] --> flume_log["Flume"] --> kafka --> flume_log_hdfs["Flume"] --> hdfs_log["HDFS 日志"]
  hdfs_db --> ods["ODS"]
  hdfs_log --> ods
  ods --> dim["DIM"]
  ods --> dwd["DWD"]
  dim --> dws["DWS"]
  dwd --> dws
  dws --> ads["ADS"] --> datax_out["DataX"] --> report["MySQL 报表库"]
```

## 目录结构

```text
gmall-offline-data-warehouse/
├── bin/                         # 参数校验、数据同步、任务编排与质量核验
│   ├── bootstrap_schema.sh       # 创建 gmall 库及五层表
│   ├── run_initial_load.sh       # 初始化链路
│   ├── run_daily.sh              # 日常链路
│   ├── run_backfill.sh           # 日期范围补数
│   └── verify.sh                 # Hive 数据质量检查
├── conf/
│   ├── project.env.example       # 脱敏环境变量模板
│   └── datax/                    # DataX 作业模板，不含真实凭据
├── sql/
│   ├── 00_database.sql           # Hive 数据库初始化
│   ├── ods|dim|dwd|dws|ads/      # DDL 与独立 DML 任务
│   └── checks/                   # 行数、完整性与对账检查
└── docs/                         # 架构、配置、运行、调度、指标与证据说明
```

## 快速开始

完整步骤见[运行指南](docs/execution-guide.md)。以下命令适用于已安装并配置 Hadoop、Hive、DataX，且增量采集与行为日志已落盘到对应 HDFS 目录的环境。

```bash
# 1. 创建环境私有配置，不要提交该文件
cp conf/project.env.example conf/project.env

# 2. 首次建库建表
bash bin/bootstrap_schema.sh

# 3. 首次初始化某个业务日期
bash bin/run_initial_load.sh 2022-06-08

# 4. 日常任务。未传日期时默认处理前一天
bash bin/run_daily.sh 2022-06-09

# 5. 日期范围补数，导出仅在全部日期处理完成后执行一次
bash bin/run_backfill.sh 2022-06-01 2022-06-07
```

## SQL 组织与执行

每个 DML 文件均使用 Hive 变量 `app` 和 `dt`，例如：

```bash
bash bin/run_sql.sh dwd daily dwd_trade_order_detail_inc 2022-06-09
```

等价的 SQL 位于 `sql/dwd/daily/dwd_trade_order_detail_inc.sql`。全量执行某一层时使用 `all`，如：

```bash
bash bin/ods_to_dwd.sh all 2022-06-09
```

## 文档导航

- [运行指南](docs/execution-guide.md)：前置条件、初始化、日跑和补数步骤。
- [配置指南](docs/configuration.md)：环境变量与 DataX 模板填充方式。
- [数据血缘](docs/data-lineage.md)：五层模型和主题域流向。
- [DolphinScheduler 工作流](docs/dolphinscheduler-workflow.md)：节点依赖和 Shell 命令。
- [ADS 指标字典](docs/metric-dictionary.md)：16 个报表指标口径。
- [表目录](docs/table-catalog.md)：79 张表的分层清单。
- [采集设计](docs/ingestion-design.md) 与 [验证记录](docs/evidence.md)：链路边界和运行证据说明。

## 边界与安全

- `conf/project.env` 和真实 DataX JSON 已在 Git 中排除，仅提交 `*.example` 模板。
- MySQL、Hive、DataX、Maxwell、Flume、Kafka 和 DolphinScheduler 地址由部署环境决定，不应直接照搬示例主机名。
- `run_daily.sh` 假定 Maxwell/Flume 已持续将增量业务数据和用户日志写入 HDFS，不替代常驻采集进程。
- 外部表 DDL 使用固定 HDFS 位置；重建表前应确认目标路径是否需要保留，避免误删已有数据。
