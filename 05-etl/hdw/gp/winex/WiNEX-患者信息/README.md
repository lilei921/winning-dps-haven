# WiNEX-患者信息

## 作业资产

本说明对应 2026-12-01 采集样例及其 JSON；同目录发版导出（如有）与该样例独立保留，尚未比较配置，不以样例覆盖发版基线。

- [模型化 JSON](WiNEX-患者信息.json)；[原始 Excel](WiNEX-患者信息_20261201094934.xlsx)。
- DF 作业 ID：`268835506336847873`。源系统版本登记 V1.0（原登记值；源模型已统一归入 WiNEX v6.0），源端 Oracle / WINDBA，目标 HDW Greenplum / public。
- 共 5 个 Task、28 条表记录、841 条字段记录、234 条映射记录、8 条 Join、28 条步骤连线。去重后 16 张独立表、553 个字段。

## Task 与模型

| Task / 目标表 | 主源表 | 其他 WiNEX 输入 | HDW 辅助输入 |
| --- | --- | --- | --- |
| [person](../../../../../04-models/hdw/person.md) | [PERSON](../../../../../03-sources/his/winning/winex/v6.0/models/PERSON.md) | [PERSON_AGGREGATE](../../../../../03-sources/his/winning/winex/v6.0/models/PERSON_AGGREGATE.md)、[VALUE_SET](../../../../../03-sources/his/winning/winex/v6.0/models/VALUE_SET.md) | [value_mapping](../../../../../04-models/hdw/value_mapping.md)、[basedata_organization](../../../../../04-models/hdw/basedata_organization.md) |
| [person_address](../../../../../04-models/hdw/person_address.md) | [PERSONAL_ADDRESS](../../../../../03-sources/his/winning/winex/v6.0/models/PERSONAL_ADDRESS.md) | [VALUE_SET](../../../../../03-sources/his/winning/winex/v6.0/models/VALUE_SET.md) | [value_mapping](../../../../../04-models/hdw/value_mapping.md)、[basedata_organization](../../../../../04-models/hdw/basedata_organization.md) |
| [person_contact](../../../../../04-models/hdw/person_contact.md) | [PERSONAL_TELECOM](../../../../../03-sources/his/winning/winex/v6.0/models/PERSONAL_TELECOM.md) | [VALUE_SET](../../../../../03-sources/his/winning/winex/v6.0/models/VALUE_SET.md)、[BIZ_ROLE_CONTACT](../../../../../03-sources/his/winning/winex/v6.0/models/BIZ_ROLE_CONTACT.md)、[ROLE](../../../../../03-sources/his/winning/winex/v6.0/models/ROLE.md) | [basedata_organization](../../../../../04-models/hdw/basedata_organization.md)、[value_mapping](../../../../../04-models/hdw/value_mapping.md) |
| [person_identification](../../../../../04-models/hdw/person_identification.md) | [PERSONAL_IDENTIFICATION](../../../../../03-sources/his/winning/winex/v6.0/models/PERSONAL_IDENTIFICATION.md) | [VALUE_SET](../../../../../03-sources/his/winning/winex/v6.0/models/VALUE_SET.md) | [basedata_organization](../../../../../04-models/hdw/basedata_organization.md)、[value_mapping](../../../../../04-models/hdw/value_mapping.md) |
| [person_identity](../../../../../04-models/hdw/person_identity.md) | [PERSONAL_IDENTITY](../../../../../03-sources/his/winning/winex/v6.0/models/PERSONAL_IDENTITY.md) | [VALUE_SET](../../../../../03-sources/his/winning/winex/v6.0/models/VALUE_SET.md) | [basedata_organization](../../../../../04-models/hdw/basedata_organization.md)、[value_mapping](../../../../../04-models/hdw/value_mapping.md) |

模型入口：[WiNEX 源模型（26 表）](../../../../../03-sources/his/winning/winex/v6.0/README.md)、[HDW 模型（7 表）](../../../../../04-models/hdw/README.md)。原 Job 仍是字段级映射和执行配置的唯一维护入口。

## 本案例解读与验证关注

五个 Task 均以各自 WiNEX 主表的 MODIFIED_AT 进行区间增量读取；person 以 PERSON_ID、HOSPITAL_SOID 左连接 PERSON_AGGREGATE；person_contact 经 ROLE 左连接 BIZ_ROLE_CONTACT，包含角色类型 256723 和联系人 IS_DEL=0 的 SQL Join 条件。公共值域、值域映射及机构表为辅助读取对象。

- 核实 VALUE_SET.VALUE_NO 的 32/128 长度冲突：person_contact 观察到 32，其余四个 Task 观察到 128。
- 核实 person_contact 的角色及联系人关联基数、目标键重复风险；核实辅助表单独更新时是否触发增量重抽。
- 五个目标表均记录源系统常量 WIN60 和患者范围常量 127；这些是本作业配置，不代表全 HDW 通用枚举。机构映射函数带 is_del=="0" 条件，其实现和匹配规则待确认。
- 字段解释为结构与映射推断。未独立读取 Oracle / Greenplum catalog、未逐 sheet 校验 Excel、未执行 DF 作业或更改其配置。
