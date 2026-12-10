# dws_od_inp_admitted_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_od_inp_admitted_d` |
| 对象类型 | TABLE |
| 表注释 | dws_运营决策(od)_住院入院宽表 |
| 字段数 | 44 |
| 主键 | `sys_soid`, `hosp_scope_soid`, `encounter_id` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `encounter_id` | character varying | 128 | — | — | 是 | 是 | — | 就诊标识；数据库主键；粒度：一行一次入院 |
| 2 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院机构SOID；数据库主键；粒度：一行一次入院 |
| 3 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID；数据库主键；粒度：一行一次入院 |
| 4 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键 |
| 5 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 6 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院编码 |
| 7 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 8 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 9 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除 |
| 10 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建日期时间 |
| 11 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改日期时间 |
| 12 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 13 | `inpat_register_id` | character varying | 64 | — | — | 否 | 否 | — | 住院登记标识 |
| 14 | `admission_route_key` | numeric | — | 19 | 0 | 否 | 否 | — | 入院途径代理键 |
| 15 | `admission_route_no` | character varying | 64 | — | — | 否 | 否 | — | 入院途径编码 |
| 16 | `admission_route_name` | character varying | 64 | — | — | 否 | 否 | — | 入院途径名称 |
| 17 | `adm_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 入院科室代理键 |
| 18 | `adm_dept_no` | character varying | 32 | — | — | 否 | 否 | — | 入院科室编码 |
| 19 | `adm_dept_name` | character varying | 64 | — | — | 否 | 否 | — | 入院科室名称 |
| 20 | `adm_ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 入院病区代理键 |
| 21 | `adm_ward_no` | character varying | 32 | — | — | 否 | 否 | — | 入院病区编码 |
| 22 | `adm_ward_name` | character varying | 64 | — | — | 否 | 否 | — | 入院病区名称 |
| 23 | `inpat_registered_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 入院登记日期时间 |
| 24 | `outp_doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 门诊医生代理键 |
| 25 | `outp_doctor_no` | character varying | 64 | — | — | 否 | 否 | — | 门诊医生编码 |
| 26 | `outp_doctor_name` | character varying | 64 | — | — | 否 | 否 | — | 门诊医生名称 |
| 27 | `canceled_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 取消日期时间 |
| 28 | `admitted_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 入院人次 |
| 29 | `enter_channel_key` | numeric | — | 19 | 0 | 否 | 否 | — | 入院途径代理键 |
| 30 | `enter_channel_no` | character varying | 64 | — | — | 否 | 否 | — | 入院途径编码 |
| 31 | `enter_channel_name` | character varying | 64 | — | — | 否 | 否 | — | 入院途径名称 |
| 32 | `admitted_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 入院日期时间 |
| 33 | `medinsur_type_key` | numeric | — | 9 | 0 | 否 | 否 | — | 医保类型代理键 |
| 34 | `responsible_doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 责任医生代理键 |
| 35 | `responsible_doctor_no` | character varying | 64 | — | — | 否 | 否 | — | 责任医生编码 |
| 36 | `responsible_doctor_name` | character varying | 128 | — | — | 否 | 否 | — | 责任医生名称 |
| 37 | `outp_enc_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 门诊就诊科室代理键 |
| 38 | `outp_enc_dept_no` | character varying | 32 | — | — | 否 | 否 | — | 门诊就诊科室编码 |
| 39 | `outp_enc_dept_name` | character varying | 64 | — | — | 否 | 否 | — | 门诊就诊科室名称 |
| 40 | `outp_visited_doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 门诊接诊医生代理键 |
| 41 | `outp_visited_doctor_no` | character varying | 64 | — | — | 否 | 否 | — | 门诊接诊医生编码 |
| 42 | `outp_visited_doctor_name` | character varying | 128 | — | — | 否 | 否 | — | 门诊接诊医生名称 |
| 43 | `admitted_to_ward_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 当前入院入区日期时间 |
| 44 | `first_admitted_to_ward_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 首次入院入区日期时间 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；44 列，主键 sys_soid, hosp_scope_soid, encounter_id。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
