# dws_inp_car_chd_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_inp_car_chd_d` |
| 对象类型 | TABLE |
| 表注释 | dws_住院诊疗(inp)_先心病介入治疗日粒度业务表 |
| 字段数 | 52 |
| 主键 | `encounter_id`, `hosp_scope_soid`, `sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构SOID |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 4 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 6 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 7 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 8 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志 |
| 9 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 10 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |
| 11 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 12 | `encounter_id` | character varying | 64 | — | — | 是 | 是 | — | 就诊标识 |
| 13 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 |
| 14 | `pat_age` | numeric | — | 4 | 0 | 否 | 否 | — | 患者年龄 |
| 15 | `pat_gender` | character varying | 16 | — | — | 否 | 否 | — | 患者性别 |
| 16 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 |
| 17 | `encounter_type_code` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型代码 |
| 18 | `encounter_type_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型编码 |
| 19 | `encounter_type_name` | character varying | 128 | — | — | 否 | 否 | — | 就诊类型名称 |
| 20 | `admit_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 入院科室代理键 |
| 21 | `admit_dept_id` | character varying | 64 | — | — | 否 | 否 | — | 入院科室标识 |
| 22 | `admit_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 入院科室编码 |
| 23 | `admit_dept_name` | character varying | 128 | — | — | 否 | 否 | — | 入院科室名称 |
| 24 | `disch_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院科室代理键 |
| 25 | `disch_dept_id` | character varying | 64 | — | — | 否 | 否 | — | 出院科室标识 |
| 26 | `disch_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 出院科室编码 |
| 27 | `disch_dept_name` | character varying | 128 | — | — | 否 | 否 | — | 出院科室名称 |
| 28 | `attending_doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 主治医生代理键 |
| 29 | `attending_doctor_id` | character varying | 64 | — | — | 否 | 否 | — | 主治医生标识 |
| 30 | `attending_doctor_no` | character varying | 64 | — | — | 否 | 否 | — | 主治医生工号 |
| 31 | `attending_doctor_name` | character varying | 128 | — | — | 否 | 否 | — | 主治医生姓名 |
| 32 | `primary_diag_key` | numeric | — | 19 | 0 | 否 | 否 | — | 主诊断代理键 |
| 33 | `primary_diag_code` | character varying | 64 | — | — | 否 | 否 | — | 主诊断代码 |
| 34 | `primary_diag_name` | character varying | 256 | — | — | 否 | 否 | — | 主诊断名称 |
| 35 | `discharge_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 出院时间 |
| 36 | `surgery_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 手术时间 |
| 37 | `admit_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 入院时间 |
| 38 | `chd_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 先心病介入治疗标志 |
| 39 | `surgery_id` | character varying | 64 | — | — | 否 | 否 | — | 手术标识 |
| 40 | `surgery_no` | character varying | 64 | — | — | 否 | 否 | — | 手术编码 |
| 41 | `surgery_name` | character varying | 128 | — | — | 否 | 否 | — | 手术名称 |
| 42 | `chd_success_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 先心病介入治疗成功标志 |
| 43 | `avb_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 严重房室传导阻滞标志 |
| 44 | `devi_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 封堵器移位或脱落标志 |
| 45 | `hemolysis_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 溶血标志 |
| 46 | `vasc_comp_chd_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 血管并发症标志 |
| 47 | `asd_vsd_interv_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 行ASD和/或VSD经导管介入治疗标志（1是/0否），用于行ASD/VSD介入治疗出院人次 |
| 48 | `asd_vsd_post_severe_avb_flag` | numeric | — | 4 | 0 | 否 | 否 | — | ASD/VSD介入后严重房室传导阻滞标志（1是/0否）；与asd_vsd_interv_flag联用统计该并发症出院人次 |
| 49 | `chd_inp_death_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 先心病介入后本住院死亡标志（1是/0否），由出院结局或死亡登记在DWS派生 |
| 50 | `chd_post_tamponade_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 先心病介入后心脏压塞标志（1是/0否） |
| 51 | `chd_post_transfusion_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 先心病介入后输血标志（1是/0否） |
| 52 | `chd_post_unplanned_reop_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 先心病介入后非计划二次手术标志（1是/0否） |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；52 列，主键 encounter_id, hosp_scope_soid, sys_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
