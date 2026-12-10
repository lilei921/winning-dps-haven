# dws_oper_anes_labor_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_oper_anes_labor_d` |
| 对象类型 | TABLE |
| 表注释 | 麻醉专业-分娩镇痛（产妇出院）事实 |
| 字段数 | 48 |
| 主键 | `encounter_id`, `hosp_scope_soid`, `sys_soid`, `anes_no` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院范围SOID |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 源系统SOID |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院维度代理键 |
| 4 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院编码 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 6 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型维度代理键 |
| 7 | `encounter_type_code` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型编码 |
| 8 | `encounter_type_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型序号 |
| 9 | `encounter_type_name` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型名称 |
| 10 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室维度代理键 |
| 11 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 分娩科室标识 |
| 12 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 分娩科室编码 |
| 13 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 分娩科室名称 |
| 14 | `ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 病区维度代理键 |
| 15 | `ward_id` | character varying | 64 | — | — | 否 | 否 | — | 病区标识 |
| 16 | `ward_no` | character varying | 64 | — | — | 否 | 否 | — | 病区编码 |
| 17 | `ward_name` | character varying | 128 | — | — | 否 | 否 | — | 病区名称 |
| 18 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL处理时间 |
| 19 | `is_current` | numeric | — | 4 | 0 | 否 | 否 | — | 当前有效标志 |
| 20 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志 |
| 21 | `src_sys` | character varying | 64 | — | — | 否 | 否 | — | 来源系统标识 |
| 22 | `encounter_id` | character varying | 64 | — | — | 是 | 是 | — | 就诊标识 |
| 23 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 产妇标识 |
| 24 | `employee_key` | numeric | — | 19 | 0 | 否 | 否 | — | 麻醉医师维度代理键 |
| 25 | `employee_id` | character varying | 64 | — | — | 否 | 否 | — | 麻醉医师标识 |
| 26 | `employee_no` | character varying | 64 | — | — | 否 | 否 | — | 麻醉医师编码 |
| 27 | `employee_name` | character varying | 64 | — | — | 否 | 否 | — | 麻醉医师姓名 |
| 28 | `anes_key` | numeric | — | 19 | 0 | 否 | 否 | — | 麻醉方式维度代理键 |
| 29 | `anes_code` | character varying | 64 | — | — | 否 | 否 | — | 麻醉方式编码 |
| 30 | `anes_no` | character varying | 64 | — | — | 是 | 是 | — | 麻醉方式序号 |
| 31 | `anes_name` | character varying | 64 | — | — | 否 | 否 | — | 麻醉方式名称 |
| 32 | `gender_key` | numeric | — | 19 | 0 | 否 | 否 | — | 性别维度代理键 |
| 33 | `gender_code` | character varying | 64 | — | — | 否 | 否 | — | 性别编码 |
| 34 | `gender_no` | character varying | 64 | — | — | 否 | 否 | — | 性别序号 |
| 35 | `gender_name` | character varying | 128 | — | — | 否 | 否 | — | 性别名称 |
| 36 | `anes_start_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 麻醉开始时间 |
| 37 | `labor_start_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 产程（规律宫缩）开始时间 |
| 38 | `delivery_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 分娩时间 |
| 39 | `analgesia_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 分娩镇痛实施标志 |
| 40 | `nullipara_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 初产妇标志 |
| 41 | `vaginal_delivery_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 阴道分娩标志 |
| 42 | `spinal_labor_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 椎管内分娩镇痛标志 |
| 43 | `discharged_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 产妇出院时间 |
| 44 | `conv_csec_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术中转剖宫产标志 |
| 45 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源数据ETL时间 |
| 47 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 源记录创建时间 |
| 48 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 源记录修改时间 |
| 49 | `spinal_anes_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 椎管内麻醉标志 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；48 列，主键 encounter_id, hosp_scope_soid, sys_soid, anes_no。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
