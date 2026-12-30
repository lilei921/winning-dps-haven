# BI 加工研发（Metric 服务）

端到端步骤与四层 Handler 接口矩阵见 [BI 加工、DF 衔接与资产构建 SOP](workflows/processing-and-export.md)。

## 四层加工 Handler（公共前缀 `/prod-api/appIndicator/`）

- `dwdHandler/`：源表（HDW/临时表/DIM/公共口径）→ DWD 明细表（含 `queryHdwTableTree`、`queryHdwTableColumn`、`queryTablelist`、`queryTableInfo`、`previewCreateSql`、`previewEtlSql?tableId=`、`saveTable`、`saveTableColumn`、`saveIncrementSql`）
- `dwsHandler/`：DWD/HDW → DWS 汇总表（对称查询、预览与保存接口，含多机构 `multiOrg/saveTableColumn`、`previewTempEtlSql`）
- `adsHandler/`：汇总/明细 → ADS 指标应用表（`queryTablelist`、`queryTableInfo`、`queryAdsTableChild`、`previewEtlSql?tableId=`、`previewCreateSql`）
- `dimHandler/`：维度表加工配置（对称表/列/步骤/增量/索引与 SQL 预览接口）

> 以上接口已对照 2026-12-28 Metric OpenAPI 契约核对；真机加工写入与 DF 联动待 P7 验收。

## 研发要点与避坑

- **物理模型先行**：调整 SQL、关联、过滤或增量窗口前，先核对物理库源/目标表字段、类型、主键粒度与数据水位。
- **高危 GET 警告**：`adsHandler/delete/{id}`、`adsHandler/deleteTable`、`adsHandler/deleteColumn`、`adsHandler/batchSync/ads`、`appCaliber/common/deleteTempTableIndex` 均带副作用，须授权且确认影响范围。
- **与 DF 调度衔接**：涉及 DF RemoteShell 调度时使用 `df-etl-development`，确认实际 BI 加工目标与 DF 作业关联、执行终态与目标数据；**不把 BI 加工 SQL 复制到 DF 另写一份**。
- **数据隔离**：复制加工配置不等于隔离目标表；执行前必须确认目标表名与写入模式（覆盖/增量）。
- **资产归属**：生成目标表的 BI 加工配置与关联 DF 调度统一归入 `05-etl`，分别保留原生结构及同一链路关联。
