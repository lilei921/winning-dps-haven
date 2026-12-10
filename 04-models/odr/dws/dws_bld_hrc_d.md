# dws_bld_hrc_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_bld_hrc_d` |
| 对象类型 | TABLE |
| 表注释 | dws_输血(bld)_临床用血人力统计 |
| 字段数 | 24 |
| 主键 | `snapshot_at`, `bld_tech_id`, `sys_soid`, `hosp_scope_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `snapshot_at` | timestamp without time zone | — | — | — | 是 | 是 | — | 快照时间,主键4 |
| 2 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键 |
| 3 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 4 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 5 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 6 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院机构soid,主键2 |
| 7 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 8 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 9 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID,主键3 |
| 10 | `is_del` | integer | — | 32 | 0 | 否 | 否 | — | 逻辑删除 0:否 1:是 |
| 11 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建日期时间 |
| 12 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改日期时间 |
| 13 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 14 | `report_detail_id` | character varying | 64 | — | — | 否 | 否 | — | 报告明细标识 |
| 15 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键 |
| 16 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 科室标识 |
| 17 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 科室编码 |
| 18 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 科室名称 |
| 19 | `bld_tech_id` | character varying | 64 | — | — | 是 | 是 | — | 输血人员标识，主键1 |
| 20 | `bld_tech_no` | character varying | 64 | — | — | 否 | 否 | — | 输血人员编码 |
| 21 | `bld_tech_name` | character varying | 64 | — | — | 否 | 否 | — | 输血人员姓名 |
| 22 | `bt_ftpt_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 输血专业技术人员 |
| 23 | `statistic_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 统计标志 |
| 24 | `prof_tech_staff_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 专职输血专业技术人员标志，1=是，0=否；来源 BLD_QCTAG_HRC.PROF_TECH_STAFF_FLAG |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；24 列，主键 snapshot_at, bld_tech_id, sys_soid, hosp_scope_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
