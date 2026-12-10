# dim_clin_area

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DIM |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dim_clin_area` |
| 对象类型 | TABLE |
| 表注释 | dim_全院(enp)_诊疗区 |
| 字段数 | 22 |
| 主键 | `hosp_scope_soid`, `sys_soid`, `clin_area_no` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键 |
| 2 | `hospital_no` | character varying | 32 | — | — | 否 | 是 | — | 医院代码 |
| 3 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 4 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间戳 |
| 5 | `clin_area_key` | numeric | — | 19 | 0 | 否 | 是 | — | 诊疗区代理键 |
| 6 | `clin_area_type` | character varying | 32 | — | — | 否 | 否 | — | 诊疗区类型 |
| 7 | `clin_area_name` | character varying | 64 | — | — | 否 | 否 | — | 诊疗区名称 |
| 8 | `clin_area_code` | character varying | 64 | — | — | 否 | 是 | — | 诊疗区代码 |
| 9 | `position` | character varying | 128 | — | — | 否 | 否 | — | 位置 |
| 10 | `description` | character varying | 256 | — | — | 否 | 否 | — | 描述 |
| 11 | `status` | smallint | — | 16 | 0 | 否 | 否 | — | 状态  1:启用 0:禁用 |
| 12 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 13 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID |
| 14 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建日期时间 |
| 15 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改日期时间 |
| 16 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源系统时间戳 |
| 17 | `is_current` | numeric | — | 4 | 0 | 否 | 否 | 1 | 是否有效 |
| 18 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院机构SOID |
| 19 | `clin_area_no` | character varying | 64 | — | — | 是 | 是 | — | 诊疗区编码 |
| 20 | `source_clin_area_no` | character varying | 64 | — | — | 否 | 否 | — | 原诊疗区编码 |
| 21 | `stat_standard_no` | character varying | 64 | — | — | 否 | 否 | — | 标准编码 |
| 22 | `stat_standard_name` | character varying | 128 | — | — | 否 | 否 | — | 标准名称 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；22 列，主键 hosp_scope_soid, sys_soid, clin_area_no。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
