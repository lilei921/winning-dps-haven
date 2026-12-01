# DF 作业导出配置结构

## 已观察范围

仓库中 WINEX 患者信息和 upload 患者域的 JSON 样例已完成解析，顶层为 `sourceWorkbook` 和 `sheets`；`sheets` 按原始 Excel 工作表组织。5x、5x-winex 两个较大 JSON 未完成全文解析，不据此断言其全部结构一致。

| 配置主题 | 样例中的工作表名称 |
| --- | --- |
| 作业及任务 | 作业、任务、任务属性 |
| 执行配置 | SQL任务配置、Shell任务配置、DataX任务配置 |
| 表列与映射 | 任务表信息、任务列信息、任务映射信息 |
| 节点与编排 | 任务节点、任务步骤属性、任务步骤库表合并、步骤连线信息 |
| 环境资源 | 主题、产品、数据源、集群、变量 |
| 时间与调度 | 时间管理表、调度编排信息 |

依据：[WINEX 样例](../../../05-etl/hdw/winex/WiNEX-患者信息/WiNEX-患者信息.json)、[upload 样例](../../../05-etl/hdw/upload/WN_DataUpLoad-患者域/WN_DataUpLoad-患者域.json)、[导出转换约定](../../../00-docs/discussions/12-2026-12-01-df-jobs-and-schedules.md)。

## 研发使用边界

一个 Job 可含多个表抽取 Task；Task 不等同于 SQL。按实际作业、目标表和任务类型定位相关工作表，再核实关联 ID 与实际 DF 对象；修改配置优先原生 GUI/API，不能将 Excel 转换 JSON 直接当作产品 API payload。实际 JSON 往返导入、跨工作表 ID、字段类型、必填性、节点拓扑和调度关系仍需结合源码及运行验证；这里不定义未经核实的字段契约。
