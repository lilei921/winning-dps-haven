# dws_od_outp_register_main_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_od_outp_register_main_d` |
| 对象类型 | TABLE |
| 表注释 | dws_运营决策(od)_门诊挂号宽表 |
| 字段数 | 84 |
| 主键 | `encounter_id`, `un_register_person_flag`, `hosp_scope_soid`, `sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `encounter_id` | character varying | 64 | — | — | 是 | 是 | — | 就诊标识；数据库主键；粒度：一行一次挂号 |
| 2 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院机构soid；数据库主键；粒度：一行一次挂号 |
| 3 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID；数据库主键；粒度：一行一次挂号 |
| 4 | `un_register_person_flag` | numeric | — | 4 | 0 | 是 | 是 | — | 退号标志；1:是,0:否 |
| 5 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键；数据库实际字段 |
| 6 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码；数据库实际字段 |
| 7 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID；数据库实际字段 |
| 8 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 9 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源；数据库实际字段 |
| 10 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除；数据库实际字段 |
| 11 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建日期时间；数据库实际字段 |
| 12 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改日期时间；数据库实际字段 |
| 13 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载日期；数据库实际字段 |
| 14 | `register_id` | character varying | 64 | — | — | 否 | 否 | — | 就诊登记标识；数据库实际字段 |
| 15 | `appointed_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 预约时间；数据库实际字段 |
| 16 | `apnt_ser_no` | character varying | 64 | — | — | 否 | 否 | — | 预约流水号；数据库实际字段 |
| 17 | `schedule_ser_no` | character varying | 64 | — | — | 否 | 否 | — | 排班流水号；数据库实际字段 |
| 18 | `register_ser_no` | character varying | 64 | — | — | 否 | 否 | — | 挂号流水号；数据库实际字段 |
| 19 | `register_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 挂号时间；数据库实际字段 |
| 20 | `scheduled_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 挂号就诊时间；数据库实际字段 |
| 21 | `person_id` | character varying | 19 | — | — | 否 | 否 | — | 个人信息标识；数据库实际字段 |
| 22 | `register_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 挂号科室代理键；数据库实际字段 |
| 23 | `register_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 挂号科室编码；数据库实际字段 |
| 24 | `register_dept_name` | character varying | 64 | — | — | 否 | 否 | — | 挂号科室名称；数据库实际字段 |
| 25 | `register_doct_key` | numeric | — | 19 | 0 | 否 | 否 | — | 挂号医生代理键；数据库实际字段 |
| 26 | `register_doct_no` | character varying | 64 | — | — | 否 | 否 | — | 挂号医生编码；数据库实际字段 |
| 27 | `register_doct_name` | character varying | 64 | — | — | 否 | 否 | — | 挂号医生名称；数据库实际字段 |
| 28 | `register_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 一级挂号类别代理键；数据库实际字段 |
| 29 | `register_type_no` | character varying | 64 | — | — | 否 | 否 | — | 一级挂号类别编码；数据库实际字段 |
| 30 | `register_type_name` | character varying | 64 | — | — | 否 | 否 | — | 一级挂号类别名称；数据库实际字段 |
| 31 | `medinsur_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医保类型代理键；数据库实际字段 |
| 32 | `medinsur_type_no` | character varying | 64 | — | — | 否 | 否 | — | 医保类型代码；数据库实际字段 |
| 33 | `medinsur_type_name` | character varying | 64 | — | — | 否 | 否 | — | 医保类型名称；数据库实际字段 |
| 34 | `apnt_channel_key` | numeric | — | 19 | 0 | 否 | 否 | — | 预约方式代理键；数据库实际字段 |
| 35 | `apnt_channel_no` | character varying | 64 | — | — | 否 | 否 | — | 预约方式；数据库实际字段 |
| 36 | `apnt_channel_name` | character varying | 128 | — | — | 否 | 否 | — | 预约方式；数据库实际字段 |
| 37 | `register_charge_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 挂号收费方式代理键；数据库实际字段 |
| 38 | `register_charge_type_no` | character varying | 64 | — | — | 否 | 否 | — | 挂号收费方式代码；数据库实际字段 |
| 39 | `register_charge_type_name` | character varying | 64 | — | — | 否 | 否 | — | 挂号收费方式名称；数据库实际字段 |
| 40 | `register_person_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 挂号人次(不含退号)；数据库实际字段 |
| 41 | `medinsur_register_person_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 医保挂号标志；1:是,0:否 |
| 42 | `repeat_register_sameday_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 当日重复挂号标志；1:是,0:否 |
| 43 | `repeat_un_register_sameday_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 当日重复退号标志；1:是,0:否 |
| 44 | `expert_register_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 专家挂号标志；1:是,0:否 |
| 45 | `ordinary_register_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 普通挂号标志；1:是,0:否 |
| 46 | `first_visit_register_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 初诊挂号标志；1:是,0:否 |
| 47 | `return_visit_register_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 复诊挂号标志；1:是,0:否 |
| 48 | `register_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 挂号标志(不包自助核酸)；1:是,0:否 |
| 49 | `canceled_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 挂号取消时间；数据库实际字段 |
| 50 | `time_key` | numeric | — | 19 | 0 | 否 | 否 | — | 通用时间代理键(挂号时间和挂号取消时间)；数据库实际字段 |
| 51 | `only_register_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 仅挂号标志；1:是,0:否 |
| 52 | `lv2_register_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 二级挂号类别代理键；数据库实际字段 |
| 53 | `lv2_register_type_no` | character varying | 64 | — | — | 否 | 否 | — | 二级挂号类别编码；数据库实际字段 |
| 54 | `lv2_register_type_name` | character varying | 64 | — | — | 否 | 否 | — | 二级挂号类别名称；数据库实际字段 |
| 55 | `enc_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊科室代理键；数据库实际字段 |
| 56 | `enc_dept_id` | character varying | 64 | — | — | 否 | 否 | — | 就诊科室标识；数据库实际字段 |
| 57 | `enc_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊科室编码；数据库实际字段 |
| 58 | `enc_dept_name` | character varying | 128 | — | — | 否 | 否 | — | 就诊科室名称；数据库实际字段 |
| 59 | `dept_lvl1_key` | numeric | — | 19 | 0 | 否 | 否 | — | 一级科室代理键；数据库实际字段 |
| 60 | `encounter_register_status_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊登记状态编码；数据库实际字段 |
| 61 | `encounter_register_status_name` | character varying | 64 | — | — | 否 | 否 | — | 就诊登记状态名称；数据库实际字段 |
| 62 | `register_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊序号（序号）；数据库实际字段 |
| 63 | `visit_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 就诊时间；数据库实际字段 |
| 64 | `dept_lvl1_no` | character varying | 64 | — | — | 否 | 否 | — | 一级科室编码；数据库实际字段 |
| 65 | `dept_lvl1_name` | character varying | 128 | — | — | 否 | 否 | — | 一级科室名称；数据库实际字段 |
| 66 | `charge_price` | numeric | — | 10 | 4 | 否 | 否 | — | 诊察费-医事服务费；数据库实际字段 |
| 67 | `window_register_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 窗口挂号标志；1:是,0:否 |
| 68 | `hosp_number_register_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 院医号标志(二级挂号类别院医)；1:是,0:否 |
| 69 | `zero_price_register_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 0元号标志(挂号费为0)；1:是,0:否 |
| 70 | `free_charge_reason` | character varying | 256 | — | — | 否 | 否 | — | 免费原因；数据库实际字段 |
| 71 | `internet_register_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 互联网挂号标志；1:是,0:否 |
| 72 | `free_register_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 免费挂号人次(含义诊)标志；1:是,0:否 |
| 73 | `cost_center_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 核算科室代理键；数据库实际字段 |
| 74 | `resp_doctor_med_team_key` | numeric | — | 19 | 0 | 否 | 否 | — | 责任医生医疗组代理键；数据库实际字段 |
| 75 | `chief_physician_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 主任医师标志；1:是,0:否 |
| 76 | `deputy_chief_physician_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 副主任医师标志；1:是,0:否 |
| 77 | `attending_physician_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 主治医师标志；1:是,0:否 |
| 78 | `outp_physician_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 门诊医师标志；1:是,0:否 |
| 79 | `outp_senior_physician_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 门诊副高及以上医师标志；1:是,0:否 |
| 80 | `et_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 急诊科接诊标志；1:是,0:否 |
| 81 | `triage_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 分诊分级标志；1:是,0:否 |
| 82 | `triage_lv4_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 急诊科Ⅳ级患者标志；1:是,0:否 |
| 83 | `additional_number_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 加号就诊标志 |
| 84 | `register_person_ceshi_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 门急诊人次含退号；数据库实际字段 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；84 列，主键 encounter_id, un_register_person_flag, hosp_scope_soid, sys_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
