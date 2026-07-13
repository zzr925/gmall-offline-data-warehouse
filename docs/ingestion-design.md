# 数据采集设计

本文将项目中的采集脚本与数据仓库装载逻辑串联起来，说明全量业务数据、增量业务数据和用户行为日志的处理边界。环境中的 DataX、Maxwell 和 Flume 配置文件不在仓库中，因此本文只描述代码可追溯的行为，不将未保留的配置写成既成事实。

## 链路划分

```mermaid
flowchart LR
  mysql["MySQL 业务库"] --> full["DataX 全量同步"] --> hdfs_db["HDFS /origin_data/gmall/db"]
  mysql --> maxwell["Maxwell 增量采集"] --> kafka["Kafka"] --> flume_db["Flume"] --> hdfs_db
  app_log["用户行为日志"] --> flume_log["Flume"] --> kafka --> flume_log_hdfs["Flume"] --> hdfs_log["HDFS /origin_data/gmall/log/topic_log"]
  hdfs_db --> ods_db["ODS 业务表"]
  hdfs_log --> ods_log["ods_log_inc"]
```

`mysql_to_hdfs_full.sh`、`hdfs_to_ods_db.sh`、`hdfs_to_ods_log.sh` 是离线工作流中直接使用的脚本。`mysql_to_kafka_inc_init.sh` 和 `mxw.sh` 提供增量采集初始化与 Maxwell 进程管理；Kafka/Flume 的具体配置属于部署环境文件，未在本仓库提交。

## 全量业务数据

入口脚本：[mysql_to_hdfs_full.sh](../bin/mysql_to_hdfs_full.sh)

- 按表调用 DataX 导入任务，使用 `all` 参数时依次执行商品、活动、地区、SKU 等 17 张全量表的导入。
- DataX 任务通过 `targetdir` 参数写入以业务日期分区的路径，例如 `/origin_data/gmall/db/sku_info_full/${dt}`。
- 脚本只引用部署环境中的 `/opt/module/datax/job/import/*.json`，因此 JSON 的字段映射、连接信息和写入模式不应凭空补入仓库。

对应的 ODS 装载脚本：[hdfs_to_ods_db.sh](../bin/hdfs_to_ods_db.sh)

- 针对每张 ODS 表先执行 `hadoop fs -test -e`，只有原始目录存在时才拼接 `LOAD DATA INPATH ... OVERWRITE` 语句。
- `all` 同时覆盖全量表和增量表的 ODS 装载；缺失目录会被跳过，因此补数或排障时应额外检查各个源路径和 Hive 分区数量。

## 增量业务数据

入口脚本：[mysql_to_kafka_inc_init.sh](../bin/mysql_to_kafka_inc_init.sh)

- 脚本使用 `maxwell-bootstrap` 对 `cart_info`、订单、支付、退款、用户等 13 张增量表执行初始化。
- [mxw.sh](../bin/mxw.sh) 提供 Maxwell 的 `start`、`stop`、`restart` 管理入口，读取部署环境中的 `config.properties`。
- 增量消息进入 Kafka、再由 Flume 落盘到 HDFS 的具体 Topic、消费组和落盘配置不在仓库中，不能据此声称所有增量链路已完成端到端验证。

## 用户行为日志

入口脚本：[hdfs_to_ods_log.sh](../bin/hdfs_to_ods_log.sh)

- 脚本以日期参数加载 `/origin_data/gmall/log/topic_log/${dt}` 到 `ods_log_inc` 的 `dt=${dt}` 分区。
- DWD 层的 `dwd_traffic_page_view_inc` 等流量明细表以 `ods_log_inc` 为上游，用于后续渠道、页面路径和用户行为漏斗指标。
- 该脚本在执行 Hive `LOAD DATA` 前不检查 HDFS 日志目录；若路径不存在，Hive 会失败。因此调度前应先确认对应日期的日志已落盘。

## 运行前检查

| 检查项 | 建议方式 | 目的 |
| --- | --- | --- |
| Hive 库名 | 所有 DDL 与分层脚本统一使用 `gmall` | 避免 ODS 写入其他库，导致 DWD 查询不到表。 |
| 业务日期 | 为所有节点传入同一个 `dt` | 确保原始目录、ODS 分区和下游统计日期一致。 |
| HDFS 原始路径 | 检查 `/origin_data/gmall/db` 和 `/origin_data/gmall/log/topic_log/${dt}` | 避免 ODS 装载跳过数据或日志任务因路径缺失失败。 |
| DataX 结果 | 核对读写记录数和错误记录数 | 确认源端到 HDFS、HDFS 到 MySQL 的数据量可追踪。 |
| Hive/报表结果 | 检查核心表分区和 MySQL 报表查询 | 验证数据已能被下游读取。 |

## 相关证据

- [HDFS 原始业务数据目录](images/03-hdfs-origin-data.png)
- [`ads_order_by_province` DataX 导出成功记录](images/05-datax-export-success.png)
- [`ads_order_by_province` MySQL 报表查询结果](images/06-mysql-report-verification.png)
- [完整证据边界说明](evidence.md)
