# dws_od_inp_discharged_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_od_inp_discharged_d` |
| 对象类型 | TABLE |
| 表注释 | dws_运营决策(od)_住院出院宽表 |
| 字段数 | 58 |
| 主键 | `sys_soid`, `encounter_id`, `hosp_scope_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `encounter_id` | character varying | 128 | — | — | 是 | 是 | — | 就诊标识；数据库主键；粒度：一行一次出院 |
| 2 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院机构SOID；数据库主键；粒度：一行一次出院 |
| 3 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID；数据库主键；粒度：一行一次出院 |
| 4 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键 |
| 5 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 6 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 7 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 8 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 9 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除 |
| 10 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建日期时间 |
| 11 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改日期时间 |
| 12 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载日期 |
| 13 | `dict_rsc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 抢救字典标志；1:是,0:否; DICT物化:抢救口径 |
| 14 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 个人信息标识 |
| 15 | `actual_inpat_days` | numeric | — | 19 | 0 | 否 | 否 | — | 实际住院天数 |
| 16 | `admitted_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 入院日期时间 |
| 17 | `admitted_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 入院科室代理键 |
| 18 | `admitted_dept_no` | character varying | 32 | — | — | 否 | 否 | — | 入院科室编码 |
| 19 | `admitted_dept_name` | character varying | 64 | — | — | 否 | 否 | — | 入院科室名称 |
| 20 | `admitted_ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 入院病区代理键 |
| 21 | `admitted_ward_no` | character varying | 32 | — | — | 否 | 否 | — | 入院病区编码 |
| 22 | `admitted_ward_name` | character varying | 64 | — | — | 否 | 否 | — | 入院病区名称 |
| 23 | `admitted_bed_no` | character varying | 32 | — | — | 否 | 否 | — | 入院床位号 |
| 24 | `discharged_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 出院日期时间 |
| 25 | `discharged_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院科室代理键 |
| 26 | `discharged_dept_no` | character varying | 32 | — | — | 否 | 否 | — | 出院科室编码 |
| 27 | `discharged_dept_name` | character varying | 256 | — | — | 否 | 否 | — | 出院科室名称 |
| 28 | `discharged_ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院病区代理键 |
| 29 | `discharged_ward_no` | character varying | 32 | — | — | 否 | 否 | — | 出院病区编码 |
| 30 | `discharged_ward_name` | character varying | 256 | — | — | 否 | 否 | — | 出院病区名称 |
| 31 | `discharged_bed_no` | character varying | 32 | — | — | 否 | 否 | — | 出院床位号 |
| 32 | `inp_days_key` | numeric | — | 19 | 0 | 否 | 否 | — | 住院天数代理键 |
| 33 | `settlement_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 结算日期时间 |
| 34 | `discharged_diag_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院诊断代理键 |
| 35 | `discharged_diag_no` | character varying | 64 | — | — | 否 | 否 | — | 出院诊断编码 |
| 36 | `discharged_diag_name` | character varying | 256 | — | — | 否 | 否 | — | 出院诊断名称 |
| 37 | `admitted_diag_key` | numeric | — | 19 | 0 | 否 | 否 | — | 入院诊断代理键 |
| 38 | `admitted_diag_no` | character varying | 64 | — | — | 否 | 否 | — | 入院诊断代码 |
| 39 | `admitted_diag_name` | character varying | 256 | — | — | 否 | 否 | — | 入院诊断名称 |
| 40 | `bed_no` | character varying | 32 | — | — | 否 | 否 | — | 床位编码 |
| 41 | `adm_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 入院科室代理键 |
| 42 | `adm_ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 入院病区代理键 |
| 43 | `outp_diag_key` | numeric | — | 19 | 0 | 否 | 否 | — | 门诊诊断代理键 |
| 44 | `outp_diag_no` | character varying | 32 | — | — | 否 | 否 | — | 门诊诊断代码 |
| 45 | `outp_diag_name` | character varying | 64 | — | — | 否 | 否 | — | 门诊诊断名称 |
| 46 | `admitted_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 入院开始日期时间 |
| 47 | `discharged_order_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 出院医嘱日期时间 |
| 48 | `critically_ill_days` | numeric | — | 19 | 0 | 否 | 否 | — | 病危天数 |
| 49 | `cost_center_dept_key` | numeric | — | 10 | 0 | 否 | 否 | — | 核算科室代理键 |
| 50 | `out_ward_use_drug_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 住院患者使用药品标志；1:是,0:否 |
| 51 | `eicu_dept_flag` | numeric | — | 4 | 0 | 否 | 否 | — | EICU科室标志；1:是(出院科室∈{EICU}),0:否; DICT物化:DICT_DEPT.科室∈{EICU} |
| 52 | `cure_improve_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 治愈好转标志；1:是,0:否 |
| 53 | `critical_patient_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 危重患者标志；1:是,0:否 |
| 54 | `rescue_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 抢救标志；1:是,0:否 |
| 55 | `rescue_success_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 抢救成功标志；1:是,0:否 |
| 56 | `tcm_main_treat_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 中医为主治疗标志；1:是,0:否 |
| 57 | `auto_discharge_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 自动出院标志；1:是,0:否 |
| 58 | `death_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 死亡标志 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；58 列，主键 sys_soid, encounter_id, hosp_scope_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
