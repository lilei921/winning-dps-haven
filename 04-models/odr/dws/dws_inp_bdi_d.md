# dws_inp_bdi_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_inp_bdi_d` |
| 对象类型 | TABLE |
| 表注释 | dws_住院(inp)_脑损伤评价 |
| 字段数 | 48 |
| 主键 | `sys_soid`, `hosp_scope_soid`, `encounter_id` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构SOID |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID |
| 3 | `encounter_id` | character varying | 64 | — | — | 是 | 是 | — | 就诊标识 |
| 4 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院soid |
| 6 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 7 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 8 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 9 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志 |
| 10 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 11 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |
| 12 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 13 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 |
| 14 | `mrn` | character varying | 64 | — | — | 否 | 否 | — | 病历号 |
| 15 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 |
| 16 | `encounter_type_code` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型代码 |
| 17 | `encounter_type_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型编码 |
| 18 | `encounter_type_name` | character varying | 128 | — | — | 否 | 否 | — | 就诊类型名称 |
| 19 | `discharge_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 出院时间 |
| 20 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键 |
| 21 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 科室标识 |
| 22 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 科室编码 |
| 23 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 科室名称 |
| 24 | `discharge_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院方式代理键 |
| 25 | `discharge_type_code` | character varying | 64 | — | — | 否 | 否 | — | 出院方式代码 |
| 26 | `discharge_type_no` | character varying | 64 | — | — | 否 | 否 | — | 出院方式编码 |
| 27 | `discharge_type_name` | character varying | 128 | — | — | 否 | 否 | — | 出院方式名称 |
| 28 | `diagnosis_code` | character varying | 64 | — | — | 否 | 否 | — | 主诊断代码 |
| 29 | `diagnosis_no` | character varying | 64 | — | — | 否 | 否 | — | 主诊断编号 |
| 30 | `diagnosis_name` | character varying | 128 | — | — | 否 | 否 | — | 主诊断名称 |
| 31 | `sich_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 自发性脑出血标志 |
| 32 | `tbi_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 急性颅脑创伤标志 |
| 33 | `aci_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 急性脑梗死标志 |
| 34 | `ci_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 脑梗死标志 |
| 35 | `cta_done_flag` | numeric | — | 4 | 0 | 否 | 否 | — | CTA检查完成标志 |
| 36 | `gcs_assess_flag` | numeric | — | 4 | 0 | 否 | 否 | — | GCS评估完成标志 |
| 37 | `mrs_assess_flag` | numeric | — | 4 | 0 | 否 | 否 | — | mRS评估完成标志 |
| 38 | `mild_sich_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 轻中度自发性脑出血标志 |
| 39 | `emerg_antihpn_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 紧急降压治疗标志 |
| 40 | `antihpn_effective_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 紧急降压有效缓解标志 |
| 41 | `followup_6m_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 6个月随访完成标志 |
| 42 | `severe_tbi_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 急性重型颅脑创伤标志 |
| 43 | `icp_monitor_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 有创ICP监测标志 |
| 44 | `followup_6m_gos_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 6个月随访GOS评估完成标志 |
| 45 | `aci_first_diag_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 急性脑梗死首次确诊标志 |
| 46 | `cvimg_done_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 脑血管影像学评估完成标志 |
| 47 | `rehab_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 康复治疗标志 |
| 48 | `death_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 住院死亡标志 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；48 列，主键 sys_soid, hosp_scope_soid, encounter_id。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
