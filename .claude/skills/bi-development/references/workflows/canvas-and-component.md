# 流程：画布、画布组件实例与共享组件定义研发（L1 + L4）

> 适用场景：修改画布布局、样式或画布内单个组件实例的指标/模型绑定，或在明确授权下维护共享/个人组件定义。<br>
> 会话前提：已取得 `$BI_SESSION` 并执行 `bi-auth.mjs verify "$BI_SESSION"`；工作目录 `$WORK` 为独立私有目录。<br>
> 核实状态：`report/get/{id}`、`screen/get/{id}`、`screen/export/{ids}`、`graphs/chart/list`（100 条，主键为 `chartId`）与 `graphs/chart/get/{chartId}`（**GET**）均已**真机实测 PASS**（2026-12-28）；`screen/saveAllInfo` 与 `graphs/chart/save` 已对照最新 OpenAPI 契约核对，写操作须显式授权。

---

## 一、先严格区分两类组件对象（严禁混用保存入口）

| 对象 | 存储位置与契约 | 唯一正确保存入口 |
| --- | --- | --- |
| **画布组件实例** | 位于画布 `GET /prod-api/screen/get/{id}` 响应的 `data.config`（大型 **JSON 字符串**）中，含 `componentId`、坐标尺寸、样式、指标/模型绑定 | 整份画布保存：`POST /prod-api/screen/saveAllInfo`（`DvScreenSaveDto`） |
| **共享 / 个人组件定义** | 独立资产 `DvGraphsChart`（27 字段，含 `chartId`、`chartOwnerType` 1=公共/2=个人、`chartVersion`、`config`、`compilerCode`） | **仅当任务明确要求修改共享定义并核实全局影响时**，才调 `POST /prod-api/graphs/chart/save` |

---

## 二、步骤 1：正向定位画布、拍基线并导出完整备份（已真机实测 PASS）

```shell
# 1a. 从报表正向获取 screenIds 与 linkFilterId（不依赖 screen.linkReportId 反推，实测常为 null）
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" - "$WORK/01-report.json" -- get "/prod-api/report/get/<reportId>"

# 1b. 读取完整画布定义（data.config 为大型 JSON 字符串，样本近 70 KB）
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" - "$WORK/02-screen-before.json" -- get "/prod-api/screen/get/<screenId>"

# 1c. [写入前必做] 导出画布 ZIP 完整备份（真机实测返回合法 ZIP，含 model/sqlConfig/filter/screenFilter JSON）
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" - "$WORK/03-screen-backup.zip" -- get "/prod-api/screen/export/<screenId>"
```
- **已知接口坑点**：页面观察到 `GET /prod-api/screenFilter/listAllByScreen?linkScreenId=<screenId>`（Swagger 声明为 `POST`），且返回列表可能未按 `linkScreenId` 过滤，需在本地脚本按字段二次筛选。

---

## 三、步骤 2：无损局部编辑 `screen.config` 并按 `DvScreenSaveDto` 保存

1. 用本地脚本解析 `02-screen-before.json` 中的 `data.config` JSON 字符串，定位目标 `componentId` 实例，**只修改目标属性**（布局坐标、标题、单位格式、指标口径 `indicatorCaliberCode`/`indicatorGatherIndexId` 或 `modelId` 绑定），原样保留其余全部组件与画布配置。
2. 将修改后的对象重新 `JSON.stringify` 为**字符串**写回 `dvScreen.config`（绝不改成 JSON 对象，也绝不丢失大整数 ID）。
3. 组装 `$WORK/04-screen-save-req.json`（`DvScreenSaveDto` 四段结构）：
   ```json
   {
     "reportId": "<reportId>",
     "dvScreen": { "screenId": "<screenId>", "screenName": "...", "config": "<重新序列化后的JSON字符串>", "...": "保留原字段" },
     "filterConfig": { "...": "来自 filter/get 的原 DvFilter，按需保留" },
     "filterItemConfig": [ { "...": "来自 filter/item/list 的原 DvFilterItem[]，按需保留" } ]
   }
   ```
4. 执行获准保存并立即 L1 回读：
   ```shell
   node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" "$WORK/04-screen-save-req.json" "$WORK/05-screen-save-res.json" -- post /prod-api/screen/saveAllInfo -c application/json
   node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" - "$WORK/06-screen-after.json" -- get "/prod-api/screen/get/<screenId>"
   ```
   - 核对回读的 `data.config` 可正常 JSON 解析，目标 `componentId` 变更生效，其余组件数量与配置未发生意外变化。

### 共享/个人组件定义修改（仅限明确要求时）
```shell
# 查询共享组件列表与详情（已真机实测 PASS；主键字段名为 chartId，详情为 GET）
printf '%s\n' '{"pageNum":1,"pageSize":20}' > "$WORK/10-chart-list-req.json"
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" "$WORK/10-chart-list-req.json" "$WORK/10-chart-list-res.json" -- post /prod-api/graphs/chart/list -c application/json
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" - "$WORK/10-chart-before.json" -- get "/prod-api/graphs/chart/get/<chartId>"
# 核实 chartOwnerType、chartVersion 与全局引用影响范围后，按 DvGraphsChart 保存并回读
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" "$WORK/11-chart-save-req.json" "$WORK/12-chart-save-res.json" -- post /prod-api/graphs/chart/save -c application/json
```

---

## 四、步骤 3：L2/L3 数据复核与 L4 浏览器渲染验收（不可省略）

API 保存与计算正确不能证明前端展示正确：
1. 若修改了数据/指标绑定，先按 [原生计算、试算与独立验数 SOP](calc-and-verify.md) 调用 `dvDataModel/paraCal` 核对目标 `componentId` 返回值与单位。
2. 使用已有浏览器工具打开目标报表/画布页（如 `/report/container/show/<reportId>`）：
   - 确认控制台与 `/prod-api/` 请求无报错；
   - 核对目标组件位置、尺寸、无重叠/截断、数值/单位/小数位显示正确；
   - 切换时间/院区/科室筛选器并点击下钻/详情弹窗，验证联动与交互正常。
