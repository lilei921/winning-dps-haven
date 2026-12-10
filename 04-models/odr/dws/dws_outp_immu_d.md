# dws_outp_immu_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_outp_immu_d` |
| 对象类型 | TABLE |
| 表注释 | 免疫学门诊业务表 |
| 字段数 | 37 |
| 主键 | `sys_soid`, `encounter_id`, `hosp_scope_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构SOID (机构标识) |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID (系统标识) |
| 3 | `encounter_id` | character varying | 64 | — | — | 是 | 是 | — | 门诊就诊标识 (就诊唯一标识) |
| 4 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 |
| 5 | `full_name` | character varying | 128 | — | — | 否 | 否 | — | 患者姓名 (v3.0规范必备) |
| 6 | `mrn` | character varying | 64 | — | — | 否 | 否 | — | 病历号 (v3.0规范必备) |
| 7 | `pat_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 (患者源系统ID) |
| 8 | `visit_id` | character varying | 64 | — | — | 否 | 否 | — | 就诊次数标识 |
| 9 | `hospital_key` | numeric | — | 19 | 0 | 否 | 是 | — | 机构维度键 (关联dim_hospital) |
| 10 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 (关联dim_encounter_type) |
| 11 | `encounter_type_code` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型代码 |
| 12 | `encounter_type_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型编码 |
| 13 | `encounter_type_name` | character varying | 128 | — | — | 否 | 否 | — | 就诊类型名称 |
| 14 | `exec_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 执行科室代理键 (关联dim_dept) |
| 15 | `exec_dept_id` | character varying | 64 | — | — | 否 | 否 | — | 执行科室标识 |
| 16 | `exec_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 执行科室编码 |
| 17 | `exec_dept_name` | character varying | 128 | — | — | 否 | 否 | — | 执行科室名称 |
| 18 | `rpt_doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 接诊医生代理键 (关联dim_doctor) |
| 19 | `rpt_doctor_id` | character varying | 64 | — | — | 否 | 否 | — | 接诊医生标识 |
| 20 | `rpt_doctor_no` | character varying | 64 | — | — | 否 | 否 | — | 接诊医生编码 |
| 21 | `rpt_doctor_name` | character varying | 128 | — | — | 否 | 否 | — | 接诊医生名称 |
| 22 | `visit_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 就诊时间 (主要统计时间) |
| 23 | `diag_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊主诊断代理键 (关联dim_dx) |
| 24 | `diagnosis_code` | character varying | 64 | — | — | 否 | 否 | — | 就诊主诊断代码 (ICD-10编码) |
| 25 | `diagnosis_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊主诊断编号 |
| 26 | `diagnosis_name` | character varying | 128 | — | — | 否 | 否 | — | 就诊主诊断名称 |
| 27 | `allergy_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 变态反应就诊标志 (病种:变态反应就诊标志) |
| 28 | `anaph_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 过敏性休克就诊标志 (病种:过敏性休克就诊标志) |
| 29 | `allg_scit_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 皮下免疫治疗注射标志 (条件:接受SCIT皮下免疫治疗注射标志) |
| 30 | `allg_sadr_flag` | numeric | — | 4 | 0 | 否 | 否 | — | SCIT全身不良反应标志 (条件:SCIT注射+出现全身不良反应标志) |
| 31 | `allg_sige_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 门诊AR/哮喘sIgE检测标志 (条件:门诊过敏性鼻炎/哮喘+sIgE检测已完成标志) |
| 32 | `anaph_epi_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 门诊过敏性休克肾上腺素标志 (条件:门诊过敏性休克+使用肾上腺素治疗标志) |
| 33 | `allg_ait_flag` | numeric | — | 4 | 0 | 否 | 否 | — | AR/哮喘脱敏治疗标志 (条件:门诊AR/哮喘+接受AIT脱敏治疗标志) |
| 34 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 35 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 36 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志 |
| 37 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；37 列，主键 sys_soid, encounter_id, hosp_scope_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
