# ads_pai_hrc_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_pai_hrc_d` |
| 对象类型 | TABLE |
| 表注释 | ADS_疼痛(pai)_疼痛专业-人力资源快照表（快照类） |
| 字段数 | 23 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 2 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院维度键 |
| 3 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间代理键（快照时间） |
| 4 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室维度键 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院范围标识 |
| 6 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统标识 |
| 7 | `employee_key` | numeric | — | 19 | 0 | 否 | 否 | — | 员工主键 |
| 8 | `employee_id` | character varying | 64 | — | — | 否 | 否 | — | 员工ID（人员去重计数标识） |
| 9 | `employee_no` | character varying | 64 | — | — | 否 | 否 | — | 员工工号 |
| 10 | `employee_name` | character varying | 128 | — | — | 否 | 否 | — | 员工姓名 |
| 11 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院编码 |
| 12 | `hosp_scope_soid` | character varying | 64 | — | — | 否 | 否 | — | 院区范围标识 |
| 13 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 科室ID |
| 14 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 科室编号 |
| 15 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 科室名称 |
| 16 | `fulltime_doc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 疼痛科专职医师标志 1:疼痛科专职执业医师 0:否 |
| 17 | `fulltime_nur_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 疼痛科专职护士标志 1:疼痛科专职注册护士 0:否 |
| 18 | `pai_dept_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 疼痛科科室标志 1:DEPT_NAME为疼痛科 0:否 |
| 19 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表ETL时间 |
| 20 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 数据来源 |
| 21 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志 |
| 22 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 23 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；23 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
