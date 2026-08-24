# GMall 离线数仓

这是一个基于 Hive 的电商离线数仓项目。项目把 MySQL 业务库和用户行为日志加工成分层数据，并将 ADS 层结果导出到 MySQL 报表库。

仓库重点放在三件事上：

- 用 ODS、DIM、DWD、DWS、ADS 组织表和 SQL；
- 用 Shell 脚本统一处理日期、任务选择和执行顺序；
- 用配置模板、质量检查 SQL 和运行文档说明部署边界。

项目不是完整的集群安装包。Hadoop、Hive、Kafka、Flume、Maxwell、DataX 和 DolphinScheduler 需要提前部署，真实连接信息和 DataX 作业也由部署环境提供。

## 处理链路

```mermaid
flowchart LR
  mysql["MySQL 业务库"] -->|DataX 全量| origin_db["HDFS 原始业务目录"]
  mysql -->|Maxwell 增量| kafka["Kafka"]
  kafka -->|Flume| origin_db
  log["用户行为日志"] -->|Flume| kafka
  kafka -->|Flume| origin_log["HDFS 日志目录"]
  origin_db --> ods["ODS"]
  origin_log --> ods
  ods --> dim["DIM"]
  ods --> dwd["DWD"]
  dim --> dws["DWS"]
  dwd --> dws
  dws --> ads["ADS"]
  ads -->|DataX| report["MySQL 报表库"]
```

### 分层职责

| 层 | 作用 | 示例 |
| --- | --- | --- |
| ODS | 按日期接收业务原始数据和 JSON 日志 | `ods_order_info_inc`、`ods_log_inc` |
| DIM | 形成商品、地区、活动、优惠券和用户等维度 | `dim_sku_full`、`dim_user_zip` |
| DWD | 清洗并拆分交易、流量、用户、互动明细 | `dwd_trade_order_detail_inc` |
| DWS | 按用户、商品、省份、会话等粒度汇总 | `dws_trade_user_order_1d` |
| ADS | 产出报表和分析使用的指标结果 | `ads_order_by_province` |

当前 DDL 共定义 79 张外部表：ODS 31 张、DIM 9 张、DWD 10 张、DWS 13 张、ADS 16 张。SQL 目录包含 74 个文件，其中 6 个用于建库或建表，其余为分层加工和质量检查 SQL。

## 目录

```text
bin/
├── bootstrap_schema.sh       建库、建表
├── run_initial_load.sh       首次初始化
├── run_daily.sh              单日处理
├── run_backfill.sh           日期范围补数
├── run_sql.sh                执行指定层的 SQL
├── hdfs_to_mysql.sh          ADS 导出到 MySQL
└── verify.sh                 质量检查
conf/
├── project.env.example       环境变量模板
└── datax/                    DataX 脱敏模板
sql/
├── 00_database.sql           Hive 数据库初始化
├── ods/ dim/ dwd/ dws/ ads/  各层 DDL 和 DML
└── checks/                   行数、完整性、对账检查
docs/                         配置、运行、血缘、指标和证据说明
```

## 快速运行

以下命令应在已经安装 Hadoop、Hive、DataX 的 Linux 环境执行。运行前必须准备好增量业务数据和行为日志对应的 HDFS 目录。

```bash
cp conf/project.env.example conf/project.env
# 按部署环境修改 conf/project.env

bash bin/bootstrap_schema.sh
bash bin/run_initial_load.sh 2022-06-08

# 日常处理；不传日期时默认处理前一天
bash bin/run_daily.sh 2022-06-09

# 补数；所有日期完成后才统一导出报表库
bash bin/run_backfill.sh 2022-06-01 2022-06-07
```

首次运行和日常运行的前置条件、目录约定及失败处理见[运行指南](docs/execution-guide.md)。

## 常用入口

```bash
# 执行一张 DWD SQL
bash bin/run_sql.sh dwd daily dwd_trade_order_detail_inc 2022-06-09

# 执行 ADS 层全部 SQL
bash bin/dws_to_ads.sh all 2022-06-09

# 只做 Hive 质量检查
bash bin/verify.sh 2022-06-09

# 补数期间跳过 MySQL 导出
GMALL_SKIP_EXPORT=1 bash bin/run_daily.sh 2022-06-09
```

所有 DML 都通过 `--hivevar app` 和 `--hivevar dt` 接收库名、业务日期。单个 SQL 文件的路径和脚本参数保持一致，例如 `sql/dwd/daily/dwd_trade_order_detail_inc.sql`。

## 文档

- [运行指南](docs/execution-guide.md)：首次初始化、日跑、补数和排障。
- [配置指南](docs/configuration.md)：环境变量、HDFS 路径和 DataX 模板。
- [数据采集设计](docs/ingestion-design.md)：全量、增量和日志的边界。
- [数据血缘](docs/data-lineage.md)：五层模型及主题流向。
- [DolphinScheduler 工作流](docs/dolphinscheduler-workflow.md)：10 个 Shell 节点的依赖关系。
- [ADS 指标字典](docs/metric-dictionary.md)：报表表的粒度和指标口径。
- [Hive 表目录](docs/table-catalog.md)：79 张表的分层清单。
- [验证记录](docs/evidence.md)：截图能证明什么，不能证明什么。

## 配置与数据安全

- `conf/project.env` 已被忽略，真实 DataX JSON 不应提交到仓库。
- 账号、密码、JDBC 地址、NameNode 地址和部署主机名必须使用部署环境的值，不要直接照搬模板示例。
- `run_daily.sh` 不会启动 Maxwell 或 Flume，只处理已经落盘的数据。
- DDL 使用外部表。重建表前先确认 HDFS 位置，避免误删已有数据。

## 许可证

项目采用 [MIT License](LICENSE)。
