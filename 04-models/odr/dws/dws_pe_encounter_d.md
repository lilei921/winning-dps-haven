# dws_pe_encounter_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_pe_encounter_d` |
| 对象类型 | TABLE |
| 表注释 | dws_体检(pe)_就诊基础信息 |
| 字段数 | 43 |
| 主键 | `hosp_scope_soid`, `sys_soid`, `pe_encounter_id` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构SOID) |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键，关联dim_hospital |
| 4 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院soid |
| 6 | `hospital_name` | character varying | 128 | — | — | 否 | 否 | — | 医院名称 |
| 7 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 8 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 9 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志，0:否,1:是 |
| 10 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 11 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |
| 12 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 13 | `pe_encounter_id` | character varying | 64 | — | — | 是 | 是 | — | 体检就诊ID，业务主键) |
| 14 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 |
| 15 | `full_name` | character varying | 128 | — | — | 否 | 否 | — | 患者姓名 |
| 16 | `birth_date` | character varying | 64 | — | — | 否 | 否 | — | 出生日期 |
| 17 | `age_year` | numeric | — | 19 | 0 | 否 | 否 | — | 年龄（岁） |
| 18 | `gender_key` | numeric | — | 19 | 0 | 否 | 否 | — | 性别代理键，关联dim_person_gender) |
| 19 | `gender_code` | character varying | 32 | — | — | 否 | 否 | — | 性别代码 |
| 20 | `gender_no` | character varying | 32 | — | — | 否 | 否 | — | 性别编码 |
| 21 | `gender_name` | character varying | 128 | — | — | 否 | 否 | — | 性别名称 |
| 22 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键，关联dim_dept |
| 23 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 科室标识 |
| 24 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 科室编码 |
| 25 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 科室名称 |
| 26 | `pe_registered_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 体检登记时间 |
| 27 | `pe_appointed_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 体检预约时间 |
| 28 | `pe_completed_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 体检完成时间，主要统计时间) |
| 29 | `pe_encounter_status` | character varying | 32 | — | — | 否 | 否 | — | 体检状态，399203325:未体检/399203326:体检中/399203327:体检完成/399203328:已总检/399203329:已审核/399555567:到检/399623325:审核不通过/399631395:已初审) |
| 30 | `pe_type` | character varying | 32 | — | — | 否 | 否 | — | 体检类型，如：个检、团检) |
| 31 | `pe_package_name` | character varying | 128 | — | — | 否 | 否 | — | 体检套餐名称 |
| 32 | `pe_appointed_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 体检预约标志，0:未预约,1:已预约) |
| 33 | `pe_vip_level_code` | character varying | 32 | — | — | 否 | 否 | — | VIP等级，399550920:普通/399550921:VIP/399550922:VVIP/399550923:SVIP) |
| 34 | `pe_vip_level_no` | character varying | 32 | — | — | 否 | 否 | — | VIP等级编码 |
| 35 | `pe_vip_level_name` | character varying | 128 | — | — | 否 | 否 | — | VIP等级名称 |
| 36 | `init_visit_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 初检/复诊标志，138126:初诊,138127:复诊) |
| 37 | `questionnaire_complete_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 完成问卷标志，1:是,0:否) |
| 38 | `stool_test_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 开具大便检查标志，1:是,0:否) |
| 39 | `stool_specimen_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 签收大便标本标志，1:是,0:否) |
| 40 | `high_risk_abnormal_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 高危异常结果标志，1:是,0:否 |
| 41 | `high_risk_abnormal_notice_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 高危异常已通知标志，1:是,0:否 |
| 42 | `important_abnormal_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 重要异常结果标志，1:是,0:否 |
| 43 | `followup_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 随访标志，1:是,0:否) |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；43 列，主键 hosp_scope_soid, sys_soid, pe_encounter_id。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
