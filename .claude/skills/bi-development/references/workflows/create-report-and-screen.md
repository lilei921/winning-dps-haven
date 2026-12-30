# 流程：从零新建报表、过滤器与画布并发布

> 适用场景：新建独立报表容器（`DvReport`）、配套过滤器与筛选项（`DvFilter`/`DvFilterItem`）、初始化画布（`DvScreen`）并建立绑定与发布状态。<br>
> 会话前提：已取得 `$BI_SESSION` 并执行 `bi-auth.mjs verify "$BI_SESSION"` 确认目标环境、机构与**显式写入授权**；工作目录 `$WORK` 为独立私有目录。<br>
> 核实状态：`screen/list`（1460 条）、`filter/list`（1389 条）及详情查询已**真机实测 PASS**（2026-12-28；注意 `report/listTree` 须按契约传完整筛选结构，空参实测报 `系统繁忙`）；新建保存顺序与 `DvReport`/`DvFilter`/`DvFilterItem`/`DvScreen` 字段已对照 2026-12-28 最新 Server OpenAPI 核对，真实从零新建闭环待在授权 DEV 环境验证（P6）。

---

## 一、推荐初始化顺序（分阶段保存、逐次 L1 回读）

不要试图一步拼出完整应用再验证；按依赖关系分四步逐次保存并回读真实 ID：
1. **查父级分类/报表树** → 确定 `parentId`、`renderType`（1=PC / 2=移动端 / 3=大屏端）及可复用筛选项模型 `modelCode`；
2. **新建过滤器与筛选项**（`filter/save` → `filter/item/save`）→ 取得 `filterId`；
3. **新建画布或整包保存**（`screen/save` 或 `screen/saveAllInfo`）→ 取得 `screenId`；
4. **新建/绑定报表并设置发布状态**（`report/save` 写入 `screenIds` 与 `linkFilterId`，按需设置公开/发布状态）→ L4 浏览器打开验收。

---

## 二、步骤 1：查询报表树与现有画布/过滤器作为参考基线

```shell
# 1a. 查询报表树结构（确定挂载的 parentId 与 reportType）
printf '%s\n' '{"pageNum":1,"pageSize":50}' > "$WORK/01-rep-tree-req.json"
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" "$WORK/01-rep-tree-req.json" "$WORK/01-rep-tree-res.json" -- post /prod-api/report/listTree -c application/json

# 1b. 查询画布列表与过滤器列表（确认名称不冲突并核对可复用模板）
printf '%s\n' '{"pageNum":1,"pageSize":20}' > "$WORK/02-scr-list-req.json"
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" "$WORK/02-scr-list-req.json" "$WORK/02-scr-list-res.json" -- post /prod-api/screen/list -c application/json
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" "$WORK/02-scr-list-req.json" "$WORK/03-flt-list-res.json" -- post /prod-api/filter/list -c application/json
```

---

## 三、步骤 2：分阶段创建并逐次回读

```shell
# 2a. 新建过滤器（DvFilter）并回读 filterId
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" "$WORK/04-flt-save-req.json" "$WORK/04-flt-save-res.json" -- post /prod-api/filter/save -c application/json
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" - "$WORK/04-flt-rb.json" -- get "/prod-api/filter/get/<filterId>"

# 2b. 逐条新建筛选项（DvFilterItem：如 timekey / yykey / kskey，设置 parentItemCode 与 modelCode）并回读列表
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" "$WORK/05-item-save-req.json" "$WORK/05-item-save-res.json" -- post /prod-api/filter/item/save -c application/json
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" - "$WORK/05-item-rb.json" -- get "/prod-api/filter/item/list/<filterId>/0"

# 2c. 新建画布（DvScreen，config 保持合法 JSON 字符串）并回读 screenId
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" "$WORK/06-scr-save-req.json" "$WORK/06-scr-save-res.json" -- post /prod-api/screen/save -c application/json
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" - "$WORK/06-scr-rb.json" -- get "/prod-api/screen/get/<screenId>"

# 2d. 新建报表（DvReport：绑定 parentId、reportName、screenIds="<screenId>"、linkFilterId="<filterId>"、renderType）并回读
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" "$WORK/07-rep-save-req.json" "$WORK/07-rep-save-res.json" -- post /prod-api/report/save -c application/json
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" - "$WORK/07-rep-rb.json" -- get "/prod-api/report/get/<reportId>"
```
- 后续往画布编排组件与联动时，转入 [画布与组件研发 SOP](canvas-and-component.md) 使用 `POST /prod-api/screen/saveAllInfo` 维护。
- **发布/公开门禁**：`POST /prod-api/screen/setPublic/{screenId}/{type}` 影响画布访问权限，未经明确授权默认保持非公开，严禁私自设为公开。

---

## 四、步骤 3：L4 浏览器端到端验收
1. 打开新建报表地址 `/report/container/show/<reportId>`，确认页面可加载、无 401/404/JS 报错；
2. 核对过滤器默认值、下拉选项与级联联动正常；
3. 核对画布组件绑定、数值计算（L2/L3）与单位格式显示准确。
