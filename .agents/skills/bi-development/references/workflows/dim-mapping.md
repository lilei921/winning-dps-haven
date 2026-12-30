# 流程：维度映射管理与维度下钻顺序配置

> 适用场景：查询和维护 BI 维度映射（`AppDimMapping`）、配置指标的二级下钻维度与下钻顺序（`saveDimDrillDownSeq`），以及维度配置的导出与校验导入。<br>
> 会话前提：已取得 `$BI_SESSION` 并执行 `bi-auth.mjs verify "$BI_SESSION"`；工作目录 `$WORK` 为独立私有目录。<br>
> 核实状态：`appDimMapping/pageList`（208 条）、`getDimTableList`（335 张）、`getDimDrillDownSeqList` 均已**真机实测 PASS**（2026-12-28）；新增/保存/启停/导入导出接口已对照 2026-12-28 最新 Metric OpenAPI 核对，写操作须显式授权。

---

## 一、步骤 1：查询维度映射、物理维度表与现有下钻顺序

```shell
# 1a. 分页查询维度映射列表
printf '%s\n' '{"pageNum":1,"pageSize":200,"queryParams":{"ORDER_createTime_desc":"1","F_dimMemo_like":""}}' > "$WORK/01-dim-list-req.json"
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" "$WORK/01-dim-list-req.json" "$WORK/01-dim-list-res.json" -- post /prod-api/appIndicator/appDimMapping/pageList -c application/json

# 1b. 查询单条维度映射详情
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" - "$WORK/02-dim-detail.json" -- get "/prod-api/appIndicator/appDimMapping/get/<dimId>"

# 1c. 查询物理维度表清单与表字段/注释（新增维度映射前必查）
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" - "$WORK/03-dim-tables.json" -- get /prod-api/appIndicator/appDimMapping/getDimTableList
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" - "$WORK/04-dim-cols.json" -- get "/prod-api/appIndicator/appDimMapping/getDimTableColumnsAndDesc/<dimTableName>"

# 1d. 查询目标指标口径的维度下钻顺序（Body 为口径编码数组）
printf '%s\n' '["<caliberCode>"]' > "$WORK/05-seq-req.json"
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" "$WORK/05-seq-req.json" "$WORK/05-seq-res.json" -- post /prod-api/appIndicator/getDimDrillDownSeqList -c application/json
```

---

## 二、步骤 2：维护维度映射（`AppDimMapping`）与启停状态

`AppDimMapping` 核心字段：`id`、`parentId`、`dimMemo`（维度中文说明）、`dimTable`（物理维度表名）、`dimKey`（事实表关联外键）、`dimCode`、`dimName`（展示名列）、`nextDimKey`（下级维度键）、`extendColumns`、`chartType`、`isEnable`、`seqNo`、`remark`。

```shell
# 2a. 保存维度映射（新建省略 id，修改保留 id 与未变字段）
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" "$WORK/06-dim-save-req.json" "$WORK/06-dim-save-res.json" -- post /prod-api/appIndicator/appDimMapping/save -c application/json

# 2b. 回读核验
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" - "$WORK/07-dim-after.json" -- get "/prod-api/appIndicator/appDimMapping/get/<dimId>"

# 2c. 启用/停用单条维度映射（enable 为状态值，操作前查清 0/1 语义）
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" - "$WORK/08-dim-enable.json" -- post "/prod-api/appIndicator/appDimMapping/updateEnable/<dimId>/<enable>"
```

---

## 三、步骤 3：配置指标维度下钻顺序与导出导入

```shell
# 3a. 保存维度下钻顺序（Body 为数组，按 bi-catalog.mjs inspect 核对元素结构）
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" "$WORK/09-save-seq-req.json" "$WORK/09-save-seq-res.json" -- post /prod-api/appIndicator/saveDimDrillDownSeq -c application/json

# 3b. 导出选中维度配置（2026-12-28 新增接口，Body 为 ID 数组）
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" "$WORK/10-exp-dim-req.json" "$WORK/10-dim-export.bin" -- post /prod-api/appIndicator/appDimMapping/exportConfig -c application/json

# 3c. 两步安全导入（先 importConfig 校验，确认无冲突后再 applyImportConfig 落库）
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" "$WORK/11-imp-check-req.json" "$WORK/11-imp-check-res.json" -- post /prod-api/appIndicator/appDimMapping/importConfig -c application/json
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" "$WORK/11-imp-check-req.json" "$WORK/12-imp-apply-res.json" -- post /prod-api/appIndicator/appDimMapping/applyImportConfig -c application/json
```
- 变更维度映射后，须对引用该维度的代表性指标核对 `getIndicatorDimMapping`、计算结果及 L4 页面维度切换。
