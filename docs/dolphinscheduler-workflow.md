# DolphinScheduler Workflow

本文根据 DolphinScheduler 工作流定义截图整理，用于说明电商离线数仓项目的调度编排关系。该文档描述的是工作流设计与节点依赖，实际运行结果以 DolphinScheduler 任务实例日志、DataX 导出日志和 MySQL 报表查询结果为准。

![DolphinScheduler 工作流定义](images/07-dolphinscheduler-workflow.png)

## 工作流概览

| 项目 | 内容 |
| --- | --- |
| 调度平台 | DolphinScheduler |
| 项目空间 | gmall |
| 工作流名称 | atguigu-2-20260711174317442 |
| 节点类型 | Shell |
| 日期参数 | `${dt}`，示例：`2022-06-08` |
| 编排范围 | 数据采集、ODS 装载、DIM/DWD/DWS/ADS 分层计算、ADS 导出 MySQL |

> 说明：截图中的 `scripts/*.sh` 为 DolphinScheduler 资源中心中的脚本路径；在本仓库中对应 `bin/*.sh` 脚本。

## DAG 依赖关系

```mermaid
flowchart LR
  mysql_to_hdfs_full["mysql_to_hdfs_full<br/>MySQL 全量数据采集到 HDFS"] --> hdfs_to_ods_db["hdfs_to_ods_db<br/>业务数据装载到 ODS"]
  hdfs_to_ods_db --> ods_to_dim["ods_to_dim<br/>ODS 生成 DIM 维度层"]
  hdfs_to_ods_db --> ods_to_dwd["ods_to_dwd<br/>ODS 生成 DWD 明细层"]
  hdfs_to_ods_log["hdfs_to_ods_log<br/>日志数据装载到 ODS"] --> ods_to_dwd
  ods_to_dim --> dwd_to_dws_1d["dwd_to_dws_1d<br/>DWD 生成 DWS 1 日汇总"]
  ods_to_dwd --> dwd_to_dws_1d
  dwd_to_dws_1d --> dws_1d_to_dws_td["dws_1d_to_dws_td<br/>1 日汇总生成历史至今汇总"]
  dwd_to_dws_1d --> dws_1d_to_dws_nd["dws_1d_to_dws_nd<br/>1 日汇总生成 N 日汇总"]
  dws_1d_to_dws_td --> dws_to_ads["dws_to_ads<br/>DWS 生成 ADS 应用层指标"]
  dws_1d_to_dws_nd --> dws_to_ads
  dws_to_ads --> hdfs_to_mysql["hdfs_to_mysql<br/>ADS 导出到 MySQL 报表库"]
```

## 节点说明

| 顺序 | 节点 | DolphinScheduler 命令 | 主要输入 | 主要输出 | 作用 |
| ---: | --- | --- | --- | --- | --- |
| 1 | `mysql_to_hdfs_full` | `bash scripts/mysql_to_hdfs_full.sh all ${dt}` | MySQL 业务库 | HDFS 原始业务数据目录 | 通过 DataX 将业务全量表同步到 HDFS，为 ODS 业务表装载提供数据源。 |
| 2 | `hdfs_to_ods_db` | `bash scripts/hdfs_to_ods_db.sh all ${dt}` | HDFS 业务数据 | Hive ODS 业务增量/全量表 | 将 HDFS 上的业务数据按日期分区装载到 ODS 层。 |
| 3 | `hdfs_to_ods_log` | `bash scripts/hdfs_to_ods_log.sh ${dt}` | HDFS 日志目录 | `ods_log_inc` | 将用户行为日志装载到 ODS 日志表，供流量域 DWD 明细加工使用。 |
| 4 | `ods_to_dim` | `bash scripts/ods_to_dim.sh all ${dt}` | ODS 业务表 | DIM 维度表 | 生成商品、用户、活动、优惠券、地区等维度数据。 |
| 5 | `ods_to_dwd` | `bash scripts/ods_to_dwd.sh all ${dt}` | ODS 业务表、ODS 日志表 | DWD 明细事实表 | 按交易、流量、用户、互动等主题拆分明细事实数据。 |
| 6 | `dwd_to_dws_1d` | `bash scripts/dwd_to_dws_1d.sh all ${dt}` | DWD 明细表、DIM 维度表 | DWS 1 日主题汇总表 | 汇总用户、商品、交易、流量等主题的一日粒度数据。 |
| 7 | `dws_1d_to_dws_td` | `bash scripts/dws_1d_to_dws_td.sh all ${dt}` | DWS 1 日汇总表 | DWS 历史至今汇总表 | 基于每日汇总累计生成 to-date 指标。 |
| 8 | `dws_1d_to_dws_nd` | `bash scripts/dws_1d_to_dws_nd.sh all ${dt}` | DWS 1 日汇总表 | DWS N 日汇总表 | 生成近 7 日、近 30 日等滚动窗口指标。 |
| 9 | `dws_to_ads` | `bash scripts/dws_to_ads.sh all ${dt}` | DWS 汇总表 | ADS 应用层指标表 | 产出报表层指标，如流量、用户、商品、交易、优惠券等分析结果。 |
| 10 | `hdfs_to_mysql` | `bash scripts/hdfs_to_mysql.sh all` | ADS HDFS 结果目录 | MySQL 报表库 | 通过 DataX 将 ADS 指标结果导出到 MySQL，供 BI 或查询验证使用。 |

## 依赖设计说明

- `hdfs_to_ods_db` 依赖 `mysql_to_hdfs_full`：业务数据需要先从 MySQL 同步到 HDFS，再装载到 Hive ODS。
- `ods_to_dwd` 同时依赖 `hdfs_to_ods_db` 与 `hdfs_to_ods_log`：DWD 明细层既包含业务事实，也包含用户行为日志。
- `dwd_to_dws_1d` 依赖 `ods_to_dim` 与 `ods_to_dwd`：DWS 汇总需要事实明细，并结合维度信息补充统计口径。
- `dws_to_ads` 依赖 `dws_1d_to_dws_td` 与 `dws_1d_to_dws_nd`：ADS 层同时使用历史累计指标和滚动周期指标。
- `hdfs_to_mysql` 放在最后：只有 ADS 指标产出后，才执行报表库导出。

## 运行与验收口径

手动运行或补数时传入业务日期参数，例如：

```text
dt=2022-06-08
```

建议按以下证据确认链路是否有效：

| 验收点 | 查看位置 | 说明 |
| --- | --- | --- |
| 工作流定义 | DolphinScheduler 工作流定义页 | 确认节点与依赖关系符合本文 DAG。 |
| 任务实例日志 | DolphinScheduler 任务实例日志 | 确认 Shell 节点执行命令、退出码和 Hive/DataX 日志。 |
| ODS/DWD/DWS/ADS 表 | Hive | 确认核心表存在，并有对应 `dt` 分区数据。 |
| ADS HDFS 目录 | HDFS `/warehouse/gmall/ads` | 确认 ADS 指标结果已落盘。 |
| DataX 导出日志 | `hdfs_to_mysql` 节点日志 | 确认导出记录数、失败记录数和任务成功状态。 |
| MySQL 报表表 | `gmall_report` 库 | 查询 ADS 导出结果，验证报表侧可读。 |

## 面试表述建议

可以表述为：

> 使用 DolphinScheduler 将离线数仓链路拆分为 10 个 Shell 节点，按 MySQL/HDFS 数据采集、ODS 装载、DIM/DWD/DWS/ADS 分层计算、ADS 导出 MySQL 的顺序配置任务依赖，并通过任务实例日志、HDFS ADS 目录、DataX 导出日志和 MySQL 查询结果进行链路验证。

如果没有完整保留全绿实例截图，不建议写成“完成全流程稳定调度上线”。更稳妥的说法是“完成 DolphinScheduler 部署与离线数仓任务依赖编排，并对关键节点进行日志和结果校验”。
