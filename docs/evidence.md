# 项目证据索引

本目录中的截图用于帮助代码审阅者快速定位项目的部署、数据落盘和结果验证证据。截图反映的是测试环境在采集时的状态，不替代可复现的任务日志或数据质量校验。

| 文件 | 可验证内容 | 关联代码或文档 | 说明 |
| --- | --- | --- | --- |
| [01-cluster-components.png](images/01-cluster-components.png) | Hadoop、Hive、Kafka、DolphinScheduler 等组件进程状态 | `bin/` | 说明项目依赖组件已在测试集群中部署。 |
| [02-dolphinscheduler-services.png](images/02-dolphinscheduler-services.png) | DolphinScheduler 服务进程状态 | [工作流说明](dolphinscheduler-workflow.md) | 说明调度服务已启动。 |
| [03-hdfs-origin-data.png](images/03-hdfs-origin-data.png) | HDFS 中的业务原始数据目录 | `bin/mysql_to_hdfs_full.sh`、`bin/hdfs_to_ods_db.sh` | 作为 MySQL 业务数据进入 ODS 前的落盘证据。 |
| [04-hdfs-ads-outputs.png](images/04-hdfs-ads-outputs.png) | HDFS 中的 ADS 表目录结构 | `bin/dws_to_ads.sh` | 父目录页面中的目录大小为 `0 B`，因此该图只证明目录结构已创建，不单独证明文件内有数据。 |
| [05-datax-export-success.png](images/05-datax-export-success.png) | `ads_order_by_province` 的 DataX 导出任务成功记录 | `bin/hdfs_to_mysql.sh` | 日志显示从 HDFS 读取 102 条记录、0 条错误，且任务完成成功。 |
| [06-mysql-report-verification.png](images/06-mysql-report-verification.png) | `ads_order_by_province` 的 MySQL 报表表查询结果 | `bin/hdfs_to_mysql.sh` | `gmall_report` 中存在该表，截图展示了 `2022-06-08` 的 10 条查询结果。 |
| [07-dolphinscheduler-workflow.png](images/07-dolphinscheduler-workflow.png) | 10 个 Shell 节点及 DAG 依赖 | [工作流说明](dolphinscheduler-workflow.md) | 展示任务编排定义，不等同于某次全链路全绿运行。 |

## 建议的复核顺序

1. 阅读 [工作流说明](dolphinscheduler-workflow.md)，确认节点顺序与脚本一致。
2. 查看 HDFS 原始数据和 ADS 目录截图，确认输入路径与 ADS 目录结构存在。
3. 查看 DataX 与 MySQL 截图，确认 `ads_order_by_province` 的报表导出链路有关键结果证据。
4. 如需复现，按 README 的建表和运行顺序在具备相应组件的环境中执行，并以任务退出码、Hive 分区和 MySQL 查询结果为最终判定依据。

## 不纳入仓库的材料

- 原始数据和包含个人信息的 Kafka 消息或运行日志。
- MySQL、Hive、DataX、DolphinScheduler 的账号密码及连接凭据。
- DataX 运行时 JSON：其中通常包含环境地址和数据库连接信息，当前保留在部署环境中。
