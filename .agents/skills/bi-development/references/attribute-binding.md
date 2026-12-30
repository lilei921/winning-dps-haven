# 公共属性、字典与资源发现绑定（研发前必查，严禁猜 ID）

BI 环境中业务域、字典项、事实表、医院维度、公共口径与数据源 ID 均随部署环境变化。新建或修改对象前，必须通过 `bi-api-service` 实时查询并绑定字符串 ID，禁止复用文档或历史环境样本 ID。本页 1–4 节共 15 项只读查询接口均已于 2026-12-28 在 `172.17.1.163:8090` **真机实测 PASS**。

> 会话前提：已通过 `bi-auth.mjs session`（或免验证码环境 `login`）取得 `$BI_SESSION`，并经 `bi-auth.mjs verify "$BI_SESSION"` 确认目标环境、用户与机构；工作目录 `$WORK` 为独立私有目录，每次响应输出使用新文件名。

## 1. 业务域 / 部门域树（Metric 服务）

```shell
# 业务域三级树（domainType=6 → 业务域 businessDomainId / 业务场景 businessSceneId / 业务活动 businessActivityId）
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" - "$WORK/attr-domain-biz.json" -- get "/prod-api/appIndicator/domain/queryList?domainType=6"

# 部门域树（domainType=2 → deptDomainId）
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" - "$WORK/attr-domain-dept.json" -- get "/prod-api/appIndicator/domain/queryList?domainType=2"
```
- 递归遍历 `data[].children`，绑定节点字符串 `id`（不要用 `code` 充当域 ID）。

## 2. 指标核心字典（Server 服务，严防 `dictName`/`dictValue` 方向坑）

```shell
# 按需替换 <dictType> 查询，每次使用不同输出文件名
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" - "$WORK/attr-dict-unit.json" -- get "/prod-api/dict/data/type/indicator_unit"
```

| `dictType` | 用途 | 保存字段映射与真机实测方向（2026-12-28 全 8 项 PASS） |
| --- | --- | --- |
| `measure_obj` | 度量对象（30 条） | 正向：`dictName="PAT"`（编码）、`dictValue="患者"`（名称）→ 分别映射 `measureObjCode` / `measureObjName` |
| `measure_way` | 度量方式（12 条） | 正向：`dictName="CNT"`（编码）、`dictValue="求和"`（名称）→ 分别映射 `measureWayCode` / `measureWayName` |
| `indicator_unit` | 指标单位（46 条） | 保存主表必传字符串 `dictId` → `indicatorUnitDictId` 与显示文本 `dictValue` → `indicatorUnitDictValue`（如 `"%"`/`"元"`） |
| `indicator_nature_time_of_period` | 时期性质时间汇总方式（1 条） | 正向：`dictName="ACC"`（编码）、`dictValue="累计值"` → 传 `dictName` 到 `timeSumWayCode` |
| `indicator_nature_time_of_point` | 时点性质时间汇总方式（6 条） | 正向：`dictName="AVG"`/`"EOP"`（编码）、`dictValue="平均值"` → 传 `dictName` 到 `timeSumWayCode` |
| `evaluation_type` | 指标评价导向（3 条） | **反向坑点**：`dictName="逐步降低"`（中文）、`dictValue="2"`（编码）→ `dictId` → `evaluationDictId`、`dictValue` → `evaluationDictValue` |
| `supplement_frequency` | 补录频率（3 条） | **反向坑点**：`dictName="年度"`（中文）、`dictValue="year"`（编码），务必按实际返回核实 |
| `supplement_rule` | 补录规则（6 条） | **反向坑点**：`dictName="时间不可累加&院区可累加"`（中文）、`dictValue="1"`（编码）→ `dictId` → `supplementRuleId`、`dictValue` → `supplementRuleValue` |

## 3. 事实表、原子指标、医院维度与维度映射（Metric 服务）

```shell
# 事实表清单（tableName + sm 表说明）
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" - "$WORK/attr-fact-tables.json" -- get /prod-api/appIndicator/queryFactTableList

# 原子指标列表（派生/复合指标引用父指标或原子口径前查）
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" - "$WORK/attr-atoms.json" -- get /prod-api/appIndicator/v2/queryAtomIndicatorList

# 医院/院区维度列表（hospitalKey / hospScopeKey / hospitalNo）
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" - "$WORK/attr-hospitals.json" -- get /prod-api/appIndicator/dimHospital/list

# 维度映射分页清单（dimTable / dimKey / dimCode / dimName / nextDimKey）
printf '%s\n' '{"pageNum":1,"pageSize":200,"queryParams":{"ORDER_createTime_desc":"1","F_dimMemo_like":""}}' > "$WORK/attr-dim-req.json"
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" "$WORK/attr-dim-req.json" "$WORK/attr-dim-res.json" -- post /prod-api/appIndicator/appDimMapping/pageList -c application/json
```

## 4. 公共口径与系统配置（Metric / Server 服务）

```shell
# 全部被引用公共口径清单（已真机实测 PASS）
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" - "$WORK/attr-pub-calibers.json" -- get /prod-api/appIndicator/appCaliberPublic/getAllRefPublicCaliber

# 系统开关/配置核查（如 new.indicator.logic、system.multiOrg.enabled）
printf '%s\n' '{"configKeys":["new.indicator.logic","system.multiOrg.enabled"]}' > "$WORK/attr-cfg-req.json"
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" "$WORK/attr-cfg-req.json" "$WORK/attr-cfg-res.json" -- post /prod-api/sys/config/configKeys -c application/json
```

## 5. 数据源列表（Server 服务 — 强安全脱敏警告）

```shell
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" - "$WORK/attr-ds-raw.json" -- post /prod-api/dvDataSource/listAll
```
- **安全红线**：历史实测响应包含明文数据库 `username` 与 `password`！仅用本地脚本从 `$WORK/attr-ds-raw.json` 提取 `dsId`、`name`、`type` 字段后立即删除或严格私有留存，**严禁将原始响应打印到对话或提交共享 Git**。
