# 运行指南

本文档说明项目的前置条件、初始化、日常处理和补数流程，适用于具备相应大数据组件的部署环境，不作为生产环境的一键部署手册。

## 1. 前置条件

推荐组件组合为：JDK 8、Hadoop 3.3.x、Hive 3.1.x、MySQL 8.0.x、Kafka 3.3.x、Flume 1.10.x、Maxwell 1.29.x、DataX 和 DolphinScheduler 2.0.5。实际版本应以集群兼容性为准。

处理某个 `dt` 前应确认：

1. `conf/project.env` 已从模板创建，并配置了本机的命令、HDFS 根路径和 DataX 作业目录。
2. MySQL 全量表可由 DataX 作业读取；对应的 DataX JSON 必须存在于 `DATAX_IMPORT_DIR`。
3. Maxwell 与 Flume 已将增量业务数据写入 `${HDFS_ORIGIN_ROOT}/db/*_inc/${dt}`。
4. 行为日志已写入 `${HDFS_ORIGIN_ROOT}/log/topic_log/${dt}`。
5. ADS 导出前，16 个报表 DataX JSON 已存在于 `DATAX_EXPORT_DIR`。

## 2. 首次部署

```bash
cp conf/project.env.example conf/project.env
bash bin/bootstrap_schema.sh
```

`bootstrap_schema.sh` 会按 `conf/project.env` 中设置的库名执行 ODS、DIM、DWD、DWS、ADS DDL。所有 DDL 都是外部表，建表操作不会自动删除现有 HDFS 目录。

## 3. 初始化

首次装载需要选定一个已准备好完整数据的业务日期：

```bash
bash bin/run_initial_load.sh 2022-06-08
```

该入口依次执行建表、全量 DataX 导入、ODS 装载、日志装载、DIM/DWD 初始化、DWS 汇总、ADS 加工、DataX 导出和质量检查。若增量数据或日志目录尚未准备好，应先完成常驻采集配置，再运行该命令。

## 4. 日常任务

```bash
bash bin/run_daily.sh 2022-06-09
```

日常处理顺序为：全量维表导入 -> ODS 业务/日志装载 -> DIM -> DWD -> DWS 1 日 -> DWS 至今/N 日 -> ADS -> MySQL 导出 -> 质量检查。核心数据脚本启用 `set -euo pipefail`，DataX 或 Hive 任一步骤失败都会使任务失败。

若需要先处理多个日期、最后统一导出 MySQL：

```bash
bash bin/run_backfill.sh 2022-06-01 2022-06-07
```

## 5. 单任务与排障

```bash
# 单独跑一张 DWD 表
bash bin/ods_to_dwd.sh dwd_trade_order_detail_inc 2022-06-09

# 全量跑 ADS SQL，但不导出报表库
GMALL_SKIP_EXPORT=1 bash bin/run_daily.sh 2022-06-09

# 只执行质量检查
bash bin/verify.sh 2022-06-09
```

排障顺序：先查看任务退出码，再检查输入 HDFS 目录和 Hive 分区，最后核对 DataX 读写记录数。`verify.sh` 仅输出检查结果，不会擅自修改或删除数据。
