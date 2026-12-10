# dws_mahp_mra_hrc_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_mahp_mra_hrc_d` |
| 对象类型 | TABLE |
| 表注释 | dws_医政(mahp)_员工工作负荷_HRC_D |
| 字段数 | 27 |
| 主键 | `snapshot_at`, `sys_soid`, `report_detail_id`, `hosp_scope_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院范围SOID (医院范围必填) |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID (系统必填) |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键 (关联dim_hospital) |
| 4 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院编号 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 6 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源ETL时间 |
| 7 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 8 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志 (0:否,1:是) |
| 9 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 10 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 修改时间 |
| 11 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据抽取时间 |
| 12 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键 (关联dim_dept) |
| 13 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 科室标识 |
| 14 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 科室编号 |
| 15 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 科室名称 |
| 16 | `snapshot_at` | timestamp without time zone | — | — | — | 是 | 是 | — | 快照时间 (快照时间戳(月末0:00)) |
| 17 | `snapshot_rpt_dt` | character varying | 10 | — | — | 否 | 否 | — | 快照报表日期 (取每月1号，字符串存储格式yyyy_mm_dd) |
| 18 | `employee_key` | numeric | — | 19 | 0 | 否 | 否 | — | 员工代理键 (关联员工维度表) |
| 19 | `employee_id` | character varying | 64 | — | — | 否 | 否 | — | 员工标识 (源系统员工ID) |
| 20 | `employee_no` | character varying | 64 | — | — | 否 | 否 | — | 员工编号 (业务主键) |
| 21 | `employee_name` | character varying | 128 | — | — | 否 | 否 | — | 员工姓名 |
| 22 | `work_month` | character varying | 32 | — | — | 否 | 否 | — | 工作月份 (YYYY-MM格式) |
| 23 | `actual_work_duration` | numeric | — | 19 | 4 | 否 | 否 | — | 实际工作时数(小时) (当月实际工作月数，计为1个人月) |
| 24 | `ip_admin_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 住院行政人员标志 (1:是(任职住院行政/门诊/超声/装配/归档/打印/质控/统计),0:否) |
| 25 | `op_admin_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 门诊行政人员标志 (1:是(任职门诊行政/装配/归档/打印/质控/统计),0:否) |
| 26 | `coder_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 病案编码人员标志 |
| 27 | `report_detail_id` | character varying | 64 | — | — | 是 | 是 | — | — |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；27 列，主键 snapshot_at, sys_soid, report_detail_id, hosp_scope_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
