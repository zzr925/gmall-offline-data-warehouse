# 配置指南

项目将可共享配置与环境私有配置分开保存，避免将账号、密码和主机信息写入仓库。

## 环境变量

将 `conf/project.env.example` 复制为 `conf/project.env`，再按部署环境修改。该文件已被 Git 忽略，可保存主机名和路径，但不建议保存明文密码。

| 配置项 | 用途 |
| --- | --- |
| `APP_DB` | Hive 数据库名，默认 `gmall`。 |
| `HIVE_BIN`、`HADOOP_BIN`、`PYTHON_BIN` | 命令路径或命令名。 |
| `DATAX_HOME`、`MAXWELL_HOME` | DataX 与 Maxwell 安装目录。 |
| `HDFS_ORIGIN_ROOT` | 业务与日志原始数据根目录。 |
| `HDFS_WAREHOUSE_ROOT` | 五层数仓数据根目录。 |
| `DATAX_IMPORT_DIR`、`DATAX_EXPORT_DIR` | 真实 DataX JSON 所在目录。 |
| `GMALL_SOURCE_DB`、`REPORT_DATABASE` | MySQL 业务库和报表库名称。 |

## DataX 作业

仓库仅保留两个脱敏模板：

- `conf/datax/import/gmall.full.example.json`
- `conf/datax/export/gmall_report.ads.example.json`

复制模板后，按实际字段填入列映射、JDBC 地址、账户和密码，并将文件保存到配置中的目录。导入任务命名为：

```text
${DATAX_IMPORT_DIR}/${GMALL_SOURCE_DB}.<source_table>.json
```

例如 `gmall.sku_info.json`。导出任务命名为：

```text
${DATAX_EXPORT_DIR}/${REPORT_DATABASE}.<ads_table>.json
```

例如 `gmall_report.ads_order_by_province.json`。

模板中的 `__...__` 是必填占位符，`${targetdir}` 和 `${exportdir}` 由 Shell 调用 DataX 时传入。填好的 JSON、密码、真实地址和运行日志不应提交到仓库。

## HDFS 约定

默认原始数据目录如下：

```text
/origin_data/gmall/db/<table>_full/<dt>
/origin_data/gmall/db/<table>_inc/<dt>
/origin_data/gmall/log/topic_log/<dt>
```

Hive 外部表默认写入 `/warehouse/gmall/<layer>/<table>`。修改根路径时应同时修改 DDL、环境配置和 DataX 作业。
