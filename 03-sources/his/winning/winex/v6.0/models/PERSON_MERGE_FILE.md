# PERSON_MERGE_FILE · 患者合并档案表

> 核实状态：WxP 模型设计器元数据，版本待核实；非数据库 catalog 或 DF 作业快照验证。字段仅含 WxP 返回的中文名与注释，类型、长度、主键/非空标志、顺序未从该来源导出，不推断。（2026-12-07 经 `table_analysis` 重新采集，类型与主键标志见文末「WxP 模型设计器元数据」一节。）

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | WiNEX（候选 HIS 分类，winning 厂商） |
| 适用版本 | WiNEX v6.0（按 v6.0 归类；DF 原登记 V1.0，WxP 元数据原未登记版本） |
| 元数据来源 | WxP 模型设计器，实体 classId `4bf6ef1f-6a49-4266-2ca8-8bfc92440a8a` |
| 画布 | `患者档案`（canvasId `7526BD84-715A-4F39-98FC-C7586E9DD85E`），moduleName `WiNEX HIS` |
| 表名 | `PERSON_MERGE_FILE` |
| 表说明 | 患者合并档案表 |
| 负责人 | 周钢（WxP 元数据登记） |
| 字段数 | 11（WxP 来源已观察） |

## 模型解读

以 `PERSON_ID` 指向个人基本信息、`MASTER_PERSON_ID` 指向主档案的患者合并关系记录，含 EMPI 号、HIS 合并标志和医院 SOID。画布中通过"患者合并档案关系"与 `PERSON` 相连；该连线是模型关系，不是数据血缘（WxP 血缘查询中 `PERSON_MERGE_FILE` 作为目标 0 条）。

不等于患者主索引的全部实现；合并规则、冲突处理与刷新机制未从元数据确认。

## 字段定义

WxP 来源仅提供字段名与注释；下表保留原样，未导出项明确标注，不用命名推测类型或约束。

| 字段 | 字段说明 | 类型/长度/精度 | 主键/非空 |
| --- | --- | --- | --- |
| `PERSON_MERGE_FILE_ID` | 患者合并档案表标识 | 未导出 | 未导出 |
| `PERSON_ID` | 个人信息标识 | 未导出 | 未导出 |
| `MASTER_PERSON_ID` | 主档案标识 | 未导出 | 未导出 |
| `EMPI` | EMPI号 | 未导出 | 未导出 |
| `HIS_MERGE_FLAG` | HIS合并档案标志 | 未导出 | 未导出 |
| `HOSPITAL_SOID` | 医院SOID | 未导出 | 未导出 |
| `IS_DEL` | 逻辑删除 | 未导出 | 未导出 |
| `CREATED_AT` | 创建日期时间 | 未导出 | 未导出 |
| `CREATED_BY` | 创建人员标识 | 未导出 | 未导出 |
| `MODIFIED_AT` | 最后修改日期时间 | 未导出 | 未导出 |
| `MODIFIED_BY` | 最后修改人员标识 | 未导出 | 未导出 |

## 待核实事项

- `PERSON_ID`、`MASTER_PERSON_ID` 是否为主外键、是否允许为空，未从 WxP 导出。
- `HIS_MERGE_FLAG` 的取值域及含义未确认。
- 本表与 `[PERSON](PERSON.md)`、`[ENIS_PATIENT_INFO](ENIS_PATIENT_INFO.md)` 的主从/引用关系，仅画布关系线为依据，未由数据库约束确认。
- WxP 元数据与 DF 作业快照是否属于同一产品版本，待核实；不因为表名相同即视为同版同结构。

## 证据

- WxP MCP `model_query_table_info("PERSON_MERGE_FILE")` → classId `4bf6ef1f-6a49-4266-2ca8-8bfc92440a8a`，显示名"患者合并档案表"，负责人周钢，项目 WiNEX；查询日期 2026-12-01。
- WxP MCP `model_query_fields_by_table_name(projectName="WiNEX", tableName="PERSON_MERGE_FILE")` → 11 条字段注释。
- WxP MCP `model_query_canvas_info` 三次查询（表名 PERSON_MERGE_FILE、表名 PERSON、画布名患者档案）返回同一 canvasId。
- 未使用数据库 catalog、DF 导出或厂商资料独立校验。

## WxP 模型设计器元数据（2026-12-07 采集）

> 与上文来源**并列保留、不互相覆盖**。以下为 WxP 模型设计器（`moduleName=WiNEX HIS`，画布 `患者档案`，canvasId `7526BD84-715A-4F39-98FC-C7586E9DD85E`）登记值；类型为 `java.*` 逻辑类型，不是物理 DDL。
> 实体 classId：`4bf6ef1f-6a49-4266-2ca8-8bfc92440a8a`。

| 位置 | 字段 | 中文名 | 类型 | 长度 | 精度 | 主键 | 非空 | 说明 | 术语 |
| ---: | --- | --- | --- | ---: | ---: | --- | --- | --- | --- |
| 0 | `PERSON_MERGE_FILE_ID` | 患者合并档案表标识 | java.lang.Long | 19 | 0 | 是 | 是 | 患者合并档案标识是患者合并档案表的主键标识 | — |
| 1 | `PERSON_ID` | 个人信息标识 | java.lang.Long | 19 | 0 | 否 | 否 | — | — |
| 2 | `EMPI` | EMPI号 | java.lang.String | 128 | 0 | 否 | 否 | — | — |
| 3 | `MASTER_PERSON_ID` | 主档案标识 | java.lang.Long | 19 | 0 | 否 | 否 | — | — |
| 4 | `HIS_MERGE_FLAG` | HIS合并档案标志 | java.lang.Long | 19 | 0 | 否 | 否 | — | — |
| 5 | `HOSPITAL_SOID` | 医院SOID | java.lang.Long | 19 | 0 | 否 | 否 | — | — |
| 6 | `IS_DEL` | 逻辑删除 | java.lang.Integer | — | 0 | 否 | 否 | — | — |
| 7 | `CREATED_AT` | 创建日期时间 | java.time.LocalDateTime | — | 0 | 否 | 否 | — | — |
| 8 | `MODIFIED_AT` | 最后修改日期时间 | java.time.LocalDateTime | — | 0 | 否 | 否 | — | — |
| 9 | `CREATED_BY` | 创建人员标识 | java.lang.Long | 19 | 0 | 否 | 否 | — | — |
| 10 | `MODIFIED_BY` | 最后修改人员标识 | java.lang.Long | 19 | 0 | 否 | 否 | — | — |

本节的待核实事项与同批采集的其他表一致：物理类型、长度语义、默认值、自增、索引与主外键约束未从设计器导出；字段顺序为设计器返回顺序；表/字段说明为设计器登记值，业务口径未确认。
