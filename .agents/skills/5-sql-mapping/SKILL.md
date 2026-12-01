---
name: sql-mapping
description: Use when the user asks for sql-mapping, /sql-mapping, 字段映射, 生成映射SQL, 源表目标表映射, ETL映射, 数据迁移映射, or provides source and target table structures, DDL, field lists, or mapping documents for SQL generation.
---

# SQL 字段映射生成器

根据源表、目标表、字段说明和业务规则生成字段映射结果。默认只输出 `SELECT` 映射查询 SQL，适用于数据迁移、ETL 开发、ODS/DWD/HDW 入仓、跨库映射和表结构文档转 SQL。

## 输入

优先识别：

- 源表和目标表的 DDL、字段清单或表结构文档
- 字段中文名、英文名、类型、长度、是否必填、备注
- 源系统、目标系统、过滤条件、默认值、枚举映射、代码转换规则
- 已有 SQL、存储过程、ETL 脚本或映射说明

支持 `.sql`、`.md`、`.txt`、`.xlsx/.xls`、`.docx`、`.pdf`。文档类输入先提取表结构和字段说明，再做字段匹配。

## 工作流程

1. 明确数据库方言：PostgreSQL、Oracle、MySQL、SQL Server、Doris、Hive 或用户指定方言。
2. 解析源表和目标表，整理字段名、类型、含义、备注和约束。
3. 以目标字段为准逐项匹配源字段，避免遗漏目标字段。
4. 按以下依据判断匹配关系：字段名一致，去前后缀后一致，中文名或备注语义一致，拼音/缩写/常见业务命名一致，类型兼容且含义相近，或可由多个源字段组合得到。
5. 识别需要转换的字段：日期时间、金额数量、枚举/状态码、是否标志、机构人员地区等维度编码、主键业务键、批次和审计字段。
6. 生成 `SELECT` 映射 SQL，并输出未匹配字段、低置信度字段和待确认问题。

## SQL 规则

- 只生成 `SELECT source_expr AS target_field FROM source` 形式的映射查询 SQL。
- 不生成 `INSERT INTO ... SELECT ...`，除非用户后续明确要求另行改造成插入脚本。
- 每个目标字段都必须有表达式；不确定字段使用 `NULL AS field_name` 并说明原因。
- 类型转换必须显式表达，例如 `CAST`、`TO_DATE`、`TO_TIMESTAMP`、`COALESCE`。
- 默认值、固定值和系统字段要说明来源，例如批次号、创建时间、更新时间。
- 多源表场景必须说明关联键和关联方式。
- 不要编造不存在的源字段；需要推断时标记为待确认。

```sql
SELECT
    source_col AS target_col -- 匹配依据：字段含义一致
FROM source_table;
```

## 输出

默认按以下顺序输出：

Default output directory: `C:\Users\shiyi\.codex\skills\5-sql-mapping\output`. Put generated SQL, mapping summaries, unmatched-field reports, and machine-readable mapping details in this directory unless the user explicitly provides another output path. Create the directory if it does not exist.

1. 字段映射表
2. `SELECT` 映射 SQL
3. 未匹配字段
4. 待确认问题

字段映射表格式：

| 目标字段 | 目标含义 | 源字段/表达式 | 源含义 | 匹配依据 | 置信度 | 备注 |
| --- | --- | --- | --- | --- | --- | --- |

## 本地脚本

顶层只保留推荐脚本：

- `sql_mapping_universal.py`：通用 Word 表结构映射脚本，适合结构清晰的 `.docx` 源表/目标表批量生成 `SELECT` 映射 SQL。
- `domain_medical.py`：医疗领域词库配置，作为领域参考。

旧版脚本已移入 `legacy/`，仅在需要追溯历史逻辑或对比旧输出时查看。默认优先使用 `sql_mapping_universal.py`；若脚本不适合当前输入，按本技能流程手工分析。

## 交互原则

- 缺少源表或目标表时，先要求用户补充。
- 数据库方言不明确时，默认 PostgreSQL 风格，并提示可切换。
- 字段匹配存在歧义时，先给候选映射和置信度，再列待确认问题。
- 用户要求直接出 SQL 时，仍附简短风险说明和待确认项。
## 强制输出契约（必须遵守）

生成字段映射 SQL 时必须遵守以下硬性规则：

1. **只生成 SELECT 映射脚本**：SQL 必须是 `SELECT source_expr AS target_field FROM source_table ...` 形式。
2. **禁止插入脚本**：不要生成 `INSERT INTO ... SELECT ...`；即使在注释或标题中也不要写出 `INSERT INTO` 字面量，除非用户明确要求插入脚本。
3. **每个目标字段必须有表达式**：能匹配则输出来源表达式，不确定或缺失时输出 `NULL AS target_field`，并在行尾注释说明原因。
4. **每段目标表 SQL 头部必须包含映射率**，格式建议：

```sql
-- TARGET_TABLE（目标表中文名）
-- 映射率：95.0%（已匹配 19/20，未匹配 1；高 12，中 6，低 2）
-- 主源表：ApplyBloodRecord abr
-- 候选源表：ApplyBloodRecord, BloodProduce, BloodType
-- 关联说明：说明主源表与候选源表的业务链路
-- 表关联：
--   LEFT JOIN BloodProduce bp ON ...；关联依据说明
SELECT
    source_col AS TARGET_FIELD -- 匹配依据；置信度:高
FROM ApplyBloodRecord abr
LEFT JOIN BloodProduce bp ON ...;
```

5. **多源表必须补充表关联**：头部注释和 SQL 正文都要写清楚 `LEFT JOIN ... ON ...`。不要只列候选源表而没有关联方式。
6. **不要无依据占位关联**：避免 `ON 1 = 1`。只有源文档确实缺少关联键时才允许使用，并且必须在注释中标注“待确认关联键”和需要用户补充的最小信息。
7. **映射率计算口径**：`映射率 = 非 NULL 目标字段数 / 目标字段总数`。同时统计高/中/低置信度字段数。
8. **字段注释必须说明依据**：每个 `AS target_field` 行尾注释至少包含匹配依据和置信度；低置信度或 `NULL` 字段必须说明复核原因。
9. **校验后再交付**：交付前检查：
   - SQL 中无 `INSERT INTO` 字面量；
   - `SELECT` 段数等于目标表数；
   - 映射率头数量等于目标表数；
   - 表关联头数量等于目标表数；
   - 所有使用的别名都在 `FROM/JOIN` 中定义；
   - 不存在 `,` 紧邻 `FROM` 的语法问题；
   - 明细 CSV 行数等于目标字段总数。

## 输出文件命名建议

多表批量映射时，优先按业务域建立子目录，例如：

- `transfusion_mapping_result.sql`
- `transfusion_mapping_summary.md`
- `transfusion_mapping_detail.csv`
- `transfusion_source_struct.json`

所有输出继续放入默认目录 `C:\Users\shiyi\.codex\skills\5-sql-mapping\output` 或用户指定目录。
