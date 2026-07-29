# DolphinScheduler 工作流

项目使用 DolphinScheduler 编排离线日批任务，按 10 个 Shell 节点拆分任务边界，并提供 `bin/run_daily.sh` 作为本地串行调试入口。

> 真实工作流定义、服务器地址和租户由部署环境决定。以下内容为可复建的节点清单；历史截图仅用于展示 DAG 结构，不作为可直接导入的生产定义。

## DAG

```mermaid
flowchart LR
  full["01 全量业务数据同步"] --> ods_db["02 业务 ODS 装载"]
  log["03 日志 ODS 装载"] --> dwd["05 DWD 加工"]
  ods_db --> dim["04 DIM 加工"]
  ods_db --> dwd
  dim --> dws_1d["06 DWS 1 日汇总"]
  dwd --> dws_1d
  dws_1d --> dws_td["07 DWS 至今汇总"]
  dws_1d --> dws_nd["08 DWS N 日汇总"]
  dws_td --> ads["09 ADS 加工"]
  dws_nd --> ads
  ads --> export["10 ADS 导出 MySQL"]
```

## 节点清单

在 DolphinScheduler 项目参数中定义 `dt=2022-06-08`，并将 `${PROJECT_HOME}` 替换为资源中心中本项目的实际路径。

| 节点 | Shell 命令 | 上游 | 输出 |
| --- | --- | --- | --- |
| 01 全量业务数据同步 | `bash ${PROJECT_HOME}/bin/mysql_to_hdfs_full.sh all ${dt}` | 无 | HDFS 全量业务目录 |
| 02 业务 ODS 装载 | `bash ${PROJECT_HOME}/bin/hdfs_to_ods_db.sh all ${dt}` | 01 | ODS 业务表 |
| 03 日志 ODS 装载 | `bash ${PROJECT_HOME}/bin/hdfs_to_ods_log.sh ${dt}` | 无 | `ods_log_inc` |
| 04 DIM 加工 | `bash ${PROJECT_HOME}/bin/ods_to_dim.sh all ${dt}` | 02 | DIM 表 |
| 05 DWD 加工 | `bash ${PROJECT_HOME}/bin/ods_to_dwd.sh all ${dt}` | 02、03 | DWD 表 |
| 06 DWS 1 日汇总 | `bash ${PROJECT_HOME}/bin/dwd_to_dws_1d.sh all ${dt}` | 04、05 | DWS 1 日表 |
| 07 DWS 至今汇总 | `bash ${PROJECT_HOME}/bin/dws_1d_to_dws_td.sh all ${dt}` | 06 | DWS TD 表 |
| 08 DWS N 日汇总 | `bash ${PROJECT_HOME}/bin/dws_1d_to_dws_nd.sh all ${dt}` | 06 | DWS ND 表 |
| 09 ADS 加工 | `bash ${PROJECT_HOME}/bin/dws_to_ads.sh all ${dt}` | 07、08 | ADS 表 |
| 10 ADS 导出 MySQL | `bash ${PROJECT_HOME}/bin/hdfs_to_mysql.sh all` | 09 | `gmall_report` |

## 调度前检查

1. 将 `conf/project.env` 与真实 DataX JSON 放入每个 Worker 可访问的位置，或通过资源中心分发。
2. 确保 Shell 节点能够找到 Hadoop、Hive、Python 和 DataX 命令。
3. Maxwell/Flume 是常驻采集任务，不应被每日批处理反复启动；调度前确认目标日期的增量和日志目录已落盘。
4. 为节点设置失败重试、超时和告警策略；核心脚本采用严格失败处理，非零退出码可被调度器正确识别。
5. 在节点 10 后追加 `bash ${PROJECT_HOME}/bin/verify.sh ${dt}`，或将其作为独立验收节点。

## 历史证据

附带的工作流截图仅用于展示节点依赖关系，见[验证记录](evidence.md)。可运行性应以任务实例退出码、Hive 分区、质量检查输出和 DataX 导出记录为准。
