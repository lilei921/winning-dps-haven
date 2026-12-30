# 流程：修改已有指标与口径明细

> 适用场景：定向修改已有指标的元数据（名称/描述/备注/单位/分类）或口径逻辑（事实表/度量/维度/过滤/公式），并确保未涉及配置零丢失。<br>
> 会话前提：已取得 `$BI_SESSION`、完成 `bi-auth.mjs verify "$BI_SESSION"` 且已获得目标环境与目标指标的**显式修改授权**；工作目录 `$WORK` 为独立私有目录。<br>
> 核实状态：基线回读、ZIP 导出备份、主表定向更新（保留原口径）以及**既有口径明细更新**（携带原 `detailId` 更新维度并核实 `detailId` 不变）均已**真机实测 PASS**（2026-12-28）。

---

## 一、步骤 1：拍基线与强制导出备份（修改前必做）

```shell
# 1a. 拉取修改前完整详情作为基线
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" - "$WORK/01-before-detail.json" -- get "/prod-api/appIndicator/v2/queryIndicatorDetailByBusinessCode?indicatorBusinessCode=<businessCode>"

# 1b. 导出原生 ZIP 备份（已真机实测 PASS，含 7 类可读 JSON 及依赖指标）
printf '%s\n' '{"indicatorBusinessCodes":["<businessCode>"]}' > "$WORK/02-backup-req.json"
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" "$WORK/02-backup-req.json" "$WORK/02-backup.zip" -- post /prod-api/appIndicator/v2/exportIndicatorBatch -c application/json
```
- 校验 `$WORK/02-backup.zip` 非空且文件头为 ZIP（`504b0304`）。
- 记录基线关键身份：`id`（数据库主键）、`indicatorId`、`indicatorBusinessCode`、`caliberDefineList[].caliberCode`、`caliberDetailList[].detailId`、`updateTime`。

---

## 二、按修改范围分流执行（严禁直接重放查询响应）

### 场景 A：仅修改指标主表信息（备注/描述/名称/小数位/单位等，已真机实测 PASS）
- 从基线详情映射构造 `$WORK/03-update-main.json`（参考 [新建指标 SOP](create-indicator.md) 的主表字段表）：
  - **必传数据库主键 `id`**（来自 `01-before-detail.json` 的 `data.id`，不是 `indicatorId`）；
  - 保留所有未修改主表字段，**不传 `detailList`**；
  - 核实 `indicatorUnitDictId`、`evaluationDictId` 与字典一致，不留空导致覆盖清空。
```shell
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" "$WORK/03-update-main.json" "$WORK/03-update-main-res.json" -- post /prod-api/appIndicator/v2/saveIndicatorInfo -c application/json
```
- **真机实测确认**：仅调 `saveIndicatorInfo` 更新主表时，原有 `caliberCode`、`detailId` 与 `factTable`/`factMeasure`/`dimension` 等口径明细**全部原样保留**。

### 场景 B：修改口径明细（事实表/度量/维度/过滤/公式/增删明细段，已真机实测 PASS）
- 若同时修改主表与口径，先执行场景 A，再串行执行本步；若仅改口径，直接执行本步：
- 组装 `$WORK/04-update-cal.json`：
  - `indicatorId`：传 `data.indicatorId`（如 `HSI08080000032`）；
  - `detailList[]`：保留既有明细的 `detailId` 与 `caliberCode`（更新，真机实测回读后 `detailId` 保持原值且新维度精准生效）或置空 `""`（新增分段）；复合指标须保留 `indicatorCaliberType: 2` 且 `dependIndexJson`/`sqlConfigJson` 保持 **JSON 字符串**；
  - `deletedDetailIds`：仅在明确需要删除某条明细段时填入其 `detailId` 数组，否则传 `[]`。
  - 注：复合指标编辑态若前端首跳需校验公式，先按目标版本核实是否需在主表一并带 `detailList`。
```shell
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" "$WORK/04-update-cal.json" "$WORK/04-update-cal-res.json" -- post /prod-api/appIndicator/v2/saveCaliberDetail -c application/json
```

---

## 三、步骤 3：L1 回读对比与变更影响复验

```shell
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" - "$WORK/05-after-detail.json" -- get "/prod-api/appIndicator/v2/queryIndicatorDetailByBusinessCode?indicatorBusinessCode=<businessCode>"
```
逐项核对 `01-before-detail.json` vs `05-after-detail.json`：
1. `id`、`indicatorId`、`indicatorBusinessCode` 未变化；
2. 目标修改字段已精准生效；
3. 未修改的主表属性、口径编码 `caliberCode`、`detailId`、事实表/度量/维度/公式字符串无意外清空或类型漂移；
4. 若修改了公式、过滤条件、单位或小数位，必须转入 [原生计算、试算与独立验数 SOP](calc-and-verify.md) 完成 L2 + L3 验数；若影响可见报表展示，补充 L4 浏览器核验。

---

## 四、异常回滚参考（契约已核对，操作须显式授权）
Metric 2026-12-28 契约提供指标变更日志比对与恢复接口，需回滚时先只读预览再执行：
- 变更比对：`POST /prod-api/appIndicator/appIndicatorLog/compare`
- 恢复预览：`POST /prod-api/appIndicator/appIndicatorLog/restore/preview`
- 执行恢复：`POST /prod-api/appIndicator/appIndicatorLog/restore/execute`（高危写操作，须授权）
- 也可基于步骤 1 备份的 `$WORK/02-backup.zip` 与基线 JSON 人工核对还原。
