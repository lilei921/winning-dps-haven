# HDW 数据集成研发与验证

## 适用范围

HDW 四个公版 5x、5x-winex、winex、upload 及非公版。按实际 Job 管理，可含多个抽取任务；数据路径可能为业务系统直采或从湖取数。具体适用源系统、版本及公版差异仍须按实际资产核实，不能仅凭目录名判断。

依据：[HDW 作业资产](../../../05-etl/hdw/)、[数据路径与架构](../../../00-docs/design/02-workspace-architecture.md#hdw-数据集成与标签前置)、[DF 导出结构](../../df/configuration-schema.md)。

## 最小研发与验证规范（当前确认方向）

1. 确定目标表粒度、主键及业务语义，按需核对实际源系统版本、源字段及模型；在 Job 内定位实际 Task 和节点。
2. 核对源目标映射、类型转换、空值/编码、抽取条件、增量边界和写入策略；只修改实际受影响的配置。涉及 SQL 字段映射时可参考历史 Skill [etl-mapping-flow](../../../00-docs/references/skills/3-etl-mapping-flow/SKILL.md) 和 [sql-mapping](../../../00-docs/references/skills/5-sql-mapping/SKILL.md)，一般配置任务不强制转 SQL。
3. 确认开发/测试环境和写入范围，优先通过 DF 原生 MCP 按 [df-etl-development](../../../09-agent-assets/skills/df-etl-development/SKILL.md)（或 [df-job-auto-config-mcp](../../../09-agent-assets/skills/9-df-job-auto-config-mcp/SKILL.md)）修改、保存、调试；旧版页面可对照历史参考 [df-job-auto-config](../../../00-docs/references/skills/6-df-job-auto-config/SKILL.md)。
4. 验证受影响任务的执行结果与实际源目标数据：以相同范围和截止点检查记录、主键、重复、关键字段、抽取边界和重跑影响（按实际修改范围选择）。运行成功不是业务正确。
5. 验证后导出、比较、Human Review 并回流 Git；运行事实由 DF 提供。未知业务语义交专业人员确认。

首例优先 5X 患者域。当前未完成该作业的实机验证；不将上述通用方法视为已验证的具体字段规则或四套公版的行为契约。
