# DF 作业配置存储规范

## 原则

以实际 Job 为单元，沿用 DF 原生关系模型；用户核实原生 Excel 导入导出按 Job ID 汇集相关表，每张表单独一个 Sheet，按行列存储。Haven 不引入新的 ETL DSL。原始 Excel 保留，JSON 用于 Git Diff、阅读、评审和按需编辑；实际应用、调试、验证优先 DF GUI / API / MCP。

## Model-oriented JSON（试点 v1）

```json
{
  "schemaVersion": 1,
  "sourceWorkbook": "WiNEX-患者信息_20261201094934.xlsx",
  "tables": {
    "etl_job": [{"id":"268835506336847873","job_name":"WiNEX-患者信息","etl_type":0}]
  }
}
```

- 表名、字段名使用 DF 数据库名称；数组保持原始行序，省略 `columns` 与空表。只适用于完整、已识别的导出结构；不得将局部快照视为全量。
- 依据 [DF 表模型](models/df-tables.md) 和 [导出映射](models/export-schema.json) 转换；映射文件按原始列序登记表、字段、类型及重复表头别名。未确认映射以 null 标记，出现值即拒绝转换。
- integer/smallint 使用整数 JSON number，bigint 使用十进制字符串（避免 JavaScript 精度丢失）；varchar/text 保持字符串，timestamp 保持原 ISO 字符串。未知类型、非整数、超范围值拒绝转换。未来遇到 decimal 等新类型按证据扩展。
- 不因某字段恒定而省略；保留已有值（包括空字符串）、已有 ID、关系、坐标、函数、SQL、调度、变量及时间管理记录。不从数据库默认值补造未导出字段。原 JSON 缺失字段保持缺失。
- 运行状态、环境绑定、全局变量及默认值省略待原生导入语义验证，不在 v1 删除。JSON 不是直接 SQL 写库或 DF API payload。

## 转换与使用

[normalize_export.mjs](../../00-docs/references/skills/6-df-job-auto-config/scripts/normalize_export.mjs) （历史参考实现）使用 Node.js 内置模块，将已识别的完整旧版 sheet JSON 规范化；restore 恢复同列序的 sheet JSON（数值按新类型规范，不承诺旧 JSON 字面格式或 Excel 文件字节一致）。输出使用新路径，避免误覆盖输入。

```bash
node 00-docs/references/skills/6-df-job-auto-config/scripts/normalize_export.mjs normalize old.json normalized.json
node 00-docs/references/skills/6-df-job-auto-config/scripts/normalize_export.mjs restore normalized.json sheets.json
```

首个试点：[WINEX 患者信息](../../05-etl/hdw/winex/WiNEX-患者信息/WiNEX-患者信息.json)。旧版 sheet JSON 样例（如 upload、5x、5x-winex）暂保留原格式；未核实其完整列序和结构前不批量迁移。神经系统专业样例中第二个重复“步骤代码”（`步骤代码_2`）有值，格式为 `ExecuteScript_dxx_...`；结合 `etl_task_step.step_code` 模型和 `new_page_job_runner.py` 构造的 `stepCode`（组件类型前缀加唯一标识），将第二列映射为 `step_code`。第一个重复表头、集群展示字段、systemDefault 仍未确认，出现非空应核实产品源码。第二列映射基于模型、API 调用样例及导出值交叉印证，尚未直接核实后端 Excel 导出实现。标签前置 ExecuteScript 的独立 SQL 按任务名去除版本后缀、转小写命名，逐字保留 `etl_task_step.sql_script`，作为便于审阅的副本；模型 JSON 保留原 SQL，避免破坏 v1 的完整配置语义。DF 源码和真实 Excel 导入回放尚未完成，不能宣称已验证跨环境部署或原生 Excel 回写。
