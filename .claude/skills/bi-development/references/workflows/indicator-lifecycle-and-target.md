# 流程：指标复制、发布上下线、年度目标值与补录配置

> 适用场景：基于现有指标快速复制衍生指标、调整指标发布/停用状态、查询与维护全院年度目标值及维度补录配置。<br>
> 会话前提：已取得 `$BI_SESSION` 并执行 `bi-auth.mjs verify "$BI_SESSION"`；工作目录 `$WORK` 为独立私有目录。<br>
> 核实状态：`appSupplementDimConfig/list`（6 条）已**真机实测 PASS**（2026-12-28），`getIndicatorTargetListNew` 已实测触达后端校验（必填时间参数，缺省报 `时间参数不能为空`）；其余接口与请求模型已对照 2026-12-28 最新 Metric OpenAPI 契约核对，写操作须显式授权与回读核验。

---

## 一、指标复制与状态发布/上下线

操作前先用 `bi-catalog.mjs inspect metric post /prod-api/appIndicator/copyIndicatorInfo` 与 `updateIndicatorStatus` 核对精确字段：

```shell
# 1a. 复制指标（CopyIndicatorReq：指定源指标、目标类型与分类，避免手抄大字段）
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" "$WORK/01-copy-req.json" "$WORK/01-copy-res.json" -- post /prod-api/appIndicator/copyIndicatorInfo -c application/json

# 1b. 修改指标状态（AppIndicatorStatusReq：草稿/启用/停用切换，须先确认目标环境状态枚举与上线影响）
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" "$WORK/02-status-req.json" "$WORK/02-status-res.json" -- post /prod-api/appIndicator/updateIndicatorStatus -c application/json

# 1c. L1 回读核验
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" - "$WORK/03-after-detail.json" -- get "/prod-api/appIndicator/v2/queryIndicatorDetailByBusinessCode?indicatorBusinessCode=<businessCode>"
```

---

## 二、全院年度目标值配置（`appTargetValueY`）

```shell
# 2a. 查询目标值设置维度与已有目标值列表
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" - "$WORK/10-target-dim.json" -- get "/prod-api/appIndicator/appTargetValueY/getDimMapping/<type>"
printf '%s\n' '{"pageNum":1,"pageSize":20}' > "$WORK/11-target-list-req.json"
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" "$WORK/11-target-list-req.json" "$WORK/11-target-list-res.json" -- post /prod-api/appIndicator/appTargetValueY/getIndicatorTargetListNew -c application/json

# 2b. 获准新增目标指标与保存目标值
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" "$WORK/12-target-add-req.json" "$WORK/12-target-add-res.json" -- post /prod-api/appIndicator/appTargetValueY/batchSaveTargetIndicators -c application/json
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" "$WORK/13-target-save-req.json" "$WORK/13-target-save-res.json" -- post /prod-api/appIndicator/appTargetValueY/saveTargetValue -c application/json
```
- 验收要求：保存后回读 `getIndicatorTargetListNew`，并在绑定该指标的报表卡片上核对 `paraCal` 返回的 `targetValue`、`targetUnit` 与 L4 展示一致。

---

## 三、维度补录配置与补录数据查询（`appSupplementDimConfig` / `appSupplementDimValueY`）

```shell
# 3a. 查询补录维度配置列表与单条详情
printf '%s\n' '{"pageNum":1,"pageSize":20}' > "$WORK/20-sup-list-req.json"
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" "$WORK/20-sup-list-req.json" "$WORK/20-sup-list-res.json" -- post /prod-api/appIndicator/appSupplementDimConfig/list -c application/json
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" - "$WORK/21-sup-detail.json" -- get "/prod-api/appIndicator/appSupplementDimConfig/querySupplementConfigById/<id>"

# 3b. 获准保存补录维度配置（DimSupplementConfigReq）
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" "$WORK/22-sup-save-req.json" "$WORK/22-sup-save-res.json" -- post /prod-api/appIndicator/appSupplementDimConfig/save -c application/json

# 3c. 查询年度补录值列表与完成情况（只读核查）
printf '%s\n' '{"pageNum":1,"pageSize":20}' > "$WORK/23-sup-val-req.json"
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" "$WORK/23-sup-val-req.json" "$WORK/23-sup-val-res.json" -- post /prod-api/appIndicator/appSupplementDimValueY/list -c application/json
```
- **高危与权限红线**：
  - `GET /prod-api/appIndicator/appSupplementDimConfig/delete/{id}` 与 `GET /prod-api/appIndicator/appSupplementDimAlterRule/delete/{id}` 为**带删除副作用的 GET**，严禁误调；
  - 补录审核流（`submitAudit`、`submitAllAudit`、`cancelAudit`）涉及业务审批，**未经业务方显式授权严禁代为提交或撤销审核**。
