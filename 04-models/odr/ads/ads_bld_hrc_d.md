# ads_bld_hrc_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_bld_hrc_d` |
| 对象类型 | TABLE |
| 表注释 | ads_输血(bld)_临床用血人力统计 |
| 字段数 | 21 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间代理键（snapshot_at） |
| 2 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键 |
| 3 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 4 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 5 | `hosp_scope_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院机构soid |
| 6 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 7 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 8 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统SOID |
| 9 | `is_del` | integer | — | 32 | 0 | 否 | 否 | — | 逻辑删除 0:否 1:是 |
| 10 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 11 | `report_detail_id` | character varying | 64 | — | — | 否 | 否 | — | 报告明细标识 |
| 12 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键 |
| 13 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 科室标识 |
| 14 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 科室编码 |
| 15 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 科室名称 |
| 16 | `bld_tech_id` | character varying | 64 | — | — | 否 | 否 | — | 输血人员标识,主键 |
| 17 | `bld_tech_no` | character varying | 64 | — | — | 否 | 否 | — | 输血人员编码 |
| 18 | `bld_tech_name` | character varying | 128 | — | — | 否 | 否 | — | 输血人员姓名 |
| 19 | `bt_ftpt_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 输血专业技术人员 |
| 20 | `statistic_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 统计标志 |
| 21 | `prof_tech_staff_qty` | numeric | — | 19 | 0 | 否 | 否 | 0 | 专职输血专业技术人员计数标记；指标层按快照、机构、科室、人员去重汇总 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；21 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
