# 配置指南

仓库只提交配置模板，不提交账号、密码、主机地址和真实 DataX 作业。部署时复制模板，再按集群环境填写。

## 1. 环境变量

```bash
cp conf/project.env.example conf/project.env
```

| 变量 | 默认值 | 用途 |
| --- | --- | --- |
| `APP_DB` | `gmall` | Hive 数仓库名 |
| `HIVE_BIN` | `hive` | Hive CLI 路径或命令名 |
| `HADOOP_BIN` | `hadoop` | Hadoop CLI 路径或命令名 |
| `PYTHON_BIN` | `python` | DataX 使用的 Python 命令 |
| `DATAX_HOME` | `/opt/module/datax` | DataX 安装目录 |
| `MAXWELL_HOME` | `/opt/module/maxwell` | Maxwell 安装目录 |
| `GMALL_SOURCE_DB` | `gmall` | MySQL 业务库名，用于匹配导入作业文件名 |
| `HDFS_ORIGIN_ROOT` | `/origin_data/gmall` | 原始业务数据和日志的根目录 |
| `HDFS_WAREHOUSE_ROOT` | `/warehouse/gmall` | Shell 查找 ADS 输出目录时使用的数仓根目录 |
| `DATAX_IMPORT_DIR` | `${DATAX_HOME}/job/import` | DataX 导入作业目录 |
| `DATAX_EXPORT_DIR` | `${DATAX_HOME}/job/export` | DataX 导出作业目录 |
| `REPORT_DATABASE` | `gmall_report` | MySQL 报表库名 |

脚本会先加载默认值，再加载 `conf/project.env`。环境变量也可以在执行命令前临时覆盖，例如：

```bash
APP_DB=gmall_test bash bin/verify.sh 2022-06-09
```

## 2. HDFS 路径

全量、增量和日志原始目录由脚本按以下规则拼接：

```text
${HDFS_ORIGIN_ROOT}/db/<table>_full/<dt>
${HDFS_ORIGIN_ROOT}/db/<table>_inc/<dt>
${HDFS_ORIGIN_ROOT}/log/topic_log/<dt>
```

例如，`sku_info` 在日期 `2022-06-09` 的全量目录为：

```text
/origin_data/gmall/db/sku_info_full/2022-06-09
```

Hive 外部表的 `LOCATION` 目前写在各层 DDL 中，默认是 `/warehouse/gmall/<layer>/<table>/`。因此修改 `HDFS_WAREHOUSE_ROOT` 不会自动修改 DDL；如果要更换数仓根路径，需要同步调整 DDL、脚本和 DataX 作业。

## 3. DataX 作业

仓库提供两个脱敏模板：

- `conf/datax/import/gmall.full.example.json`：MySQL 到 HDFS 的导入模板；
- `conf/datax/export/gmall_report.ads.example.json`：HDFS 到 MySQL 的导出模板。

模板包含 `__...__` 占位符，不能直接运行。需要按实际表结构补齐字段映射、JDBC 地址、NameNode 地址、账号和密码。导入作业文件名必须是：

```text
${DATAX_IMPORT_DIR}/${GMALL_SOURCE_DB}.<source_table>.json
```

例如 `gmall.sku_info.json`。导出作业文件名必须是：

```text
${DATAX_EXPORT_DIR}/${REPORT_DATABASE}.<ads_table>.json
```

例如 `gmall_report.ads_order_by_province.json`。

脚本通过 DataX 参数传入目录：导入使用 `-Dtargetdir=<目录>`，导出使用 `-Dexportdir=<目录>`。真实 JSON 不应提交到仓库。

## 4. 凭据和权限

- `conf/project.env` 已在 `.gitignore` 中排除，但仍不建议在其中保存明文密码。
- 可将凭据放在 DataX 作业的部署副本、环境变量或密钥管理系统中。
- 执行账号需要具备 Hive 建表和分区写入权限、HDFS 读写权限，以及 DataX 所需的 MySQL 访问权限。
