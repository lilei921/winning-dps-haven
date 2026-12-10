# dim_dept_x_ward

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DIM |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dim_dept_x_ward` |
| 对象类型 | TABLE |
| 表注释 | dim_全院(enp)_科室与病区映射关系表 |
| 字段数 | 22 |
| 主键 | `hosp_scope_soid`, `ward_no`, `dept_no`, `sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `dept_hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室所属医院代理键 |
| 2 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 3 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 4 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载日期 |
| 5 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键 |
| 6 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 科室ID |
| 7 | `dept_no` | character varying | 64 | — | — | 是 | 是 | — | 科室代码 |
| 8 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 科室名称 |
| 9 | `ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 病区代理键 |
| 10 | `ward_id` | character varying | 64 | — | — | 否 | 否 | — | 病区ID |
| 11 | `ward_no` | character varying | 64 | — | — | 是 | 是 | — | 病区编码 |
| 12 | `ward_name` | character varying | 128 | — | — | 否 | 否 | — | 病区名称 |
| 13 | `is_current` | numeric | — | 19 | 0 | 否 | 否 | — | 当前是否可用 |
| 14 | `sys_soid` | character varying | 19 | — | — | 是 | 是 | — | 所属系统ID |
| 15 | `ward_hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 病区所属医院代理键 |
| 16 | `ward_self` | character varying | 4 | — | — | 否 | 否 | — | 公共病区标志-废弃 |
| 17 | `comprehensive_ward_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 综合病区标志 |
| 18 | `ward_status` | numeric | — | 4 | 0 | 否 | 否 | — | 病区状态（0,1启用） |
| 19 | `pub_ward_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 公共病区标志 |
| 20 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院机构SOID |
| 21 | `source_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 原科室代码 |
| 22 | `source_ward_no` | character varying | 64 | — | — | 否 | 否 | — | 原病区编码 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；22 列，主键 hosp_scope_soid, ward_no, dept_no, sys_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
