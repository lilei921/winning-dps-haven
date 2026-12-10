# ads_bld_transfusion_req_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_bld_transfusion_req_d` |
| 对象类型 | TABLE |
| 表注释 | ads_输血(bld)_输血申请单 |
| 字段数 | 15 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键 |
| 2 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 3 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 4 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 5 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间代理键(接收时间) |
| 6 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键 |
| 7 | `req_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 申请科室代理键 |
| 8 | `req_ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 申请病区代理键 |
| 9 | `req_doctor_by_key` | numeric | — | 19 | 0 | 否 | 否 | — | 申请医生代理键 |
| 10 | `bld_transfusion_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 申请单数量 |
| 11 | `receive_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 接收申请单数 |
| 12 | `fill_spec_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 填写规范标志 |
| 13 | `bld_eligible_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 符合用血条件标志 |
| 14 | `qualified_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 合格申请单数 |
| 15 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统id |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；15 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
