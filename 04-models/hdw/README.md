# HDW · 数据模型

当前首批 7 张模型来自 WiNEX 患者信息作业，其中 5 张目标表、2 张 HDW 辅助输入表。Greenplum / public；正式 HDW 版本与数据库结构待确认。

| 表 | 初步业务含义 | 字段数 | 当前证据 |
| --- | --- | ---: | --- |
| [basedata_organization](basedata_organization.md) | 机构基础数据辅助表 | 44 | DF 作业快照，待核实 |
| [person](person.md) | 个人信息 | 106 | DF 作业快照，待核实 |
| [person_address](person_address.md) | 个人地址信息 | 40 | DF 作业快照，待核实 |
| [person_contact](person_contact.md) | 个人联系方式 | 45 | DF 作业快照，待核实 |
| [person_identification](person_identification.md) | 个人证件信息 | 23 | DF 作业快照，待核实 |
| [person_identity](person_identity.md) | 个人身份信息 | 20 | DF 作业快照，待核实 |
| [value_mapping](value_mapping.md) | 值域映射辅助表 | 12 | DF 作业快照，待核实 |

来源：[WiNEX-患者信息作业](../../05-etl/hdw/winex/WiNEX-患者信息/README.md)。表级组织规则见 [业务源系统知识库设计](../../00-docs/design/05-source-system-knowledge.md)。不宣称本索引为系统全部模型。

## ODS 同步层

- [ods_win60](ods_win60/README.md)：WiNEX 原始同步层，15 张表（926 个已观察字段），DF 作业快照，待核实；与 public 标准模型分开维护。
