# 流程：只读溯源与依赖展开

> 适用场景：指标体系调研、报表异常排障（零值/偏差/口径不一致）及变更前影响范围评估。<br>
> 会话前提：已通过 `bi-auth.mjs session` 建立 `$BI_SESSION` 并执行 `bi-auth.mjs verify "$BI_SESSION"` 确认目标环境与机构；工作目录 `$WORK` 为独立私有目录；每步校验退出码 `0` **且** 响应 `success === true`。任务结束执行 `bi-auth.mjs logout "$BI_SESSION"`（若复用用户浏览器会话，**勿加 `--remote`**）。

---

## 一、指标与口径链路溯源（Metric 服务，均已真机实测 PASS）

### 步骤 1：按编码或名称检索指标列表
```shell
printf '%s\n' '{"indicatorBusinessCode":"<businessCode>","indicatorName":"","indicatorType":"","pageNum":1,"pageSize":20,"updateTimeSort":"desc","queryFlag":0}' > "$WORK/01-ind-list-req.json"
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" "$WORK/01-ind-list-req.json" "$WORK/01-ind-list-res.json" -- post /prod-api/appIndicator/v2/queryIndicatorList -c application/json
```
- 核对 `count`（**字符串**）、`indicatorId`、`indicatorBusinessCode`、`indicatorType`（`0`=原子、`1`=派生、`2`=复合）、`indicatorStatus`。

### 步骤 2：查询指标详情并区分三类标识
```shell
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" - "$WORK/02-ind-detail.json" -- get "/prod-api/appIndicator/v2/queryIndicatorDetailByBusinessCode?indicatorBusinessCode=<businessCode>"
```
- 严格区分四类标识，严禁混用：
  - `id`：数据库主键（更新主表时传此值）
  - `indicatorId`：指标业务内部 ID（如 `HSI08080000032`，串行保存口径明细时传此值）
  - `indicatorBusinessCode`：指标外码（如 `RATE_LAB_SPT_TST_ITM_S_CNT_C0001`，查询详情/导出/删除用）
  - `caliberDefineList[].caliberCode`：口径编码（如 `HSI08080000032_1`，查询口径、维度映射、计算与试算用）
- 复合指标展开依赖：读取 `caliberDefineList[].caliberDetailList[]` 中的 `dependIndex`（口径编码表达式）与 `dependIndexJson`（**JSON 字符串**，先判非空再解析）。

### 步骤 3：展开依赖口径、维度映射与下钻配置
```shell
# 3a. 逐个依赖口径查询定义（已真机实测 PASS）
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" - "$WORK/03-cal-detail.json" -- get "/prod-api/appIndicator/getCaliberDefineDetail?caliberCode=<caliberCode>"

# 3b. 查询指标维度映射（坑点：query 参数名为 indicatorId，实传 caliberCode）
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" - "$WORK/04-dim-map.json" -- get "/prod-api/appIndicator/getIndicatorDimMapping?indicatorId=<caliberCode>"

# 3c. 查询多维/实时下钻配置（未配置时 data 为 null）
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" - "$WORK/05-drill-multi.json" -- get "/prod-api/appIndicator/appIndicatorDrillDownConfig/getMultiDrillDownConfig?indicatorId=<indicatorId>&caliberCode=<caliberCode>"
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" - "$WORK/06-drill-rt.json" -- get "/prod-api/appIndicator/appIndicatorDrillDownConfig/getRealTimeDrillDownConfig?indicatorId=<indicatorId>&caliberCode=<caliberCode>"
```

### 步骤 4：反查公共口径引用（已真机实测 PASS）
```shell
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" - "$WORK/07-pub-detail.json" -- get "/prod-api/appIndicator/appCaliberPublic/getDetail/<pubId>"
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" - "$WORK/08-pub-refs.json" -- get "/prod-api/appIndicator/appCaliberPublic/getPublicRef/<pubId>"
```

---

## 二、菜单 → 报表 → 过滤器 → 画布 → 数据模型溯源（Server 服务）

### 步骤 1：查用户路由定位 `reportId`（已真机实测 PASS）
```shell
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" - "$WORK/10-routers.json" -- get /prod-api/auth/getRouters
```
- 递归遍历 `data[].children`，取目标报表节点的 `path` 末尾 ID 作为 `reportId`（如 `/report/container/show/500047962604374026`）。

### 步骤 2：查报表元数据、过滤器与筛选项（已真机实测 PASS）
```shell
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" - "$WORK/11-report.json" -- get "/prod-api/report/get/<reportId>"
# 从响应提取 screenIds 与 linkFilterId
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" - "$WORK/12-filter.json" -- get "/prod-api/filter/get/<linkFilterId>"
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" - "$WORK/13-filter-items.json" -- get "/prod-api/filter/item/list/<linkFilterId>/0"
```
- 筛选项中的 `modelCode` 即为下拉选项的数据模型 ID（如院区、科室模型）。

### 步骤 3：查画布定义并解析组件绑定（已真机实测 PASS）
```shell
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" - "$WORK/14-screen.json" -- get "/prod-api/screen/get/<screenId>"
```
- 不要用 `data.linkReportId` 反推报表（实测常为 `null`），应从 `report/get/{reportId}` 的 `screenIds` 正向定位。
- `data.config` 是大型 **JSON 字符串**（样本近 70 KB），本地脚本解析后提取目标组件的 `componentId`、`indicatorCaliberCode` / `indicatorGatherIndexId` 或 `modelId`。

### 步骤 4：查数据模型列表与详情（列表已实测 PASS）
```shell
# 路径为 /dvDataModel/list（不是 /pageList）
printf '%s\n' '{"pageNum":1,"pageSize":50}' > "$WORK/15-dm-list-req.json"
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" "$WORK/15-dm-list-req.json" "$WORK/15-dm-list-res.json" -- post /prod-api/dvDataModel/list -c application/json

# 单模型详情（真机边界：部分模型或受限账号可能返回 success: false；若受限且模型关联画布，可通过 screen/export ZIP 内的 model_*.json 与 sqlConfig_*.json 只读核查）
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" - "$WORK/16-dm-get.json" -- get "/prod-api/dvDataModel/get/<modelId>"
```
