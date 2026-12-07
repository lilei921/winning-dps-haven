# ENIS_PATIENT_INFO · 患者基本信息表

> 核实状态：WxP 模型设计器元数据，版本待核实；非数据库 catalog 或 DF 作业快照验证。字段仅含 WxP 返回的中文名与注释，类型、长度、主键/非空标志、顺序未从该来源导出，不推断。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | WiNEX（候选 HIS 分类，winning 厂商） |
| 适用版本 | WiNEX v6.0（按 v6.0 归类；DF 原登记 V1.0，WxP 元数据原未登记版本） |
| 元数据来源 | WxP 模型设计器，实体 classId `da92a6f6-7947-18f7-4e25-a34bf02d839c` |
| 画布 | WxP 画布归属未确认；通过字段注释与"患者域"业务概念关联 |
| 表名 | `ENIS_PATIENT_INFO` |
| 表说明 | 患者基本信息表 |
| 负责人 | 周帅（WxP 元数据登记） |
| 字段数 | 80（WxP 来源已观察） |

## 模型解读

以 `PERSON_ID`（注释"个人信息标识（对接60）"）关联个人基本信息；含 `HIS_PATIENT_ID`（HIS系统患者主键）、证件、联系方式、监护人、地址及患者隐私规则。与 `[PERSON](PERSON.md)` 的关系方向、是否一对一，未从元数据确认。

"患者域"作为业务前缀出现在 3 个字段注释中（`ACCOMPANY_INSPECTION`、`HIGH_RISK`、`HOSPITAL_INDICATION`）；这是字段注释层面的证据，不等于 WxP 菜单树 `配置管理/患者域` 或画布文件夹 `业务态/患者域` 的模型归属，三者未建立正式映射。

## 字段定义

WxP 来源仅提供字段名与注释；下表保留原样，未导出项不推断。注释明显可疑的条目标记 ⚠️，见"待核实事项"。

| 字段 | 字段说明 | 类型/长度/精度 | 主键/非空 |
| --- | --- | --- | --- |
| `ACCOMPANY_INSPECTION` | 患者域-陪送检 | 未导出 | 未导出 |
| `ADDRESS` | 地址 | 未导出 | 未导出 |
| `AGE` | 年龄 | 未导出 | 未导出 |
| `AGE_MONTH` | 年龄(月) | 未导出 | 未导出 |
| `AGE_YEAR` | 年龄(岁) | 未导出 | 未导出 |
| `BIRTH_DAY` | 出生日期 | 未导出 | 未导出 |
| `BIZ_ROLE_ID` | 业务角色ID | 未导出 | 未导出 |
| `BLOOD_PRESSURE` | 医生测量血压 | 未导出 | 未导出 |
| `BP_TIME` | 医生测压时间 | 未导出 | 未导出 |
| `CARD_NUMBER` | 卡号 | 未导出 | 未导出 |
| `CARD_NUMBER_TYPE` | 卡类型 | 未导出 | 未导出 |
| `CITY` | 居住地市 | 未导出 | 未导出 |
| `CITY_ID` | 市主键 | 未导出 | 未导出 |
| `CONTACT_NAME` | 联系人 | 未导出 | 未导出 |
| `CONTACT_PHONE` | 联系人电话 | 未导出 | 未导出 |
| `CONTACT_RELATION` | 联系人关系 | 未导出 | 未导出 |
| `COUNTY` | 居住地县 | 未导出 | 未导出 |
| `COUNTY_ID` | 县主键 | 未导出 | 未导出 |
| `CREATE_TIME` | 创建时间 | 未导出 | 未导出 |
| `CREATE_USER` | 创建人Id | 未导出 | 未导出 |
| `CUSTOMER_TAG` | 客户标签 | 未导出 | 未导出 |
| `DELETED` | 是否逻辑删除 | 未导出 | 未导出 |
| `DEMOGRAPHY_INFO` | 人口学信息 | 未导出 | 未导出 |
| `FEE_TYPE` | 费别名称 | 未导出 | 未导出 |
| `GUARDIAN_ID_NUMBER` | 监护人证件号 | 未导出 | 未导出 |
| `GUARDIAN_ID_TYPE` | 监护人证件类型 | 未导出 | 未导出 |
| `GUARDIAN_NAME` | 监护人姓名 | 未导出 | 未导出 |
| `GUARDIAN_PHONE` | 监护人电话 | 未导出 | 未导出 |
| `GUARDIAN_RELATION` | 监护人关系 | 未导出 | 未导出 |
| `HABITATION_ADDRESS` | 居住地址 | 未导出 | 未导出 |
| `HEIGHT` | 身高 | 未导出 | 未导出 |
| `HIGH_RISK` | 患者域-高/低危：1:高危；2:低危 | 未导出 | 未导出 |
| `HIS_PATIENT_ID` | HIS系统患者主键 | 未导出 | 未导出 |
| `HOSPITAL_INDICATION` | 患者域-住院指征 | 未导出 | 未导出 |
| `ID` | 唯一主键 | 未导出 | 未导出 |
| `IDENTITY_CODE` | 身份编码 | 未导出 | 未导出 |
| `IDENTITY_NO` | 身份 | 未导出 | 未导出 |
| `ID_NUMBER` | 身份证号 | 未导出 | 未导出 |
| `ID_NUMBER_ID` | 主键编号主键 | 未导出 | 未导出 |
| `ID_TYPE` | 证件类型 | 未导出 | 未导出 |
| `INPATIENT_RECORD_NUM` | 住院病案号 | 未导出 | 未导出 |
| `INPUT_CODE` | 输入码 | 未导出 | 未导出 |
| `LASTEST_HW_TIP_TIME` | 最新一次提交提示身高 | 未导出 | 未导出 |
| `MARITAL_STATUS` | 婚姻代码 | 未导出 | 未导出 |
| `MARITAL_STATUS_CODE` ⚠️ | 代码 | 未导出 | 未导出 |
| `NAME` | 名称 | 未导出 | 未导出 |
| `NATION` | 民族 | 未导出 | 未导出 |
| `NATIONALITY_CODE` | 国籍 | 未导出 | 未导出 |
| `NATION_CODE` | 民族Code | 未导出 | 未导出 |
| `OCCUPATION` | 职业 | 未导出 | 未导出 |
| `OCCUPATION_CODE` | 职业代码 | 未导出 | 未导出 |
| `PATIENT_CARD_QRCODE` | 电子就诊卡二维码 | 未导出 | 未导出 |
| `PAT_GENDER_CODE` | 患者性别编码 | 未导出 | 未导出 |
| `PERSON_ID` | 个人信息标识（对接60） | 未导出 | 未导出 |
| `PHONE` | 联系电话 | 未导出 | 未导出 |
| `POPULATIONCLASSIFICATION` ⚠️ | 居住地详细地址 | 未导出 | 未导出 |
| `PRIVACY_RULES_ID` | 患者隐私规则标识 | 未导出 | 未导出 |
| `PROVINCE` | 居住地省 | 未导出 | 未导出 |
| `PROVINCE_ID` | 省主键 | 未导出 | 未导出 |
| `RECORD_NUMBER` | 病历号 | 未导出 | 未导出 |
| `SECOND_NAME` | secondName | 未导出 | 未导出 |
| `SOCIAL_SECURITY_CODE` ⚠️ | 费别 | 未导出 | 未导出 |
| `SOCIAL_SECURITY_NUMBER` | 社保卡号 | 未导出 | 未导出 |
| `SORT_INDEX` | 排序序号 | 未导出 | 未导出 |
| `SPECIAL_TAGS` | 名单标记Text集合 | 未导出 | 未导出 |
| `SPECIAL_TAG_FLAG` | 名单标记（标记红名单、黑名单） | 未导出 | 未导出 |
| `STREET` | 居住地街道 | 未导出 | 未导出 |
| `STREET_ID` | 街道主键 | 未导出 | 未导出 |
| `TRUE_ADDRESS` | 患者真实联系地址 | 未导出 | 未导出 |
| `TRUE_ID_NUMBER` | 患者真实证件号码 | 未导出 | 未导出 |
| `TRUE_NAME` | 患者真实姓名 | 未导出 | 未导出 |
| `TRUE_PHONE` | 患者真实联系电话 | 未导出 | 未导出 |
| `TRUE_WORK_ADDRESS` | 患者真实工作地址 | 未导出 | 未导出 |
| `TSBRLB` | 特殊病人类别 | 未导出 | 未导出 |
| `UNIT` | 工作单位 | 未导出 | 未导出 |
| `UPDATE_TIME` | 修改时间 | 未导出 | 未导出 |
| `UPDATE_USER` | 修改人Id | 未导出 | 未导出 |
| `WEIGHT` | 体重 | 未导出 | 未导出 |
| `WORK_ADDRESS` | 单位地址 | 未导出 | 未导出 |
| `WORK_PHONE` | 单位联系电话 | 未导出 | 未导出 |

## 待核实事项

- ⚠️ 注释与字段名明显不符：`MARITAL_STATUS_CODE` 注释仅"代码"；`POPULATIONCLASSIFICATION` 注释"居住地详细地址"（与字段名字面"人口分类"不符）；`SOCIAL_SECURITY_CODE` 注释"费别"（与字段名"社保代码"不符）。可能是 WxP 元数据录入问题，不据此确定业务语义。
- `HIGH_RISK` 注释给出取值 `1:高危；2:低危`，仅为元数据声明，未验证实际值域。
- `PERSON_ID` 注释含"（对接60）"，对接对象及版本未确认。
- 本表与 `[PERSON](PERSON.md)` 的关联键是否只有 `PERSON_ID`、`HIS_PATIENT_ID` 与 `PERSON.MPI` 是否相关，待核实。
- WxP 元数据与 DF 作业快照是否同版，待核实；表名不同于快照 9 表，不能假定属于同一批次模型范围。
- 画布归属未确认，未执行 `model_query_canvas_info(tableName="ENIS_PATIENT_INFO")`；不宣称其属于"患者档案"画布。

## 证据

- WxP MCP `model_query_table_info("ENIS_PATIENT_INFO")` → classId `da92a6f6-7947-18f7-4e25-a34bf02d839c`，显示名"患者基本信息表"，负责人周帅，项目 WiNEX；查询日期 2026-12-01。
- WxP MCP `model_query_by_field_display_name(displayName="患者域", projectName="WINEX")` → 3 条注释命中本表。
- WxP MCP `model_query_fields_by_table_name(projectName="WINEX", tableName="ENIS_PATIENT_INFO")` → 80 条字段注释，已逐项列于上表。
- 未使用数据库 catalog、DF 导出或厂商资料独立校验。
