# dws_endocr_hrc_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_endocr_hrc_d` |
| 对象类型 | TABLE |
| 表注释 | 内分泌科人力资本业务表 |
| 字段数 | 13 |
| 主键 | `sys_soid`, `hosp_scope_soid`, `stat_date_at` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 院区编码 (机构标识) |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统标识 (系统标识) |
| 3 | `stat_date_at` | date | — | — | — | 是 | 是 | — | 快照日期 (业务时间字段) |
| 4 | `hospital_key` | numeric | — | 19 | 0 | 否 | 是 | — | 机构维度键 (关联dim_hospital) |
| 5 | `time_key` | numeric | — | 19 | 0 | 否 | 是 | — | 时间维度键 (关联dim_time) |
| 6 | `dept_key` | numeric | — | 19 | 0 | 否 | 是 | — | 科室维度键 (关联dim_dept) |
| 7 | `endo_doctor_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 内分泌专科医师在岗标志 (1:是,0:否) |
| 8 | `endo_nurse_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 内分泌科病区护士在岗标志 (1:是,0:否) |
| 9 | `clinic_days` | numeric | — | 4 | 0 | 否 | 否 | — | 内分泌科门诊医师出诊天数 |
| 10 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 11 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 12 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志 |
| 13 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；13 列，主键 sys_soid, hosp_scope_soid, stat_date_at。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
