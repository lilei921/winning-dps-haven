# odsgen：ODS 生成器 v2（Phase 1）

独立包，使用 `sqlglot` 解析 SQL；目标是从指标血缘生成最小 ODS 查询。当前实现 **T1 flag 计数**，作为 Phase 1 核心。

## 当前能力

- 解析 HDW SQL：`SUM(CASE WHEN <table>.<flag> = '<true>' THEN 1 ELSE 0 END)`；
- 从一个 `FlagSource`（base 表、键、时间字段、删除标志、flag CTE）生成：
  - 1 个 `FLAG` CTE；
  - 1 个最终 `SUM(CASE ...) AS ODS_VALUE`；
  - 默认 15~40 行。
- 支持从现有 ODS 引导（bootstrap）：提取自包含的 flag CTE、base 表、JOIN 键、时间/删除条件；
- 静态校验：sqlglot 解析、`ODS_VALUE`、禁止 `SELECT *`、行数上限。

## 使用

### 单指标 CLI

```bash
.venv/bin/python -m app.script_runtime.odsgen.cli \
  --detail "runtime_data/env/env-4108/input/质量指标/呼吸内科专业医疗质量控制指标15-skills/呼吸内科专业医疗质量控制指标15-skills_指标四层脚本明细.csv" \
  --code HSI03032374_1 \
  --output output/odsgen_demo/HSI03032374_1.sql
```

### Phase 2a：从 source_sql 直接解析 flag（可选）

```bash
.venv/bin/python -m app.script_runtime.odsgen.cli \
  --detail "..._指标四层脚本明细.csv" \
  --code HSI03032374_1 \
  --source-sql-file "runtime_data/env/env-4108/source_sql/datafactory_old_job/呼吸内科专业_60__RESP_QCTAG_INP_ENC_sql_scripts.md"
```

Phase 2a 支持自包含 flag CTE；Phase 2b 增加 `_MAIN` 折叠：

- `_MAIN` 是 `inpatient_encounter` 上的 SELECT（只有 LEFT JOIN + 增量 WHERE）时，替换为 `BASE_KEYS`；
- `_MAIN` 是 `*_00_KEY` 的 UNION 时，同样替换为 `BASE_KEYS`；
- 递归保留 flag CTE 的临时表依赖，并裁掉未使用的 flag 列。

Phase 2c 增加 `_99_FINAL` 最终投影抽取：

- 从 `_99_FINAL` 找 flag 表达式及其 `WHERE` 引用的 alias；
- 只保留这些 alias 的 JOIN；
- 递归解析其临时链；
- 用 `_01_BASE` 作为过滤后的 BASE；
- 最终 `JOIN` flag，保持空集 NULL 语义。

真实结果：`HSI03032374_1` 46 行；`HSI03033283_1` **154 行**（旧 ODS 385 行 / 旧链路 1,693 行）。感染复合 flag 仍回退。

Phase 2d 增加：

- 复刻 `TARGET_ROWS` 的 `ROW_NUMBER` 去重（按 `SOURCE_ENCOUNTER_ID` + `SOURCE_HOSPITAL_SOID`，`CREATED_AT/MODIFIED_AT DESC`）；
- 复合 flag（`AND` 多个等值条件）解析；
- 自动定位 source_sql 文件并接入 `--ods-generator v2`：`HSI03033283_1` 已从 385 行降到 **166 行**；
- 单测 15 项。

仍有限制：
- Phase 2e 已补齐去重键 `SOURCE_ENCOUNTER_ID + SYS_SOID + HOSP_SCOPE_SOID`；
- Phase 2e 增加 INSERT 列清单的位置别名推断；感染复合 flag 已能生成 362 行并通过 sqlglot；执行时命中源 SQL 自带正则的 `invalid repetition count(s)`，且旧 ODS 本身语法错误，无法对值；
- 未做非空数据的新旧数值比对；未应用到生产。
- key 比较统一 `CAST(... AS VARCHAR)`，避免 text/numeric 混用；
- 自动规范化正则量词（`{0, 25}` → `{0,25}`），修复旧 ODS 在真实数据上的 `invalid repetition count(s)`；
- Phase 2f 合成数据验收：`HSI03033283_1` 新版 1，旧版（修正量词后）1。

### 批量重生成（可选 v2）

```bash
.venv/bin/python scripts/regenerate_ods_only.py \
  ... \
  --canvas 呼吸内科专业医疗质量控制指标15-skills \
  --indicator-code HSI03032374_1 \
  --ods-generator v2
```

`--ods-generator` 取值：

- `legacy`（默认）：完全走现有生成器；
- `shadow`：v2 生成候选但保留 Legacy，仅打印行数对比；
- `v2`：v2 成功则替换 ODS，失败自动回退 Legacy。

服务端/其它调用方可设置 `ods_generator` 配置为 `v2`/`shadow`；缺省即 `legacy`。

## 代码结构

| 文件 | 作用 |
|---|---|
| `model.py` | `HdwMetric`/`FlagSource`/`OdsRequest`/`OdsResult` |
| `parser.py` | HDW SQL → flag 计数形态 |
| `catalog.py` | `SourceCatalog`；从现有 ODS 引导 flag 来源 |
| `planner.py` | T1 计划：measure、JOIN、WHERE |
| `emitter.py` | 最小 SQL 输出 |
| `validate.py` | sqlglot/静态校验 |
| `pipeline.py` | `generate` / `generate_from_ods` |
| `adapter.py` | 给现有生成器的 `v2`/`shadow` 适配 |
| `cli.py` | 单指标命令行 |

## 限制（Phase 1）

- 只支持**单个等值 flag 条件**；嵌套 CASE、`AND/OR` 复合条件回退（如 `HSI03033283_1` 会回退）；
- bootstrap 要求 flag CTE **自包含**（不引用其它 CTE）；引用 `_MAIN`/链式 CTE 的长脚本回退；
- 最终 `FROM` 必须是**真实表**，不能是 `TARGET_ROWS` 等 CTE；
- Phase 2a 的 source_sql 解析已实现，但真实数据所有 flag CTE 都依赖 `tmp.*`，暂不可用；Phase 2b 需要临时链解析 + `_MAIN` 增量 UNION 折叠证明；
- 仅静态校验，未做执行对值；生产启用 `v2` 前应抽样执行旧/新 SQL 对值。

## 测试

```bash
.venv/bin/python -m pytest tests/test_odsgen.py -q
```

覆盖（16 项）：HDW 解析、T1 生成、bootstrap、缺映射回退、非 flag 形态拒绝、`SELECT *` 校验、适配器模式、catalog 前置校验。
