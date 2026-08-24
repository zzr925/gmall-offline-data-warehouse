# 验证记录

`docs/images/` 中的截图来自测试环境，用来展示组件、目录和报表链路的部分状态。截图不是自动化测试结果，也不替代重新运行时的退出码、Hive 分区和质量检查。

## 截图清单

| 文件 | 能说明什么 | 不能说明什么 |
| --- | --- | --- |
| [01-cluster-components.png](images/01-cluster-components.png) | Hadoop、Hive、Kafka、DolphinScheduler 等组件在测试环境中出现过运行进程 | 不能说明当前环境仍在运行，也不能证明所有服务配置正确 |
| [02-dolphinscheduler-services.png](images/02-dolphinscheduler-services.png) | DolphinScheduler 服务进程状态 | 不能替代工作流实例的成功记录 |
| [03-hdfs-origin-data.png](images/03-hdfs-origin-data.png) | HDFS 中存在业务原始数据目录 | 不能证明每个业务表、每个日期的数据都完整 |
| [04-hdfs-ads-outputs.png](images/04-hdfs-ads-outputs.png) | ADS 目录结构已创建 | 截图中的父目录显示 `0 B`，不能单独证明目录中有有效数据 |
| [05-datax-export-success.png](images/05-datax-export-success.png) | `ads_order_by_province` 的一次 DataX 导出记录显示读取 102 条、错误 0 条并成功结束 | 只覆盖该表的一次导出，不代表 16 张 ADS 表都成功 |
| [06-mysql-report-verification.png](images/06-mysql-report-verification.png) | `gmall_report.ads_order_by_province` 可以查询到 `2022-06-08` 的结果 | 不代表其他日期或其他报表表均已写入 |
| [07-dolphinscheduler-workflow.png](images/07-dolphinscheduler-workflow.png) | 工作流包含 10 个 Shell 节点及其依赖 | 只展示编排定义，不代表某次全链路运行成功 |

## 复核步骤

重新部署时，按以下顺序确认：

1. 运行 `bash bin/bootstrap_schema.sh`，确认 Hive 库和外部表创建成功。
2. 检查目标日期的 HDFS 原始目录及 ODS 分区。
3. 执行对应分层脚本，记录每个阶段的退出码。
4. 运行 `bash bin/verify.sh <dt>`，查看行数、DWD 完整性和 ADS 对账结果。
5. 导出报表后，在 MySQL 中查询目标 ADS 表，并核对 DataX 读写记录数。

## 不提交的材料

- 原始业务数据、Kafka 消息和包含个人信息的运行日志；
- MySQL、Hive、DataX、Maxwell、Flume、Kafka、DolphinScheduler 的账号和密码；
- 含真实地址和凭据的 DataX JSON；
- 只能在特定测试集群中使用的临时路径和截图之外的运行文件。
