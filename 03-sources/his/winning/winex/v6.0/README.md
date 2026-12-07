# WiNEX V6.0 · 业务源系统模型

2026-12-07 用户确认：`03-sources/his/winning/winex` 下原有 `v1.0` 与 `unknown` 两批模型统一归为 WiNEX V6.0；原 `unknown` 批次未登记源系统版本，一并归入。Oracle / WINDBA。按表维护，不按 Job 重复复制。

| 表 | 初步业务含义 | 字段数 | 来源 / 证据 |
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
| [PERSON_MERGE_FILE](models/PERSON_MERGE_FILE.md) | 患者合并档案表 | 11 | WxP 模型设计器元数据，待核实 |
| [ENIS_PATIENT_INFO](models/ENIS_PATIENT_INFO.md) | 患者基本信息表 | 80 | WxP 模型设计器元数据，待核实 |
| [APPOINTMENT](models/APPOINTMENT.md) | — | 50 | DF 作业快照，待核实 |
| [CHART_ITEM_VALUE](models/CHART_ITEM_VALUE.md) | — | 47 | DF 作业快照，待核实 |
| [CHART_MAIN](models/CHART_MAIN.md) | — | 90 | DF 作业快照，待核实 |
| [CLIBASIC_SURGERY](models/CLIBASIC_SURGERY.md) | — | 40 | DF 作业快照，待核实 |
| [CLIBASIC_SURG_ENC_INFO](models/CLIBASIC_SURG_ENC_INFO.md) | — | 48 | DF 作业快照，待核实 |
| [CLINICAL_ORDER](models/CLINICAL_ORDER.md) | — | 101 | DF 作业快照，待核实 |
| [CLINICAL_ORDER_ITEM](models/CLINICAL_ORDER_ITEM.md) | — | 63 | DF 作业快照，待核实 |
| [CYCLE_EMERGENCY_RESCUE_STATUS](models/CYCLE_EMERGENCY_RESCUE_STATUS.md) | — | 35 | DF 作业快照，待核实 |
| [DIAGNOSIS_ENCOUNTER](models/DIAGNOSIS_ENCOUNTER.md) | — | 12 | DF 作业快照，待核实 |
| [INP_CLI_ORDER_ITEM_EXT](models/INP_CLI_ORDER_ITEM_EXT.md) | — | 74 | DF 作业快照，待核实 |
| [INPAT_ADMITTED](models/INPAT_ADMITTED.md) | — | 15 | DF 作业快照，待核实 |
| [MAHP_DMTS_COST](models/MAHP_DMTS_COST.md) | — | 83 | DF 作业快照，待核实 |
| [MRAS_BUSINESS_DEATH](models/MRAS_BUSINESS_DEATH.md) | — | 44 | DF 作业快照，待核实 |
| [OUTPATIENT_ENCOUNTER](models/OUTPATIENT_ENCOUNTER.md) | — | 96 | DF 作业快照，待核实 |
| [OUTPATIENT_RECORD](models/OUTPATIENT_RECORD.md) | — | 98 | DF 作业快照，待核实 |

来源：
- DF 作业快照（WiNEX-患者信息，原登记 V1.0）：[WiNEX-患者信息作业](../../../../../05-etl/hdw/winex/WiNEX-患者信息/README.md)，提取基线 Commit `d09b5b4`。
- DF 作业快照（原 unknown 批次）：[winex_batch1](../../../../../05-etl/quality-indicators/ods/winex_batch1.json)，提取基线 Commit `9354b49`，原始 Excel `winex_batch1_20261201174934.xlsx`。
- WxP 模型设计器元数据：2026-12-01 经 wxp-mcp 查询，classId 与证据见各表文件。

表级组织规则见 [业务源系统知识库设计](../../../../../00-docs/design/05-source-system-knowledge.md)。版本归类为用户确认结果；实际产品版本、字段集合与业务释义仍待数据库 catalog 或厂商资料核实。不同来源字段集合或释义存在差异时并列保留、不互相覆盖。不宣称本索引为系统全部模型。
