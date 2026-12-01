# WiNEX V1.0 · 业务源系统模型

当前为 WiNEX 作业登记的 V1.0，HIS 分类与实际产品版本待核实。Oracle / WINDBA。按表维护，不按 Job 重复复制。

| 表 | 初步业务含义 | 字段数 | 当前证据 |
| --- | --- | ---: | --- |
| [BIZ_ROLE_CONTACT](models/BIZ_ROLE_CONTACT.md) | 业务角色联系人 | 16 | DF 作业快照，待核实 |
| [PERSON](models/PERSON.md) | 个人基础信息 | 95 / 79 | DF 作业快照 + WxP 模型设计器元数据，均待核实 |
| [PERSON_AGGREGATE](models/PERSON_AGGREGATE.md) | 个人汇总信息 | 77 | DF 作业快照，待核实 |
| [PERSONAL_ADDRESS](models/PERSONAL_ADDRESS.md) | 个人地址信息 | 17 | DF 作业快照，待核实 |
| [PERSONAL_IDENTIFICATION](models/PERSONAL_IDENTIFICATION.md) | 个人证件信息 | 10 | DF 作业快照，待核实 |
| [PERSONAL_IDENTITY](models/PERSONAL_IDENTITY.md) | 个人身份信息 | 9 | DF 作业快照，待核实 |
| [PERSONAL_TELECOM](models/PERSONAL_TELECOM.md) | 个人通信联系方式 | 11 | DF 作业快照，待核实 |
| [ROLE](models/ROLE.md) | 业务角色 | 12 | DF 作业快照，待核实 |
| [VALUE_SET](models/VALUE_SET.md) | 源系统值域字典 | 16 | DF 作业快照，待核实 |
| [PERSON_MERGE_FILE](models/PERSON_MERGE_FILE.md) | 患者合并档案表 | 11 | WxP 模型设计器元数据，版本待核实 |
| [ENIS_PATIENT_INFO](models/ENIS_PATIENT_INFO.md) | 患者基本信息表 | 80 | WxP 模型设计器元数据，版本待核实 |

来源：
- DF 作业快照：[WiNEX-患者信息作业](../../../../../05-etl/hdw/winex/WiNEX-患者信息/README.md)，提取基线 Commit `d09b5b4`。
- WxP 模型设计器元数据：2026-12-01 经 wxp-mcp 查询，classId 与证据见各表文件；版本未知，与 DF 登记 V1.0 是否同版待核实。

表级组织规则见 [业务源系统知识库设计](../../../../../00-docs/design/05-source-system-knowledge.md)。两来源字段集合或释义存在差异时并列保留、不互相覆盖。不宣称本索引为系统全部模型。
