# HDW FLAG 原子语义标准层

来源文件：`C:\Users\Administrator\Desktop\HDW_FLAG_原子语义.csv`  
生成时间：`2026-06-14T00:43:48`

## 用途

该知识库来自 `HDW_FLAG_原子语义.csv`，作为后续所有专业 FLAG 校验修复的“原子语义标准层”。它用于解释每个 HDW `*_FLAG` 字段的业务对象、判定主题、取值类型、数据来源、原子判断条件和脚本判定逻辑。

使用它时要注意：本知识库定义“应该如何判定”，但不单独证明 SQL 可执行。生成或修复 SQL 前，仍必须结合 ODS schema manifest、ODS 字段结构、业务系统数据字典和实际数据库样本确认来源已落地。

## 文件说明

- `hdw_flag_atomic_semantics.rows.jsonl`：逐 FLAG 原子语义明细，一行一个字段。
- `hdw_flag_atomic_semantics.table_index.json`：按表名索引字段语义。
- `hdw_flag_atomic_semantics.field_index.json`：按 `table.field` 精确反查原子语义和脚本判定逻辑。
- `hdw_flag_atomic_semantics.semantic_key_index.json`：按原子语义键反查，例如 `业务对象`、`判定主题`、`数据来源`、`判定逻辑`。
- `metadata.json`：规模、覆盖范围、逻辑模式分布和与 HDW 目标结构的重合情况。

## 规模

- FLAG 行数：2461
- 业务域数量：45
- 表数量：184
- 表字段数量：2345
- FLAG 字段数量：2461

## 校验修复使用顺序

1. 根据目标表和 FLAG 字段读取 `hdw_flag_atomic_semantics.field_index.json`。
2. 对照 `atomic_semantics` 和 `script_judgement_logic` 判断当前 SQL 是否符合标准语义。
3. 将标准语义拆成数据来源、诊断/检查/检验/医嘱/手术/时间窗口/组合逻辑等依赖。
4. 通过 `ods-table-manifest` 和 `ods-source-table-structure` 确认可执行 ODS 表字段。
5. 再结合对应业务系统数据字典确认源系统字段含义。
6. 如果标准语义明确但 ODS 或源系统未确认落地，输出知识库缺口；不要直接臆造 SQL。

## 典型可复用逻辑

- 诊断编码值域匹配：如 `ICD-10.主诊断 ∈ Ellipsis`。
- 明细存在性判断：如 `EXISTS(检查记录 WHERE 检查项目 ∈ Ellipsis)`。
- 检查/检验组合逻辑：如检查命中且检验项目命中。
- 时间窗口判断：如指定小时/分钟/天数内完成。
- 二值 FLAG 取值：`98175` 表示是/命中，`98176` 表示否/未命中或当前不可计算。统计 `HDW_FLAG` 是否出数时，只有 `98175` 计入命中；`98176` 不计入命中，其他非空值也不计入命中，应单独作为异常值计数并核查取值来源。

## Top 业务域

| 业务域 | FLAG 数 |
|---|---:|
| 服务能力与质量安全 | 634 |
| 肿瘤专业 | 207 |
| 心血管科 | 141 |
| 神经系统专业 | 75 |
| 肾病专业 | 70 |
| 检查质量标签表 | 65 |
| 院感专项 | 64 |
| 肝脏移植 | 59 |
| 核心制度专业质量标签 | 52 |
| 检验质量标签表 | 52 |
| 重症医学专项 | 49 |
| 神经系统专项 | 49 |
| 麻醉专项 | 47 |
| 护理专项 | 47 |
| 放射性粒子植入技术 | 46 |
| 手术专项 | 46 |
| 急诊急救专项 | 42 |
| 输血专项 | 41 |
| 病案管理 | 40 |
| 肿瘤消融治疗技术 | 38 |

## Top 表

| 表 | FLAG 数 |
|---|---:|
| `MODIFIER_QCTAG_POOL` | 386 |
| `INP_QCTAG_ENCOUNTER` | 120 |
| `INP_QCTAG_DX` | 51 |
| `NEU_QCTAG_INP_CI` | 49 |
| `OPER_EXEC_QCTAG_RPT` | 46 |
| `ANES_EXEC_QCTAG_RPT` | 41 |
| `ICU_QCTAG_ADM` | 38 |
| `MAHP_QCTAG_ARCHIVE` | 37 |
| `LTX_QCTAG_SURG_RPT` | 37 |
| `OBS_QCTAG_MATERNAL_REC` | 34 |
| `EMR_QCTAG_INP` | 30 |
| `MEDTECH_RIS_QCTAG_RPT_GIE` | 28 |
| `NEU_QCTAG_INP_EP_CSE` | 27 |
| `NEU_QCTAG_INP_CAS` | 26 |
| `ONC_QCTAG_INP_LC` | 24 |
| `RAD_IMPL_QCTAG_SURG_RPT` | 24 |
| `ONC_QCTAG_INP_CRC` | 23 |
| `ONC_QCTAG_INP_PC` | 23 |
| `RESP_QCTAG_INP_ENC` | 22 |
| `CVD_QCTAG_INP_STEMI` | 22 |
