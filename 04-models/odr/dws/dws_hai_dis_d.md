# dws_hai_dis_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_hai_dis_d` |
| 对象类型 | TABLE |
| 表注释 | dws_院感出院患者业务表 |
| 字段数 | 40 |
| 主键 | `hosp_scope_soid`, `sys_soid`, `encounter_id` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构SOID |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 4 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 5 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 6 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 7 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志 |
| 8 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 9 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |
| 10 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 11 | `encounter_id` | character varying | 64 | — | — | 是 | 是 | — | 就诊标识 |
| 12 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 |
| 13 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 |
| 14 | `encounter_type_code` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型代码 |
| 15 | `encounter_type_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型编码 |
| 16 | `encounter_type_name` | character varying | 128 | — | — | 否 | 否 | — | 就诊类型名称 |
| 17 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键 |
| 18 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 科室标识 |
| 19 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 科室编号 |
| 20 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 科室名称 |
| 21 | `admitted_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 入院时间 |
| 22 | `discharged_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 出院时间 |
| 23 | `stat_date` | date | — | — | — | 否 | 否 | — | 统计日期 |
| 24 | `primary_diagnosis_code` | character varying | 64 | — | — | 否 | 否 | — | 主要诊断ICD编码 |
| 25 | `primary_diagnosis_name` | character varying | 128 | — | — | 否 | 否 | — | 主要诊断名称 |
| 26 | `discharge_type_code` | character varying | 64 | — | — | 否 | 否 | — | 离院方式代码 |
| 27 | `discharge_type_name` | character varying | 128 | — | — | 否 | 否 | — | 离院方式名称 |
| 28 | `age` | integer | — | 32 | 0 | 否 | 否 | — | 年龄 |
| 29 | `gender_key` | numeric | — | 19 | 0 | 否 | 否 | — | 性别代理键 |
| 30 | `death_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 死亡标志 |
| 31 | `key_abx_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 重点抗菌药物标志（第一层） |
| 32 | `combined_key_abx_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 联合使用重点抗菌药物标志（第二层） |
| 33 | `pre_treatment_etiology_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 治疗前病原学送检标志 |
| 34 | `systemic_abx_use_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 全身给药抗菌药物使用标志；1:是,0:否；TAG物化：使用抗菌药物且给药途径为全身给药 |
| 35 | `abx_treatment_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 抗菌药物治疗标志；1:是,0:否；TAG物化：用药目的为治疗的全身给药抗菌药物 |
| 36 | `pre_abx_etiology_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 抗菌药物治疗前病原学送检标志；1:是,0:否；TAG物化：抗菌药物治疗前完成病原学检验标本送检，含PCT/IL-6/G试验 |
| 37 | `surgery_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术标志；1:是,0:否；TAG物化：本次住院期间接受手术操作 |
| 38 | `wound_class_i_flag` | numeric | — | 4 | 0 | 否 | 否 | — | Ⅰ类切口手术标志；1:是,0:否；TAG物化：未进入炎症区、呼吸消化及泌尿生殖道的Ⅰ类切口手术，不含介入手术 |
| 39 | `ssi_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术部位感染标志；1:是,0:否；TAG物化：术后限定时间内发生手术部位感染或病案首页切口丙级愈合 |
| 40 | `surgery_ssi_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术部位感染出院人次标志；1:是,0:否；复合物化：SURGERY_FLAG=1 且 SSI_FLAG=1 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；40 列，主键 hosp_scope_soid, sys_soid, encounter_id。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
