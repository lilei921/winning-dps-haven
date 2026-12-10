# dws_oper_anes_hrc_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_oper_anes_hrc_d` |
| 对象类型 | TABLE |
| 表注释 | 麻醉专业-麻醉人力资源日快照事实 |
| 字段数 | 27 |
| 主键 | `sys_soid`, `hosp_scope_soid`, `employee_id`, `snapshot_at` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院范围SOID |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 源系统SOID |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院维度代理键 |
| 4 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院编码 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 6 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室维度代理键 |
| 7 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 麻醉科室标识 |
| 8 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 麻醉科室编码 |
| 9 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 麻醉科室名称 |
| 10 | `snapshot_at` | timestamp without time zone | — | — | — | 是 | 是 | — | 快照日期 |
| 11 | `is_current` | numeric | — | 4 | 0 | 否 | 否 | — | 当前有效标志 |
| 12 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志 |
| 13 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL处理时间 |
| 14 | `src_sys` | character varying | 64 | — | — | 否 | 否 | — | 来源系统标识 |
| 15 | `employee_key` | numeric | — | 19 | 0 | 否 | 否 | — | 员工维度代理键 |
| 16 | `employee_id` | character varying | 64 | — | — | 是 | 是 | — | 员工标识 |
| 17 | `employee_no` | character varying | 64 | — | — | 否 | 否 | — | 员工编码 |
| 18 | `employee_name` | character varying | 64 | — | — | 否 | 否 | — | 员工姓名 |
| 19 | `anes_dept_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 麻醉科归属标志 |
| 20 | `anes_doctor_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 麻醉专职医师标志 |
| 21 | `anes_nurse_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 麻醉专职护士标志 |
| 22 | `cert_valid_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 麻醉执业资质有效标志 |
| 23 | `fod_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 固定在岗麻醉医师标志 |
| 24 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源数据ETL时间 |
| 25 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 源系统数据来源标识 |
| 26 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 源记录创建时间 |
| 27 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 源记录修改时间 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；27 列，主键 sys_soid, hosp_scope_soid, employee_id, snapshot_at。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
