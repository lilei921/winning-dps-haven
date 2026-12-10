# dws_icu_trans_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_icu_trans_d` |
| 对象类型 | TABLE |
| 表注释 | dws_重症医学(icu)_ICU转区业务日表 |
| 字段数 | 35 |
| 主键 | `hosp_scope_soid`, `trans_id`, `sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构 |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统来源 |
| 3 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 4 | `updated_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 更新时间 |
| 5 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 6 | `is_current` | numeric | — | 4 | 0 | 否 | 否 | — | 当前有效标志，1:是,0:否 |
| 7 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 删除标志，1:删除,0:正常 |
| 8 | `src_sys` | character varying | 64 | — | — | 否 | 否 | — | 来源系统 |
| 9 | `encounter_id` | character varying | 64 | — | — | 否 | 否 | — | 住院就诊标识 |
| 10 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 |
| 11 | `trans_id` | character varying | 64 | — | — | 是 | 是 | — | 转区记录标识 |
| 12 | `trans_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 转区时间，主要统计时间 |
| 13 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 14 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 15 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院soid |
| 16 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键 |
| 17 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 科室标识 |
| 18 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 科室编号 |
| 19 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 科室名称 |
| 20 | `ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 病区代理键 |
| 21 | `ward_id` | character varying | 64 | — | — | 否 | 否 | — | 病区标识 |
| 22 | `ward_no` | character varying | 64 | — | — | 否 | 否 | — | 病区编号 |
| 23 | `ward_name` | character varying | 64 | — | — | 否 | 否 | — | 病区名称 |
| 24 | `doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医生代理键 |
| 25 | `doctor_id` | character varying | 64 | — | — | 否 | 否 | — | 医生标识 |
| 26 | `doctor_no` | character varying | 64 | — | — | 否 | 否 | — | 医生编号 |
| 27 | `doctor_name` | character varying | 64 | — | — | 否 | 否 | — | 医生名称 |
| 28 | `trans_type` | character varying | 64 | — | — | 否 | 否 | — | 转区类型，转入/转出 |
| 29 | `from_dept` | character varying | 128 | — | — | 否 | 否 | — | 转出科室 |
| 30 | `to_dept` | character varying | 128 | — | — | 否 | 否 | — | 转入科室 |
| 31 | `trans_reason` | character varying | 256 | — | — | 否 | 否 | — | 转区原因 |
| 32 | `surgery_trans_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术转ICU标志，1:是,0:否 |
| 33 | `unplanned_icu_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 非计划转入ICU标志，1:是,0:否;术中/术后非计划 |
| 34 | `return_48h_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 48h内重返ICU标志，1:是,0:否;转出后48h内重返 |
| 35 | `valid_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 有效转区标志，1:有效,0:取消 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；35 列，主键 hosp_scope_soid, trans_id, sys_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
