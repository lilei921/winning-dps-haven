# ads_inp_visit_inhosp_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_inp_visit_inhosp_d` |
| 对象类型 | TABLE |
| 表注释 | ads_住院(inp)住院就诊_住院在院患者 |
| 字段数 | 15 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键 |
| 2 | `hospital_no` | character varying | 20 | — | — | 否 | 是 | — | 医院代码 |
| 3 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 4 | `etl_time` | timestamp without time zone | — | — | — | 否 | 是 | — | 数据加载时间 |
| 5 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 日期代理键 |
| 6 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键 |
| 7 | `medical_group_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗组代理键 |
| 8 | `ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 病区代理键 |
| 9 | `occupancy_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 占用床日数 |
| 10 | `hospital_soid` | character varying | 64 | — | — | 否 | 是 | — | 医院SOID |
| 11 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | SYS_SOID |
| 12 | `is_del` | integer | — | 32 | 0 | 否 | 是 | 0 | 逻辑删除 |
| 13 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建日期时间 |
| 14 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改日期时间 |
| 15 | `inhosp_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 在院人数 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；15 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
