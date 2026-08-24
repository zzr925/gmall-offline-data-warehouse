# 运行指南

本文只说明本项目脚本的运行顺序和输入要求，不负责安装 Hadoop、Hive、DataX、Maxwell、Flume 或 Kafka。

## 1. 运行前准备

建议使用 Linux 环境，并确保执行账号能够访问以下组件：

- Hadoop HDFS；
- Hive CLI；
- DataX 及其 Python 运行环境；
- MySQL 业务库和报表库；
- 需要增量采集时，还要准备 Maxwell、Kafka 和 Flume。

版本以实际集群兼容性为准。项目脚本默认使用 `hive`、`hadoop`、`python` 命令，也可以在 `conf/project.env` 中改成绝对路径。

在处理某个日期前，先确认：

1. `conf/project.env` 已从模板复制，并填写了 HDFS、DataX 和库名配置。
2. 全量表对应的 DataX 作业已放到 `DATAX_IMPORT_DIR`。
3. 增量业务目录已经落盘：`${HDFS_ORIGIN_ROOT}/db/<table>_inc/<dt>`。
4. 行为日志目录已经落盘：`${HDFS_ORIGIN_ROOT}/log/topic_log/<dt>`。
5. ADS 导出作业已经放到 `DATAX_EXPORT_DIR`。

其中第 3、4 项由常驻采集链路完成，日批脚本不会启动或检查 Maxwell、Kafka、Flume 进程。

## 2. 配置和建表

```bash
cp conf/project.env.example conf/project.env
# 编辑 conf/project.env
bash bin/bootstrap_schema.sh
```

`bootstrap_schema.sh` 依次执行 `sql/00_database.sql` 以及五层 DDL。DDL 使用外部表，表数据位于 DDL 中声明的 HDFS 路径。脚本包含 `DROP TABLE IF EXISTS`，重建前要确认不会影响需要保留的数据目录。

## 3. 首次初始化

选一个全量数据、增量数据和日志都已准备好的业务日期：

```bash
bash bin/run_initial_load.sh 2022-06-08
```

脚本顺序如下：

1. 建库建表；
2. 用 DataX 将 17 张全量业务表写入 HDFS；
3. 将业务原始目录装载到 ODS；
4. 将行为日志装载到 `ods_log_inc`；
5. 执行 DIM、DWD 初始化 SQL；
6. 执行 DWS 1 日、历史至今、N 日汇总；
7. 执行 ADS SQL；
8. 用 DataX 导出 ADS 到 MySQL 报表库；
9. 执行 `sql/checks` 下的检查 SQL。

任一步骤返回非零退出码，脚本都会停止。修复输入或配置后，从失败阶段重新执行即可；分区 SQL 使用 `insert overwrite`，重复执行前应确认这符合补数预期。

## 4. 日常处理

```bash
bash bin/run_daily.sh 2022-06-09
```

不传日期时，脚本通过系统 `date` 命令处理前一天。日常顺序为：

```text
全量维表导入
  -> ODS 业务装载、日志装载
  -> DIM
  -> DWD
  -> DWS 1 日
  -> DWS 历史至今、N 日
  -> ADS
  -> MySQL 导出
  -> 质量检查
```

`run_daily.sh` 每天都会刷新全量维表；增量业务数据和日志由前置采集链路提供。

## 5. 补数

```bash
bash bin/run_backfill.sh 2022-06-01 2022-06-07
```

日期范围包含开始日和结束日。补数脚本逐日执行 `run_daily.sh`，但通过 `GMALL_SKIP_EXPORT=1` 暂不导出 MySQL；所有日期处理完成后，再统一导出 ADS 并对结束日期执行质量检查。

补数前应确认每一天的原始业务目录和日志目录都存在。缺失的全量或增量业务目录会在 ODS 业务装载阶段被跳过，日志目录缺失则会使 Hive 装载失败。

## 6. 单阶段运行

```bash
# 执行单张 DWD 表
bash bin/ods_to_dwd.sh dwd_trade_order_detail_inc 2022-06-09

# 执行全部 DWS 1 日 SQL
bash bin/dwd_to_dws_1d.sh all 2022-06-09

# 执行单张 ADS 表
bash bin/dws_to_ads.sh ads_order_by_province 2022-06-09

# 只执行检查 SQL
bash bin/verify.sh 2022-06-09
```

各封装脚本的第一个参数是任务名，传入 `all` 时按文件名排序执行该目录下的全部 SQL。`run_sql.sh` 也可以直接使用：

```bash
bash bin/run_sql.sh dws daily_1d dws_trade_user_order_1d 2022-06-09
```

## 7. 排障顺序

1. 查看失败脚本最后一条 `[Stage]` 或 `[Hive]` 日志，并记录退出码。
2. 检查输入 HDFS 目录、目标 Hive 分区和当前 `dt` 是否一致。
3. 检查 DataX 作业文件名是否符合 `project.env` 中的目录和命名约定。
4. 单独重跑失败表，再执行下游层和 `verify.sh`。
5. 导出异常时，核对 ADS HDFS 目录是否存在空文件，以及 DataX 的读写记录数。

质量检查 SQL 只查询并输出结果，不自动修复数据。检查结果为 0 还是非 0，需要结合业务日期和上游数据情况判断。
