# 查询系统字典：selectSysDictDatas

## 接口与实测结果

- 用途：查询平台系统字典项（数据库类型、数据源分类、调度类型、告警级别等），支持全量或按 `dictType` 筛选。
- 方法：`POST`
- 地址：`http://172.17.1.96:8888/dataintegration/api/v1/basic/selectSysDictDatas`
- 实测时间：2026-12-15 16:23–16:24（UTC+8），使用官方 Restish v2.3.0（`df-api-service`）实测。
- 样本文件：[空对象请求](request-empty.json) | [按 dictType 过滤请求](request-db-type.json) | [db_type 过滤响应](response-db-type.json)。

## 请求与实测结果

无需 Query 参数，请求体为 `SysDictData` JSON 对象：

| 请求体 | 实测结果 | 说明 |
|---|---|---|
| `{}` | `success=true`，返回 133 条字典项 | 覆盖 27 个 `dictType` |
| `{"dictType":"db_type"}` | `success=true`，返回 13 条 | 精确按 `dictType` 过滤（`sqlserver`/`oracle`/`greenplum`/`dameng`/`paimon` 等） |

已观察到的 DF 相关 `dictType` 包括：`db_type`、`db_class`（`BUSINESS`/`HDW`/`FRONT`/`ODR`）、`job_type`（`transfer`/`quality`/`workflow`）、`schedule_app_type`、`schedule_handler`、`execution_location`、`sys_job_data_sources`、`kafka_field_type` 等。

**重要边界**：全量 133 条字典项中**不包含 `JobDetail.etlType`（int32：0/1/2/3）的枚举定义**。

## 返回字段 `data[]`

核心字段：`dictCode`（string）、`dictSort`（number）、`dictLabel`（string）、`dictValue`（string）、`dictType`（string）、`isDefault`（`"Y"`/`"N"`）、`isDel`、`isEnable`、`remark`。
