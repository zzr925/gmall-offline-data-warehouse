# DolphinScheduler 工作流

项目没有提交 DolphinScheduler 的 JSON 或资源中心定义，仓库提供的是一份可按现有 Shell 入口复建的节点清单。实际项目中的 Worker、租户、资源文件和告警策略由部署环境配置。

## 1. DAG 关系

```mermaid
flowchart LR
  n01["01 全量业务同步"] --> n02["02 ODS 业务装载"]
  n02 --> n04["04 DIM 加工"]
  n02 --> n05["05 DWD 加工"]
  n03["03 日志 ODS 装载"] --> n05
  n04 --> n06["06 DWS 1 日"]
  n05 --> n06
  n06 --> n07["07 DWS 历史至今"]
  n06 --> n08["08 DWS N 日"]
  n07 --> n09["09 ADS 加工"]
  n08 --> n09
  n09 --> n10["10 导出 MySQL"]
```

日志装载节点 03 可以与业务 ODS 装载节点 02 并行；DWD 节点必须同时等待 02 和 03。若调度平台要求严格串行，也可以将 03 放在 02 之后，不影响脚本本身。

## 2. 节点清单

在 DolphinScheduler 参数中设置 `dt=2022-06-08`，并把 `${PROJECT_HOME}` 换成 Worker 可访问的项目目录。

| 节点 | Shell 命令 | 依赖 | 主要输出 |
| --- | --- | --- | --- |
| 01 全量业务同步 | `bash ${PROJECT_HOME}/bin/mysql_to_hdfs_full.sh all ${dt}` | 无 | HDFS 全量目录 |
| 02 ODS 业务装载 | `bash ${PROJECT_HOME}/bin/hdfs_to_ods_db.sh all ${dt}` | 01 | ODS 业务分区 |
| 03 日志 ODS 装载 | `bash ${PROJECT_HOME}/bin/hdfs_to_ods_log.sh ${dt}` | 无 | `ods_log_inc` 分区 |
| 04 DIM 加工 | `bash ${PROJECT_HOME}/bin/ods_to_dim.sh all ${dt}` | 02 | DIM 表 |
| 05 DWD 加工 | `bash ${PROJECT_HOME}/bin/ods_to_dwd.sh all ${dt}` | 02、03 | DWD 表 |
| 06 DWS 1 日汇总 | `bash ${PROJECT_HOME}/bin/dwd_to_dws_1d.sh all ${dt}` | 04、05 | DWS 1 日表 |
| 07 DWS 历史至今 | `bash ${PROJECT_HOME}/bin/dws_1d_to_dws_td.sh all ${dt}` | 06 | DWS TD 表 |
| 08 DWS N 日汇总 | `bash ${PROJECT_HOME}/bin/dws_1d_to_dws_nd.sh all ${dt}` | 06 | DWS ND 表 |
| 09 ADS 加工 | `bash ${PROJECT_HOME}/bin/dws_to_ads.sh all ${dt}` | 07、08 | ADS 表 |
| 10 导出 MySQL | `bash ${PROJECT_HOME}/bin/hdfs_to_mysql.sh all` | 09 | `REPORT_DATABASE` 中的报表表 |

节点 10 没有日期参数，因为导出脚本按 ADS 目录读取当前结果。若部署环境要求按日期导出，应在 DataX 作业或调度参数中额外限制输入目录。

## 3. 调度前检查

1. `conf/project.env` 和真实 DataX JSON 已放到每个 Worker 可访问的位置。
2. Worker 能够执行 Hadoop、Hive、Python 和 DataX。
3. 目标日期的全量、增量和日志 HDFS 目录已落盘。
4. 节点间传递同一个 `dt`，不使用节点机器的当前日期替代调度参数。
5. 设置失败重试、超时和告警；脚本使用 `set -euo pipefail`，非零退出码应直接标记节点失败。
6. 节点 10 后增加 `bash ${PROJECT_HOME}/bin/verify.sh ${dt}` 作为验收节点，或单独配置质量检查工作流。

## 4. 本地串行调试

不依赖 DolphinScheduler 时，可先运行：

```bash
bash bin/run_daily.sh 2022-06-08
```

该入口将节点 01 至 10 串行执行，并在最后运行质量检查，适合核对脚本参数、路径和 Hive 错误。DolphinScheduler 只负责调度，不会改变 SQL 和脚本行为。
