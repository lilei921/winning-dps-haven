# 流程：公共口径查询、影响评估与维护

> 适用场景：查询已有公共口径（`PublicCaliber`）、反查全部引用指标与加工、预览公共口径 SQL 及获准维护。<br>
> 会话前提：已取得 `$BI_SESSION` 并执行 `bi-auth.mjs verify "$BI_SESSION"`；工作目录 `$WORK` 为独立私有目录。<br>
> 核实状态：`getAllRefPublicCaliber`、`getDetail/{id}`、`getPublicRef/{id}` 与 **`previewSql`** 均已**真机实测 PASS**（2026-12-28）；`save` 已对照最新 OpenAPI 契约核对，写操作须显式授权。

---

## 一、步骤 1：查询公共口径与反查全部引用方（已真机实测 PASS）

```shell
# 1a. 获取所有被引用的公共口径清单（真机实测返回 665 条，含 id、pubCaliberCode、caliberName）
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" - "$WORK/01-pub-all.json" -- get /prod-api/appIndicator/appCaliberPublic/getAllRefPublicCaliber

# 1b. 查询目标公共口径完整详情（返回 pubCaliberCode、caliberDesc、timeField、resultCol、tableFromList、conditionList、pubCaliberSql 等）
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" - "$WORK/02-pub-detail.json" -- get "/prod-api/appIndicator/appCaliberPublic/getDetail/<id>"

# 1c. [修改前必查] 反查全部引用关系（真机样本返回 27 处引用）
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" - "$WORK/03-pub-refs.json" -- get "/prod-api/appIndicator/appCaliberPublic/getPublicRef/<id>"
```
- **共享变更门禁**：修改前必须列出 `03-pub-refs.json` 中所有受影响的指标和加工表，评估变更是否会波及无关业务口径；若仅某个指标需要特殊逻辑，应在指标自身口径中处理，**不得直接改动共享公共口径**。

---

## 二、步骤 2：按 `PublicCaliberReq` 组织候选配置并预览 SQL（`previewSql` 已真机实测 PASS）

> **真机路径避坑**：查询公共口径详情必须使用 `GET /prod-api/appIndicator/appCaliberPublic/getDetail/{id}`（不要猜 `get/{id}`，真机实测报 `[ES0099404]功能缺失`）；其返回的 `data` 可直接作为 `previewSql` 的输入基线并产出完整可执行 SQL 字符串。

`PublicCaliberReq`（19 字段）关键结构（完整字段可用 `bi-catalog.mjs inspect metric post /prod-api/appIndicator/appCaliberPublic/save` 查看）：
- 身份与分类：`id`、`parentId`、`pubCaliberCode`、`caliberName`、`caliberPublicType`、`pubCaliberType`、`configModule`、`noteType`、`viewFlag`、`isConfirm`
- 表与字段：`baseTableName`、`dependTableList[]`、`timeField`、`primaryFieldConfig`、`resultCol`、`resultColDesc`、`caliberDesc`
- 条件与扩展：
  - `conditionList[]`（`PublicCaliberConditionReq`：`condition`、`depends`、`dependsDesc`、`expressionField`、`expressionFieldDesc`、`operator`、`targetValue`、`targetValueDesc`、`type`）
  - `extendList[]`（`PublicCaliberExtendReq`）

```shell
# SQL 预览（先核实是否仅生成 SQL 或会执行查询）
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" "$WORK/04-pub-req.json" "$WORK/04-pub-preview.json" -- post /prod-api/appIndicator/appCaliberPublic/previewSql -c application/json
```
- 检查生成 SQL 的基础表、关联条件、过滤谓词、时间字段与空值处理是否与业务规则一致。

---

## 三、步骤 3：保存、L1 回读与多指标回归验证

```shell
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" "$WORK/04-pub-req.json" "$WORK/05-pub-save.json" -- post /prod-api/appIndicator/appCaliberPublic/save -c application/json

# 立即回读确认保存结果
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" - "$WORK/06-pub-after.json" -- get "/prod-api/appIndicator/appCaliberPublic/getDetail/<id>"
```
1. 对比 `02-pub-detail.json` 与 `06-pub-after.json`，确认 `id`、`pubCaliberCode`、`baseTableName` 及未变条件全部保留。
2. 从 `03-pub-refs.json` 中选取**多个代表性引用指标**，按 [原生计算、试算与独立验数 SOP](calc-and-verify.md) 执行 L2 计算与 L3 独立 SQL 核对，不能只验一个指标。

---

## 四、高危 GET 接口禁区（严禁误调）
- `GET /prod-api/appIndicator/appCaliberPublic/delete/{id}`（删除公共口径）
- `GET /prod-api/appIndicator/appCaliberPublic/generateViewSql`（生成视图，有写副作用）
- `GET /prod-api/appIndicator/appCaliberTableScript/execScript`（执行脚本）
- `GET /prod-api/appIndicator/appCaliber/common/deleteTempTableIndex`（删除临时表索引）
- 已知源契约路径参数缺陷：`GET /api/v1/appIndicator/appCaliberPublic/getOtherData/` 无占位符，勿盲目调用。
