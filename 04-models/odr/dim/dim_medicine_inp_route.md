# dim_medicine_inp_route

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DIM |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dim_medicine_inp_route` |
| 对象类型 | TABLE |
| 表注释 | dim_药事(med)_住院药品用法表 |
| 字段数 | 24 |
| 主键 | `sys_soid`, `inp_route_no`, `hosp_scope_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键 |
| 2 | `hospital_no` | character varying | 32 | — | — | 否 | 否 | — | 医院代码 |
| 3 | `med_insti_no` | character varying | 32 | — | — | 否 | 否 | — | 医疗机构代码 |
| 4 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 5 | `inp_route_key` | numeric | — | 19 | 0 | 否 | 否 | — | 住院药品给药途径代理键 |
| 6 | `inp_route_no` | character varying | 64 | — | — | 是 | 是 | — | 住院药品给药途径编码 |
| 7 | `inp_route_name` | character varying | 128 | — | — | 否 | 否 | — | 住院药品给药途径名称 |
| 8 | `pinyin` | character varying | 64 | — | — | 否 | 否 | — | 拼音 |
| 9 | `wubi` | character varying | 64 | — | — | 否 | 否 | — | 五笔 |
| 10 | `dosage_route_type_no` | character varying | 64 | — | — | 否 | 否 | — | 给药途径类型编码 |
| 11 | `dosage_route_type_name` | character varying | 128 | — | — | 否 | 否 | — | 给药途径类型名称 |
| 12 | `infusion_flag` | smallint | — | 16 | 0 | 否 | 否 | — | 输液标志 |
| 13 | `stat_standard_no` | character varying | 64 | — | — | 否 | 否 | — | 统计标准编码 |
| 14 | `stat_standard_name` | character varying | 128 | — | — | 否 | 否 | — | 统计标准名称 |
| 15 | `source_serial_no` | character varying | 64 | — | — | 否 | 否 | — | 治理来源序列号 |
| 16 | `current_status` | character varying | 64 | — | — | 否 | 否 | — | 当前记录状态 |
| 17 | `hospital_soid` | character varying | 64 | — | — | 否 | 是 | — | 医院ID |
| 18 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统ID |
| 19 | `is_current` | smallint | — | 16 | 0 | 否 | 否 | — | 是否有效 |
| 20 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 21 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 22 | `sys_data_source` | character varying | 32 | — | — | 否 | 否 | — | — |
| 23 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院机构SOID |
| 24 | `source_inp_route_no` | character varying | 64 | — | — | 否 | 否 | — | 原住院药品给药途径编码 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；24 列，主键 sys_soid, inp_route_no, hosp_scope_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
