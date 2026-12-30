# 流程：页面配置、报表过滤器与联动下钻研发

> 适用场景：定位菜单路由、报表过滤器、筛选项级联关系及页面配置（`DvPageConfig`），维护参数默认值、联动映射与下钻验证。<br>
> 会话前提：已取得 `$BI_SESSION` 并执行 `bi-auth.mjs verify "$BI_SESSION"`；工作目录 `$WORK` 为独立私有目录。<br>
> 核实状态：`auth/getRouters`、`report/get/{id}`、`filter/get/{id}`、`filter/item/list/{id}/0`、`dvPageConfig/list`（**POST**）与 `dvPageConfig/get/{id}` 均已**真机实测 PASS**（2026-12-28）；`dvPageConfig/save` 已对照最新 OpenAPI 契约核对。

---

## 一、步骤 1：理清菜单 → 报表 → 过滤器 → 筛选项完整关联（已真机实测 PASS）

```shell
# 1a. 从菜单树定位 reportId
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" - "$WORK/01-routers.json" -- get /prod-api/auth/getRouters

# 1b. 从报表元数据获取 screenIds 与 linkFilterId
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" - "$WORK/02-report.json" -- get "/prod-api/report/get/<reportId>"

# 1c. 读取过滤器定义与全部筛选项（type 样本传 0）
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" - "$WORK/03-filter.json" -- get "/prod-api/filter/get/<linkFilterId>"
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" - "$WORK/04-filter-items.json" -- get "/prod-api/filter/item/list/<linkFilterId>/0"
```

核查 `04-filter-items.json` 中每个筛选项（`DvFilterItem`）的核心关系：
- `filterItemCode`（如 `timekey`、`yykey`、`kskey`）与 `filterItemType`（`time`、`checkSelect` 等）
- **父子级联**：`parentItemCode`（如科室 `kskey` 的 `parentItemCode: "yykey"`）
- **下拉选项来源**：`modelCode`（指向后端数据模型 ID，前端通过 `POST /prod-api/dvDataModel/cal` 动态计算候选项）
- **默认与全部选项**：`allOption`（0/1）、`defaultValue`、时间偏移参数（`timeTypes`、`dateTypeModel`、`timeOffset`、`timeOffsetEnd`）

---

## 二、步骤 2：核实页面配置（`DvPageConfigSaveReq`，查询已真机实测 PASS）

```shell
# 查询页面配置节点列表（注意方法为 POST + query renderType：1=PC / 2=移动端 / 3=大屏端；renderType=2 真机实测返回 428 条）
printf '%s\n' '{}' > "$WORK/05-page-list-req.json"
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" "$WORK/05-page-list-req.json" "$WORK/05-page-list.json" -- post "/prod-api/dvPageConfig/list?renderType=2" -c application/json

# 读取单条页面配置（已真机实测 PASS）
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" - "$WORK/05-page-before.json" -- get "/prod-api/dvPageConfig/get/<pageId>"

# 获准修改后按 DvPageConfigSaveReq（10 字段：id/parentId/moduleCode/moduleName/moduleType/renderType/moduleConfig/isEnable/seqNo/remark）保存并回读
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" "$WORK/06-page-save-req.json" "$WORK/07-page-save-res.json" -- post /prod-api/dvPageConfig/save -c application/json
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" - "$WORK/08-page-after.json" -- get "/prod-api/dvPageConfig/get/<pageId>"
```
- 报表过滤器与筛选项随画布联动保存时，通过 [画布与组件 SOP](canvas-and-component.md) 的 `POST /prod-api/screen/saveAllInfo`（`filterConfig`、`filterItemConfig`）一并维护并回读。

---

## 三、关键避坑与 L4 联动下钻验收

1. **默认配置 ≠ 最终请求参数**：筛选项里的日期与默认值可能经过前端全局配置（如 `config.js` 的 `filterConfig.SeasonFormat`、`timeFilter`）二次转换；验证时必须观察浏览器 Network 实际发给 `dvDataModel/cal` 与 `paraCal` 的真实参数。
2. **已知源契约缺陷**：Server Swagger 中 `GET /api/v1/filter/getByElementId/{elementId}` 声明参数名为 `id` 而非 `elementId`，调用前核实真实对外路由。
3. **L4 浏览器交互验收清单**：
   - 切换时间维度（日/月/季/年）与时间范围，核对所有绑定组件均按预期时间区间重新计算；
   - 切换父级筛选（如院区 `yykey`），验证子级筛选（如科室 `kskey`）重新触发 `dvDataModel/cal` 且选项联动正确；
   - 点击指标卡片右上角“详情”或公式分子/分母，验证口径弹窗（`getIndicatorCaliberDefinition`）与下钻表格/趋势图（`paraCal`）筛选上下文传递一致。
