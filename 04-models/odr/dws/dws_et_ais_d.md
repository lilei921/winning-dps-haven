# dws_et_ais_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_et_ais_d` |
| 对象类型 | TABLE |
| 表注释 | dws_急诊(ET)_急性脑梗死患者日表 |
| 字段数 | 40 |
| 主键 | `hosp_scope_soid`, `et_ais_id`, `sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 院区范围标识 |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统范围标识 |
| 3 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 4 | `updated_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 更新时间 |
| 5 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 6 | `is_current` | numeric | — | 4 | 0 | 否 | 否 | — | 当前有效标志 |
| 7 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 删除标志 |
| 8 | `src_sys` | character varying | 64 | — | — | 否 | 否 | — | 来源系统 |
| 9 | `encounter_id` | character varying | 64 | — | — | 否 | 否 | — | 就诊标识 |
| 10 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 |
| 11 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 |
| 12 | `encounter_type_code` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型代码 |
| 13 | `encounter_type_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型编码 |
| 14 | `encounter_type_name` | character varying | 128 | — | — | 否 | 否 | — | 就诊类型名称 |
| 15 | `et_ais_id` | character varying | 64 | — | — | 是 | 是 | — | 急性脑梗死患者记录标识 |
| 16 | `ais_diag_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 急性脑梗死诊断时间 |
| 17 | `onset_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 发病时间 |
| 18 | `arrive_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 到院时间 |
| 19 | `reperfuse_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 再灌注治疗时间 |
| 20 | `discharge_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 出院时间 |
| 21 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 22 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 23 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 24 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键 |
| 25 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 科室标识 |
| 26 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 科室编号 |
| 27 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 科室名称 |
| 28 | `doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医生代理键 |
| 29 | `doctor_id` | character varying | 64 | — | — | 否 | 否 | — | 医生标识 |
| 30 | `doctor_no` | character varying | 64 | — | — | 否 | 否 | — | 医生编号 |
| 31 | `doctor_name` | character varying | 128 | — | — | 否 | 否 | — | 医生名称 |
| 32 | `ais_diag_code` | character varying | 64 | — | — | 否 | 否 | — | 急性脑梗死诊断编码 |
| 33 | `ais_diag_name` | character varying | 128 | — | — | 否 | 否 | — | 急性脑梗死诊断名称 |
| 34 | `reperfuse_type_name` | character varying | 128 | — | — | 否 | 否 | — | 再灌注治疗方式名称 |
| 35 | `ais_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 急性脑梗死患者标志 |
| 36 | `onset_within_6h_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 发病6小时内标志 |
| 37 | `ais_reperfuse_6h_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 发病6小时内再灌注治疗标志 |
| 38 | `valid_ais_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 有效急性脑梗死病例标志 |
| 39 | `ais_reperfuse_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 发病6h内接受再灌注治疗的急性脑梗死标志 |
| 40 | `ais_6h_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 发病6h内的急性脑梗死标志 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；40 列，主键 hosp_scope_soid, et_ais_id, sys_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
