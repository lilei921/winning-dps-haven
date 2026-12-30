# 流程：指标明细下钻配置研发（普通多节点 V2 / 实时下钻 V3）

> 适用场景：为指标配置或调整普通明细下钻（V2 多节点）及实时明细下钻（V3）的 SQL、列定义与维度参数映射，并预览校验下钻 SQL。<br>
> 会话前提：已取得 `$BI_SESSION` 并执行 `bi-auth.mjs verify "$BI_SESSION"`；工作目录 `$WORK` 为独立私有目录。<br>
> 核实状态：`getMultiDrillDownConfig`、`getRealTimeDrillDownConfig`、`getColumnList` 均已**真机实测 PASS**（2026-12-28）；V2/V3 保存与 SQL 预览已对照 2026-12-28 最新 Metric OpenAPI 与 `8090` 前端 `68871.050a94b2.js` 源码核对，写操作须显式授权。

---

## 一、步骤 1：查询已有下钻配置与可选字段

```shell
# 1a. 查询普通多节点下钻配置（V2；未配置时 data 为 null）
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" - "$WORK/01-drill-multi.json" -- get "/prod-api/appIndicator/appIndicatorDrillDownConfig/getMultiDrillDownConfig?indicatorId=<indicatorId>&caliberCode=<caliberCode>"

# 1b. 查询实时明细下钻配置（V3；未配置时 data 为 null）
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" - "$WORK/02-drill-rt.json" -- get "/prod-api/appIndicator/appIndicatorDrillDownConfig/getRealTimeDrillDownConfig?indicatorId=<indicatorId>&caliberCode=<caliberCode>"

# 1c. 查询可选下钻字段（ADS 表或指标口径字段）
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" - "$WORK/03-drill-cols.json" -- get "/prod-api/appIndicator/appIndicatorDrillDownConfig/getColumnList?indicatorId=<indicatorId>&caliberCode=<caliberCode>"
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" - "$WORK/04-drill-ads-cols.json" -- get "/prod-api/appIndicator/appIndicatorDrillDownConfig/getAdsColumnList?indicatorId=<indicatorId>&adsTableName=<adsTableName>"
```
- 核对标识约定（源自前端 `drillSaveCode`）：新建模式默认 `caliberCode = "<indicatorId>_1"`；编辑模式保留既有 `caliberCode`。

---

## 二、步骤 2：构造下钻配置并预览 SQL（先校验，再保存）

### 核心字段与校验规则（源自前端 `buildDrillBaseConfig`）
- 公共配置结构：`{ configType: 1, dsId, sql, fields: [{ key, ... }], params: [{ key, value }] }`；
- **维度映射参数 `params[].key` 不允许重复**；多级值以 `.` 拼接；
- `IndicatorDrillDownReq`（V2 多节点保存）：`{ indicatorId, caliberCode, adsTableName, detailList }`；
- `AppIndicatorDrillDownConfig`（V3 实时保存）：含 `id`、`indicatorId`、`caliberCode`、`adsTableName`、`factTable`、`configType`、`customSql`、`config`、`checkedColumns`、`distinctFlag`、`isEnable`、`nodeType`。

```shell
# 预览下钻 SQL（V2 多节点；核实预览是否仅生成 SQL 或会执行查询）
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" "$WORK/05-preview-req.json" "$WORK/05-preview-res.json" -- post /prod-api/appIndicator/appIndicatorDrillDownConfig/previewMultiDrillDownSql -c application/json
```

---

## 三、步骤 3：保存、L1 回读与明细查询验收

```shell
# 3a. 保存普通多节点下钻（V2）
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" "$WORK/06-save-multi-req.json" "$WORK/06-save-multi-res.json" -- post /prod-api/appIndicator/appIndicatorDrillDownConfig/saveMultiDrillDownConfig -c application/json

# 3b. 保存实时下钻（V3）
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" "$WORK/07-save-rt-req.json" "$WORK/07-save-rt-res.json" -- post /prod-api/appIndicator/appIndicatorDrillDownConfig/saveRealTimeDrillDownConfig -c application/json

# 3c. L1 强制回读
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" - "$WORK/08-after-multi.json" -- get "/prod-api/appIndicator/appIndicatorDrillDownConfig/getMultiDrillDownConfig?indicatorId=<indicatorId>&caliberCode=<caliberCode>"
```
- L2/L3 验证：可调用 `POST /prod-api/appIndicator/appIndicatorDrillDownConfig/getDrillDownSql` 核对下钻实际 SQL，并在获准脱敏边界下执行 `POST /prod-api/appIndicator/appIndicatorDrillDownConfig/getMultiDrillDownList`（**明细数据可能含患者隐私，严禁打印到对话或提交共享 Git**）。
- L4 验证：在报表页面点击指标详情 → “查看明细”，确认列展示、分页与筛选上下文联动正确。
