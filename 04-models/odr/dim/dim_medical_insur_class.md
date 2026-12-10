# dim_medical_insur_class

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DIM |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dim_medical_insur_class` |
| 对象类型 | TABLE |
| 表注释 | dim_全院(enp)_医疗保险分类 |
| 字段数 | 20 |
| 主键 | `med_insti_insur_class_no`, `hosp_scope_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键 |
| 2 | `hospital_no` | character varying | 64 | — | — | 否 | 是 | — | 医院代码 |
| 3 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 4 | `etl_time` | timestamp without time zone | — | — | — | 否 | 是 | — | 数据加载日期 |
| 5 | `med_insti_insur_class_key` | numeric | — | 19 | 0 | 否 | 是 | — | 医疗机构的保险分类代理键 |
| 6 | `med_insti_insur_class_id` | character varying | 64 | — | — | 否 | 是 | — | 医疗机构的保险分类标识 |
| 7 | `med_insti_insur_class_name` | character varying | 128 | — | — | 否 | 是 | — | 医疗机构的保险分类名称 |
| 8 | `med_insti_insur_class_no` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构的保险分类编码 |
| 9 | `insur_class_type_code` | character varying | 64 | — | — | 否 | 否 | — | 保险分类方式代码 |
| 10 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | NULL::character varying | 医院SOID |
| 11 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统SOID |
| 12 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建日期时间 |
| 13 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改日期时间 |
| 14 | `is_current` | numeric | — | 4 | 0 | 否 | 否 | 1 | 是否有效 |
| 15 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院机构SOID |
| 16 | `med_insti_insur_class_no_f5` | character varying | 128 | — | — | 否 | 否 | — | 医疗机构的保险分类编码[标化结果] |
| 17 | `source_med_insti_insur_class_no` | character varying | 64 | — | — | 否 | 否 | — | 原医疗机构的保险分类编码 |
| 18 | `stat_standard_no` | character varying | 64 | — | — | 否 | 否 | — | 标准编码 |
| 19 | `stat_standard_name` | character varying | 128 | — | — | 否 | 否 | — | 标准名称 |
| 20 | `stat_standard_key` | numeric | — | 19 | 0 | 否 | 否 | — | 标准代理健 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；20 列，主键 med_insti_insur_class_no, hosp_scope_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
