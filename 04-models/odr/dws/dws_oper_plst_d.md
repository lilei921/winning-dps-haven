# dws_oper_plst_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_oper_plst_d` |
| 对象类型 | TABLE |
| 表注释 | dws_手术(oper)_整形美容专业手术业务 |
| 字段数 | 55 |
| 主键 | `surgery_id`, `hosp_scope_soid`, `sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构SOID |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 4 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院soid |
| 6 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 7 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 8 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志 |
| 9 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 10 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |
| 11 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 12 | `surgery_id` | character varying | 64 | — | — | 是 | 是 | — | 手术标识 |
| 13 | `encounter_id` | character varying | 64 | — | — | 否 | 否 | — | 就诊标识 |
| 14 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 |
| 15 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 |
| 16 | `encounter_type_code` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型代码 |
| 17 | `encounter_type_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型编码 |
| 18 | `encounter_type_name` | character varying | 128 | — | — | 否 | 否 | — | 就诊类型名称 |
| 19 | `gender_key` | numeric | — | 19 | 0 | 否 | 否 | — | 性别代理键 |
| 20 | `mrn` | character varying | 64 | — | — | 否 | 否 | — | 病历号 |
| 21 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键 |
| 22 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 科室标识 |
| 23 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 科室编号 |
| 24 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 科室名称 |
| 25 | `surgeon_key` | numeric | — | 19 | 0 | 否 | 否 | — | 术者代理键 |
| 26 | `surgeon_id` | character varying | 64 | — | — | 否 | 否 | — | 术者标识 |
| 27 | `surgeon_no` | character varying | 64 | — | — | 否 | 否 | — | 术者编码 |
| 28 | `surgeon_name` | character varying | 128 | — | — | 否 | 否 | — | 术者姓名 |
| 29 | `oper_key` | numeric | — | 19 | 0 | 否 | 否 | — | 手术操作代理键 |
| 30 | `oper_id` | character varying | 64 | — | — | 否 | 否 | — | 手术操作标识 |
| 31 | `oper_no` | character varying | 64 | — | — | 否 | 否 | — | 手术操作编码 |
| 32 | `oper_name` | character varying | 128 | — | — | 否 | 否 | — | 手术操作名称 |
| 33 | `oper_grade_key` | numeric | — | 19 | 0 | 否 | 否 | — | 手术级别代理键 |
| 34 | `oper_grade_code` | character varying | 64 | — | — | 否 | 否 | — | 手术级别代码 |
| 35 | `oper_grade_no` | character varying | 64 | — | — | 否 | 否 | — | 手术级别编码 |
| 36 | `oper_grade_name` | character varying | 128 | — | — | 否 | 否 | — | 手术级别名称 |
| 37 | `surgery_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 手术时间 |
| 38 | `stat_date` | date | — | — | — | 否 | 否 | — | 统计日期 |
| 39 | `incision_type_code` | character varying | 64 | — | — | 否 | 否 | — | 切口类型代码 |
| 40 | `wound_healing_grade` | character varying | 64 | — | — | 否 | 否 | — | 切口愈合等级 |
| 41 | `ic1_incision_surgery_flag` | numeric | — | 4 | 0 | 否 | 否 | — | I类切口手术标志 |
| 42 | `implant_surgery_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 假体植入手术标志 |
| 43 | `flap_surgery_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 皮瓣移植手术标志 |
| 44 | `blepharoplasty_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 重睑术标志 |
| 45 | `hair_transplant_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 毛发移植术标志 |
| 46 | `vaginal_tightening_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 阴道紧缩术标志 |
| 47 | `plastic_surgery_dept_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 整形美容科标志 |
| 48 | `prophylactic_abx_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 围手术期预防性抗菌药物使用标志 |
| 49 | `wound_healing_grade_a_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 切口甲级愈合标志 |
| 50 | `ssi_within_30d_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术后30天内手术部位感染标志 |
| 51 | `folliculitis_early_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 早期毛囊炎标志 |
| 52 | `revision_surgery_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 二次手术修复标志 |
| 53 | `rectal_injury_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 直肠损伤标志 |
| 54 | `flap_vascular_crisis_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 皮瓣血管危象标志 |
| 55 | `vascular_crisis_identified_48h_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 皮瓣血管危象48小时内识别标志 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；55 列，主键 surgery_id, hosp_scope_soid, sys_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
