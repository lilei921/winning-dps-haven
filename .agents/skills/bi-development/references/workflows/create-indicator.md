# 流程：新建指标（按类型分流：原子 / 派生 / 复合）

> 适用场景：在新指标体系下从零新建原子、派生或复合指标并完成 L1 回读核验。<br>
> 会话前提：已取得 `$BI_SESSION` 并执行 `bi-auth.mjs verify "$BI_SESSION"` 确认目标环境、机构与**显式写入授权**；工作目录 `$WORK` 为独立私有目录。<br>
> 核实状态：原子、派生、复合**三类指标**的两段串行保存（`v2/saveIndicatorInfo` → `v2/saveCaliberDetail`）、回读与 `v2/deleteIndicatorByBusinessCode` 清理均已**真机实测 PASS**（2026-12-28，基线指标数精准恢复 `32`）。

---

## 一、先选定指标类型（严禁混用配置）

| 类型 | `indicatorType` | 核心区别 | 核实状态 |
| --- | --- | --- | --- |
| **1. 原子指标** | `0` | 无父指标（`parentBusinessCode: ""`）；口径明细绑定物理事实表 `factTable`、`factMeasure`、`dimension` | **已真机实测 PASS** |
| **2. 派生指标** | `1` | `parentBusinessCode` 必填所选原子指标业务编码；口径明细在原基础上追加过滤/公共条件（7 个 `@` 分隔并行字符串）；**首次新增严禁携带父原子指标的 `detailId`** | **已真机实测 PASS** |
| **3. 复合指标** | `2` | `compositeType` 指定运算类型；口径明细须带 `indicatorCaliberType: 2`（历史 `supplementType: null` 原样保留）、`dependIndex`（口径编码表达式）、`dependIndexStr`、`dependIndexJson`（JSON 字符串） | **已真机实测 PASS** |

---

## 二、前置：实时查询环境绑定属性（不猜 ID）

先按 [公共属性与资源绑定](../attribute-binding.md) 实时获取并确认：
1. 三级业务域：`businessDomainId`、`businessSceneId`、`businessActivityId`（`domainType=6`）与 `deptDomainId`（`domainType=2`）
2. 字典绑定：`measureObjCode`/`measureObjName`、`measureWayCode`/`measureWayName`、`indicatorUnitDictId`/`indicatorUnitDictValue`（必查 `indicator_unit`）、`evaluationDictId`/`evaluationDictValue`、`timeSumWayCode`（传编码 `dictName`）
3. 口径依赖：原子/派生核对 `factTable`、`factMeasure`、`dimension`；派生核对 `parentBusinessCode`；复合核对依赖指标的 `caliberCode`
4. 防重检查：用 `queryIndicatorList` 确认拟用的 `indicatorBusinessCode` 与 `indicatorName` 在目标环境不存在（重复会触发业务拒绝）。

---

## 三、核心协议：两段串行保存（真机实测必守规则）

> **真机实测大坑**：首次调用 `POST /prod-api/appIndicator/v2/saveIndicatorInfo` 时**不要把 `detailList` 混入主表请求**（真机实测传 `detailList` 触发 `11052: 系统繁忙`）。必须按前端真实逻辑分两段串行提交：
> 1. **第一段**：`POST /prod-api/appIndicator/v2/saveIndicatorInfo`（仅主表字段，不含 `id`）→ 返回新生成的 **`indicatorId`**（如 `"HSI08080000034"`）；
> 2. **第二段**：`POST /prod-api/appIndicator/v2/saveCaliberDetail`（`{ indicatorId, detailList, deletedDetailIds: [] }`）→ 落库口径明细。

### 步骤 1（第一段）：保存指标主表（已真机实测 PASS 的最小骨架）
组装 `$WORK/01-main-req.json`（所有雪花 ID 为字符串，省略 `id`）：
```json
{
  "indicatorType": 0,
  "businessDomainId": "<businessDomainId>",
  "businessSceneId": "<businessSceneId>",
  "businessActivityId": "<businessActivityId>",
  "indicatorBusinessCode": "<唯一指标业务编码>",
  "parentBusinessCode": "",
  "measureObjCode": "<如 ITM>",
  "measureObjName": "<如 项目>",
  "measureWayCode": "<如 CNT>",
  "measureWayName": "<如 计数>",
  "indicatorNatureCode": "time_of_point",
  "timeSumWayCode": "MAX",
  "indicatorName": "<唯一显示名称>",
  "indicatorBusinessName": "<唯一业务名称>",
  "indicatorDescribe": "<业务口径描述>",
  "haveDecimal": 1,
  "decimalDigit": 2,
  "percentType": 1,
  "indicatorUnitDictId": "<从 indicator_unit 字典查得的 dictId>",
  "indicatorUnitDictValue": "<如 次>",
  "evaluationDictId": "<从 evaluation_type 字典查得的 dictId>",
  "evaluationDictValue": "<如 2>",
  "yearonyearAlgorithm": 0,
  "director": "<负责人>",
  "deptDomainId": "<deptDomainId>",
  "remark": "<四段式业务逻辑/备注>",
  "indicatorStatus": 0,
  "createSource": "系统",
  "compositeType": 1
}
```
```shell
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" "$WORK/01-main-req.json" "$WORK/01-main-res.json" -- post /prod-api/appIndicator/v2/saveIndicatorInfo -c application/json
```
- 校验退出码 `0`、`success === true`，并从 `data` 提取新生成的 **`indicatorId`**。

### 步骤 2（第二段）：串行保存口径明细（已真机实测 PASS）
组装 `$WORK/02-cal-req.json`（原子指标骨架；派生指标在 7 个 `@` 分隔过滤字段填筛选条件且 **`detailId` 必须留空 `""`**；复合指标填 `dependIndex`、`dependIndexStr`、`dependIndexJson`）：
```json
{
  "indicatorId": "<步骤1返回的 indicatorId>",
  "detailList": [
    {
      "detailId": "",
      "configMode": 0,
      "calculationType": 1,
      "factTable": "<如 ads_bld_disch_pat_anal_d>",
      "factTableLabel": "",
      "dimension": "hospital_key,time_key",
      "factMeasure": "<度量列名>",
      "dimKey": "",
      "sqlWhere": "",
      "dimTableKj": "",
      "dimTableName": "",
      "sm": "",
      "dimFilterType": "",
      "dimKeyMap": "",
      "caliberStartTime": "",
      "caliberEndTime": "",
      "isSupplement": 0,
      "supplementType": 0,
      "supplementSqlText": "",
      "supplementFrequencyId": "",
      "supplementFrequencyValue": "",
      "supplementRuleId": "",
      "supplementRuleValue": ""
    }
  ],
  "deletedDetailIds": []
}
```
```shell
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" "$WORK/02-cal-req.json" "$WORK/02-cal-res.json" -- post /prod-api/appIndicator/v2/saveCaliberDetail -c application/json
```
- **过滤条件编码规则（源自前端 `buildDetailFromCaliber`）**：多条普通/公共过滤条件分别拼接为 7 个 `@` 分隔的并行字符串（`dimKey`、`sqlWhere`、`dimTableKj`、`dimTableName`、`sm`、`dimFilterType`、`dimKeyMap`）。

---

## 四、步骤 3：L1 强制回读校验与后续验证

```shell
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" - "$WORK/03-readback.json" -- get "/prod-api/appIndicator/v2/queryIndicatorDetailByBusinessCode?indicatorBusinessCode=<indicatorBusinessCode>"
```
1. 核实 `success === true` 且生成了真实数据库主键 `id`、`indicatorId`、`caliberDefineList[0].caliberCode`、`caliberDetailList[0].detailId`。
2. 核实 `factTable`、`factMeasure`、`dimension`、`remark`、`indicatorDescribe` 与输入完全一致。
3. **真机已知行为**：即使主表提交 `indicatorStatus: 0`，串行保存口径明细后服务端回读 `indicatorStatus` 实测会自动变为 `1`，须记录并在任务要求草稿态时另行核对状态接口。
4. 涉及有效数据校验时，继续按 [原生计算、试算与独立验数 SOP](calc-and-verify.md) 执行 L2 + L3 验收。

### 临时测试指标清理（仅限明确授权的临时指标，已真机实测 PASS）
```shell
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" - "$WORK/04-del-res.json" -- get "/prod-api/appIndicator/v2/deleteIndicatorByBusinessCode?indicatorBusinessCode=<testCode>"
# 回读核实彻底消失且总指标数恢复基线
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" - "$WORK/05-del-check.json" -- get "/prod-api/appIndicator/v2/queryIndicatorDetailByBusinessCode?indicatorBusinessCode=<testCode>"
```
