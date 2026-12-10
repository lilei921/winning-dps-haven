# dws_medtech_pis_report_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_medtech_pis_report_d` |
| 对象类型 | TABLE |
| 表注释 | dws_医技(medtech)_病理报告 |
| 字段数 | 68 |
| 主键 | `medtech_ris_pathol_exam_id`, `sys_soid`, `hosp_scope_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院机构soid 业务主键2 |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID 业务主键3 |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 4 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 6 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 7 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 8 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除0:否1:是 0:有效,1:删除 |
| 9 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建日期时间 |
| 10 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改日期时间 |
| 11 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 12 | `encounter_id` | character varying | 64 | — | — | 否 | 否 | — | 就诊标识 |
| 13 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 |
| 14 | `full_name` | character varying | 128 | — | — | 否 | 否 | — | 患者姓名 |
| 15 | `mrn` | character varying | 64 | — | — | 否 | 否 | — | 门诊/住院病历号 |
| 16 | `req_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 申请科室代理键 关联维度表dim_dept |
| 17 | `req_dept_id` | character varying | 64 | — | — | 否 | 否 | — | 申请科室标识 |
| 18 | `req_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 申请科室编码 |
| 19 | `req_dept_name` | character varying | 128 | — | — | 否 | 否 | — | 申请科室名称 |
| 20 | `req_ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 申请病区代理键 关联维度表dim_ward |
| 21 | `req_ward_id` | character varying | 64 | — | — | 否 | 否 | — | 申请病区标识 |
| 22 | `req_ward_no` | character varying | 64 | — | — | 否 | 否 | — | 申请病区编码 |
| 23 | `req_ward_name` | character varying | 128 | — | — | 否 | 否 | — | 申请病区名称 |
| 24 | `sign_doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 签发医生代理键 关联维度表dim_doctor |
| 25 | `sign_doctor_id` | character varying | 64 | — | — | 否 | 否 | — | 签发医生标识 |
| 26 | `sign_doctor_no` | character varying | 64 | — | — | 否 | 否 | — | 签发医生编码 |
| 27 | `sign_doctor_name` | character varying | 128 | — | — | 否 | 否 | — | 签发医生名称 |
| 28 | `req_doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 申请医生代理键 关联维度表dim_doctor |
| 29 | `req_doctor_id` | character varying | 64 | — | — | 否 | 否 | — | 申请医生标识 |
| 30 | `req_doctor_no` | character varying | 64 | — | — | 否 | 否 | — | 申请医生编码 |
| 31 | `req_doctor_name` | character varying | 128 | — | — | 否 | 否 | — | 申请医生名称 |
| 32 | `medtech_ris_pathol_exam_id` | character varying | 64 | — | — | 是 | 是 | — | 病理检查标识 业务主键1 |
| 33 | `pis_specimen_id` | character varying | 64 | — | — | 否 | 否 | — | 病理标本标识 关联标本 |
| 34 | `medtech_ris_report_no` | character varying | 64 | — | — | 否 | 否 | — | 检查报告单编号 |
| 35 | `report_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 报告类型代理键 |
| 36 | `report_type_code` | character varying | 64 | — | — | 否 | 否 | — | 报告类型代码 |
| 37 | `report_type_no` | character varying | 64 | — | — | 否 | 否 | — | 报告类型编码 |
| 38 | `report_type_name` | character varying | 128 | — | — | 否 | 否 | — | 报告类型名称 |
| 39 | `report_status_key` | numeric | — | 19 | 0 | 否 | 否 | — | 报告状态代理键 |
| 40 | `report_status_no` | character varying | 64 | — | — | 否 | 否 | — | 报告状态编码 |
| 41 | `report_status_name` | character varying | 128 | — | — | 否 | 否 | — | 报告状态名称 |
| 42 | `specimen_key` | numeric | — | 19 | 0 | 否 | 否 | — | 标本种类代理键 |
| 43 | `specimen_code` | character varying | 64 | — | — | 否 | 否 | — | 标本种类标识 |
| 44 | `specimen_no` | character varying | 64 | — | — | 否 | 否 | — | 标本种类编码 |
| 45 | `specimen_name` | character varying | 128 | — | — | 否 | 否 | — | 标本种类名称 |
| 46 | `diagnosis_code` | character varying | 64 | — | — | 否 | 否 | — | 诊断代码 ICD编码 |
| 47 | `diagnosis_no` | character varying | 64 | — | — | 否 | 否 | — | 诊断编号 诊断序号 |
| 48 | `diagnosis_name` | character varying | 128 | — | — | 否 | 否 | — | 诊断名称 |
| 49 | `publish_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 报告发布时间 |
| 50 | `req_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 申请时间 |
| 51 | `sign_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 签收时间 |
| 52 | `critical_value_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 危急值时间 |
| 53 | `modify_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 报告修改时间 |
| 54 | `surg_quick_pathol_dx_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术中快速病理诊断标志 |
| 55 | `hpd_pathol_dx_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 组织病理诊断标志 |
| 56 | `cpd_pathol_dx_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 细胞病理诊断标志 |
| 57 | `mpd_pathol_dx_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 分子病理诊断标志 |
| 58 | `critical_value_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 危急值标志 |
| 59 | `modify_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 修改标志 |
| 60 | `reissue_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 补发标志 |
| 61 | `lab_sqc_pass_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 质控抽查合格标志 |
| 62 | `qc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 质控抽查标志 |
| 63 | `release_on_time_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 规定时间发布报告标志 |
| 64 | `surg_quick_dx_x_paraffin_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术中快速诊断与石蜡诊断符合标志 |
| 65 | `pathol_dx_x_clin_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 病理诊断与临床诊断代码符合标志 |
| 66 | `pathol_dx_full_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 病理诊断填写完整标志 |
| 67 | `pathol_dx_code_pass_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 病理诊断代码正确标志 |
| 68 | `iqc_pass_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 室内质控合格标志 1:是,0:否 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；68 列，主键 medtech_ris_pathol_exam_id, sys_soid, hosp_scope_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
