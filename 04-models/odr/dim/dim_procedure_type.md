# dim_procedure_type

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DIM |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dim_procedure_type` |
| 对象类型 | TABLE |
| 表注释 | dim_消化内镜(endo)_操作类型 |
| 字段数 | 10 |
| 主键 | `hosp_scope_soid`, `sys_soid`, `procedure_type_key` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构SOID 主键组成部分 |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID 主键组成部分 |
| 3 | `procedure_type_key` | numeric | — | 19 | 0 | 是 | 是 | — | 操作类型代理键 主键 |
| 4 | `procedure_type_id` | character varying | 64 | — | — | 否 | 否 | — | 操作类型标识 业务主键 |
| 5 | `procedure_type_no` | character varying | 64 | — | — | 否 | 否 | — | 操作类型编码 操作类型代码 |
| 6 | `procedure_type_name` | character varying | 128 | — | — | 否 | 否 | — | 操作类型名称 操作类型名称 |
| 7 | `procedure_type_level` | character varying | 32 | — | — | 否 | 否 | — | 操作技术等级 一级/二级/三级/四级 |
| 8 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志 0:否,1:是 |
| 9 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 10 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；10 列，主键 hosp_scope_soid, sys_soid, procedure_type_key。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
