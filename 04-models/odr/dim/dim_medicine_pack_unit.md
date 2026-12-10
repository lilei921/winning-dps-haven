# dim_medicine_pack_unit

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DIM |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dim_medicine_pack_unit` |
| 对象类型 | TABLE |
| 表注释 | dim_药事(med)_药品包装单位 |
| 字段数 | 15 |
| 主键 | `medicine_pack_unit_no` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键 |
| 2 | `hospital_no` | character varying | 32 | — | — | 否 | 否 | — | 医院代码 |
| 3 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 4 | `etl_time` | timestamp without time zone | — | — | — | 否 | 是 | — | 数据加载日期 |
| 5 | `medicine_pack_unit_key` | numeric | — | 19 | 0 | 否 | 是 | — | 药品包装单位代理键 |
| 6 | `medicine_pack_unit_code` | character varying | 128 | — | — | 否 | 是 | — | 药品包装单位代码 |
| 7 | `medicine_pack_unit_no` | character varying | 128 | — | — | 是 | 是 | — | 药品包装单位编码 |
| 8 | `medicine_pack_unit_name` | character varying | 128 | — | — | 否 | 是 | — | 药品包装单位名称 |
| 9 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 10 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统SOID |
| 11 | `enabled_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 启用标志 |
| 12 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建日期 |
| 13 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 修改日期 |
| 14 | `is_current` | numeric | — | 4 | 0 | 否 | 否 | 1 | 是否有效 |
| 15 | `hosp_scope_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院机构SOID |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；15 列，主键 medicine_pack_unit_no。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
