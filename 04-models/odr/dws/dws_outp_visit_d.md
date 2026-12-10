# dws_outp_visit_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_outp_visit_d` |
| 对象类型 | TABLE |
| 表注释 | dws_门诊管理(outp)_门诊就诊 |
| 字段数 | 33 |
| 主键 | `sys_soid`, `encounter_id`, `hosp_scope_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构SOID 主键组成部分 |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID 主键组成部分 |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 关联dim_hospital |
| 4 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 6 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 7 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 8 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志 0:否,1:是 |
| 9 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 10 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |
| 11 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 12 | `encounter_id` | character varying | 64 | — | — | 是 | 是 | — | 就诊标识 业务主键，关联dws_outp_encounter_d |
| 13 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 |
| 14 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 关联dim_encounter_type |
| 15 | `encounter_type_code` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型代码 |
| 16 | `encounter_type_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型编码 |
| 17 | `encounter_type_name` | character varying | 128 | — | — | 否 | 否 | — | 就诊类型名称 急诊/门诊/住院/体检等 |
| 18 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键 关联dim_dept |
| 19 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 科室标识 |
| 20 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 科室编号 |
| 21 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 科室名称 |
| 22 | `doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医生代理键 关联dim_doctor |
| 23 | `doctor_id` | character varying | 64 | — | — | 否 | 否 | — | 医生标识 |
| 24 | `doctor_no` | character varying | 64 | — | — | 否 | 否 | — | 医生编码 |
| 25 | `doctor_name` | character varying | 128 | — | — | 否 | 否 | — | 医生姓名 |
| 26 | `visit_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 就诊时间 主要统计时间，时间筛选字段 |
| 27 | `emr_record_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 电子病历使用标志 1:是（门诊就诊使用电子病历系统书写病历）,0:否 |
| 28 | `std_dx_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 标准诊断使用标志 1:是（门诊病历诊断使用符合《疾病分类与代码国家临床版》规范的标准诊断编码）,0:否 |
| 29 | `ntr_dept_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 营养科门诊就诊标志 1:是,0:否; DICT物化:DICT_DEPT.DeptType∈营养科; 禁止WHERE dept_name=营养科 |
| 30 | `ntr_op_complaint_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 营养门诊投诉发生标志 1:是,0:否; TAG物化:投诉发生标志 |
| 31 | `drug_use_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 用药标志 1:是(就诊期间有药品处方),0:否 |
| 32 | `ntr_emm_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 营养门诊完成能量代谢测定标志；1:是,0:否；TAG物化：营养门诊就诊期间完成能量代谢测定检测；与 ntr_dept_flag 联用承载 OP_FUL_VST_PAT_CNT_NTR_EMM |
| 33 | `ntr_bca_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 营养门诊完成人体成分分析标志；1:是,0:否；TAG物化：营养门诊就诊期间完成人体成分分析检测；与 ntr_dept_flag 联用承载 OP_FUL_VST_PAT_CNT_NTR_BCA |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；33 列，主键 sys_soid, encounter_id, hosp_scope_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
