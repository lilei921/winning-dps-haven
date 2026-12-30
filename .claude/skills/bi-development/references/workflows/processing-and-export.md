# 流程：BI 四层加工、DF 调度衔接与原生 ZIP 资产构建

> 适用场景：查询与维护 Metric 侧 DWD/DWS/ADS/DIM 加工表配置、预览抽取 SQL、衔接 DF 调度作业，以及导出/验证指标与画布原生 ZIP 工程资产。<br>
> 会话前提：已取得 `$BI_SESSION` 并执行 `bi-auth.mjs verify "$BI_SESSION"`；工作目录 `$WORK` 为独立私有目录。<br>
> 核实状态：四层 `queryTablelist`、DWS/ADS/DIM `previewEtlSql`、`exportIndicatorBatch`（11 KB ZIP 含 7 类 JSON 与依赖指标）与 `screen/export`（7.54 MB ZIP 含模型/SQL/过滤器）均已**真机实测 PASS**（2026-12-28）；加工写入与跨环境导入待授权验证（P5/P7）。

---

## 一、BI 分层加工查询与 SQL 预览（Metric 服务）

四层 Handler（`dwdHandler`、`dwsHandler`、`adsHandler`、`dimHandler`）接口高度对称，公共前缀 `/prod-api/appIndicator/`：

```shell
# 1a. 分页查询四层加工表清单（均已真机实测 PASS；按需替换 dwdHandler/dwsHandler/adsHandler/dimHandler）
printf '%s\n' '{"pageNum":1,"pageSize":20}' > "$WORK/01-tbl-req.json"
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" "$WORK/01-tbl-req.json" "$WORK/01-ads-list.json" -- post /prod-api/appIndicator/adsHandler/queryTablelist -c application/json

# 1b. 查询表详情、建表 SQL 预览与抽取 SQL 预览（DWS/ADS/DIM previewEtlSql 已真机实测 PASS，返回字符串 SQL）
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" - "$WORK/02-tbl-info.json" -- get "/prod-api/appIndicator/adsHandler/queryTableInfo?tableId=<tableId>"
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" - "$WORK/03-create-sql.json" -- get "/prod-api/appIndicator/adsHandler/previewCreateSql?tableId=<tableId>"
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" - "$WORK/04-etl-sql.json" -- get "/prod-api/appIndicator/adsHandler/previewEtlSql?tableId=<tableId>"
```
- **真机边界**：未配置加工步骤的表（如部分 DWD 样本表）调用 `previewEtlSql` 可能返回 `11052: 系统繁忙`。
- **源表树核查**：DWD 研发前可通过 `GET /prod-api/appIndicator/dwdHandler/queryHdwTableTree` 与 `queryHdwTableColumn` 核对物理源表字段，再结合独立 DB 工具验证主键粒度与数据水位。
- **高危 GET 禁区**：`adsHandler/delete/{id}`、`adsHandler/deleteTable`、`adsHandler/deleteColumn`、`adsHandler/batchSync/ads`、`appCaliber/common/deleteTempTableIndex` 均带副作用，严禁误调。

### 与 `df-etl-development` 的职责边界
- 生成目标数据表的 BI 加工配置及关联 DF 调度作业统一归属 **`05-etl`**。
- 当 BI 加工由 DF RemoteShell 作业触发调度时，使用 **`df-etl-development`** 维护和调试 DF 调度侧（确认作业关联、终态与日志），**严禁把 BI 加工 SQL 复制到 DF 另写一份**。
- 复制加工配置不等于隔离目标表；执行前必须核实目标数据源、表名与写入模式（覆盖/增量）。

---

## 二、原生 ZIP 资产导出、结构核验与构建（已真机实测导出 PASS）

### A. 指标批量导出与导入（Metric 服务）
```shell
# 导出（已真机实测 PASS：返回 504b0304 合法 ZIP，自动补齐依赖原子/派生指标）
printf '%s\n' '{"indicatorBusinessCodes":["<businessCode>"]}' > "$WORK/10-exp-ind-req.json"
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" "$WORK/10-exp-ind-req.json" "$WORK/10-indicators.zip" -- post /prod-api/appIndicator/v2/exportIndicatorBatch -c application/json
unzip -l "$WORK/10-indicators.zip"
```
- **真机实测 ZIP 结构**：每个指标（含自动补齐的依赖原子/派生指标）均包含 7 类可读 JSON 文件：`indicator_info_<code>.json`、`indicator_caliber_<code>.json`、`indicator_define_<code>.json`、`indicator_dept_<code>.json`、`indicator_drill_down_<code>.json`、`indicator_theme_<code>.json`、`indicator_standard_<code>.json`。
- **导入（高危写操作，须显式授权与确认覆盖策略 `isOverWrite`）**：
  ```shell
  node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" - "$WORK/11-imp-ind-res.json" -- post "/prod-api/appIndicator/v2/importIndicatorList/import?isOverWrite=0" -c multipart "file: @$WORK/10-indicators.zip"
  ```

### B. 画布与数据模型导出（Server 服务）
```shell
# 画布导出（已真机实测 PASS：返回合法 ZIP，内含画布及关联 model_*.json、sqlConfig_*.json、filter_*.json、screenFilter_*.json）
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" - "$WORK/12-screen.zip" -- get "/prod-api/screen/export/<screenIds>"
unzip -l "$WORK/12-screen.zip"

# 单数据模型导出
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" - "$WORK/13-model.zip" -- post "/prod-api/dvDataModel/export/<modelId>"
```

### C. 工程交付与可移植性原则
- 导出成功不代表研发验收通过；工程交付前须确保被导出对象已通过适用层级验证（L1–L4）。
- 资产归属：`05-etl` 存放 BI 加工与 DF 调度，`06-bi` 存放指标技术口径、模型、画布与页面；同一完整原生对象仅保留**唯一维护入口**。
- **未在目标环境完成导入 + 回读 + 计算验证前，不得宣称资产可跨环境部署**。
