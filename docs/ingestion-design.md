# 数据采集设计

本项目把采集和离线加工分开：采集组件负责把数据落到 HDFS，数仓脚本负责装载 ODS 和执行后续 SQL。仓库没有提交 Kafka、Flume、Maxwell 的完整部署配置，因此这里只说明脚本能直接确认的边界。

## 1. 三类输入

| 输入 | 进入方式 | HDFS 目录 | ODS 表 |
| --- | --- | --- | --- |
| MySQL 全量业务表 | DataX | `${HDFS_ORIGIN_ROOT}/db/<table>_full/<dt>` | `ods_*_full` |
| MySQL 增量业务表 | Maxwell -> Kafka -> Flume | `${HDFS_ORIGIN_ROOT}/db/<table>_inc/<dt>` | `ods_*_inc` |
| 用户行为日志 | Flume -> Kafka -> Flume | `${HDFS_ORIGIN_ROOT}/log/topic_log/<dt>` | `ods_log_inc` |

```mermaid
flowchart LR
  mysql["MySQL"] --> full["DataX 全量"] --> db["HDFS 业务目录"]
  mysql --> maxwell["Maxwell"] --> kafka["Kafka"] --> db
  app["行为日志"] --> flume1["Flume"] --> kafka
  kafka --> flume2["Flume"] --> log["HDFS 日志目录"]
  db --> ods["ODS 业务表"]
  log --> odslog["ods_log_inc"]
```

## 2. 全量业务表

入口脚本为 [`bin/mysql_to_hdfs_full.sh`](../bin/mysql_to_hdfs_full.sh)。`all` 会处理 17 张全量表，单表参数可以只导入一张表：

```bash
bash bin/mysql_to_hdfs_full.sh sku_info 2022-06-09
```

脚本执行前会删除并重新创建目标日期目录，且会拒绝删除 `HDFS_ORIGIN_ROOT` 之外的路径。每张表都必须有对应的 DataX 作业：

```text
${DATAX_IMPORT_DIR}/${GMALL_SOURCE_DB}.sku_info.json
```

DataX 成功后，`bin/hdfs_to_ods_db.sh` 执行 Hive `LOAD DATA INPATH ... OVERWRITE`。业务原始目录不存在时，该脚本会打印跳过信息并继续处理其他表，所以日跑完成后仍要检查分区行数。

## 3. 增量业务表

[`bin/mysql_to_kafka_inc_init.sh`](../bin/mysql_to_kafka_inc_init.sh) 使用 `maxwell-bootstrap` 初始化 13 张增量表：购物车、评论、优惠券、收藏、订单、退款、支付和用户等。它只负责向 Maxwell 发起初始化，不负责 Kafka Topic、Flume Agent 或 HDFS 消费配置。

[`bin/mxw.sh`](../bin/mxw.sh) 提供 Maxwell 的 `start`、`stop`、`restart` 管理命令。常驻采集完成后，离线日跑从以下目录读取增量数据：

```text
${HDFS_ORIGIN_ROOT}/db/<table>_inc/<dt>
```

增量目录的命名必须与 ODS 表名去掉 `ods_` 后的部分一致，例如 `ods_order_info_inc` 对应 `db/order_info_inc/<dt>`。

## 4. 行为日志

[`bin/hdfs_to_ods_log.sh`](../bin/hdfs_to_ods_log.sh) 将 JSON 日志装载到 `ods_log_inc`：

```bash
bash bin/hdfs_to_ods_log.sh 2022-06-09
```

脚本使用 `LOAD DATA INPATH` 写入 `dt=2022-06-09` 分区。它不会在 Hive 调用前检查目录是否存在，路径缺失时由 Hive 返回错误。因此日志采集完成是运行 DWD 流量 SQL 的前置条件。

## 5. 采集与加工的边界

- 采集组件负责连接 MySQL、Kafka 和 HDFS；本仓库只保留 Maxwell 管理入口和离线装载入口。
- `run_daily.sh` 不会启动或停止常驻进程，也不会补造缺失的增量消息。
- DataX 导入模板只展示作业结构，字段列、连接地址和凭据需要按真实业务表补全。
- 采集链路的完成情况应以 HDFS 目录、Hive 分区和 DataX/Flume 日志为准，不能只以脚本启动成功判断。

## 6. 运行前检查

```bash
hadoop fs -ls ${HDFS_ORIGIN_ROOT}/db/sku_info_full/2022-06-09
hadoop fs -ls ${HDFS_ORIGIN_ROOT}/db/order_info_inc/2022-06-09
hadoop fs -ls ${HDFS_ORIGIN_ROOT}/log/topic_log/2022-06-09
```

确认输入目录后，再执行 ODS 装载和分层加工。需要回溯时，优先补齐缺失日期的 HDFS 数据，再重新执行对应日期的 ODS、DWD、DWS 和 ADS。
