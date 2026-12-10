# dws_icu_cath_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_icu_cath_d` |
| 对象类型 | TABLE |
| 表注释 | dws_重症医学(icu)_ICU血管导管管理日表 |
| 字段数 | 32 |
| 主键 | `hosp_scope_soid`, `cath_id`, `sys_soid` |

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
| 11 | `cath_id` | character varying | 64 | — | — | 是 | 是 | — | 血管导管记录标识 |
| 12 | `cath_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 导管置入时间，主要统计时间 |
| 13 | `cath_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 导管拔除时间 |
| 14 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 15 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 16 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院soid |
| 17 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键 |
| 18 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 科室标识 |
| 19 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 科室编号 |
| 20 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 科室名称 |
| 21 | `ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 病区代理键 |
| 22 | `ward_id` | character varying | 64 | — | — | 否 | 否 | — | 病区标识 |
| 23 | `ward_no` | character varying | 64 | — | — | 否 | 否 | — | 病区编号 |
| 24 | `ward_name` | character varying | 64 | — | — | 否 | 否 | — | 病区名称 |
| 25 | `doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医生代理键 |
| 26 | `doctor_id` | character varying | 64 | — | — | 否 | 否 | — | 医生标识 |
| 27 | `doctor_no` | character varying | 64 | — | — | 否 | 否 | — | 医生编号 |
| 28 | `doctor_name` | character varying | 64 | — | — | 否 | 否 | — | 医生名称 |
| 29 | `cath_type` | character varying | 64 | — | — | 否 | 否 | — | 导管类型，CVC/PICC/PORT/脐静脉 |
| 30 | `cath_days` | numeric | — | 19 | 2 | 否 | 否 | — | 导管使用天数 |
| 31 | `crbsi_flag` | numeric | — | 4 | 0 | 否 | 否 | — | CRBSI感染标志，1:是,0:否;导管相关血流感染 |
| 32 | `valid_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 有效使用标志，1:有效,0:无效 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；32 列，主键 hosp_scope_soid, cath_id, sys_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
