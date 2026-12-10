# dim_sd_code

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DIM |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dim_sd_code` |
| 对象类型 | TABLE |
| 表注释 | dws_单病种(sd)_单病种信息 |
| 字段数 | 23 |
| 主键 | `hosp_scope_soid`, `sd_code` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键 |
| 2 | `hospital_no` | character varying | 32 | — | — | 否 | 否 | — | 医院代码 |
| 3 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 4 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间戳 |
| 5 | `sd_key` | numeric | — | 19 | 0 | 否 | 是 | — | 病种代理键 |
| 6 | `sd_code` | character varying | 64 | — | — | 是 | 是 | — | 病种代码 |
| 7 | `sd_name` | character varying | 128 | — | — | 否 | 是 | — | 病种名称 |
| 8 | `sd_desc` | character varying | 256 | — | — | 否 | 否 | — | 病种描述 |
| 9 | `pinyin` | character varying | 64 | — | — | 否 | 否 | — | 拼音 |
| 10 | `wubi` | character varying | 64 | — | — | 否 | 否 | — | 五笔 |
| 11 | `icd9_dx_code` | character varying | 64 | — | — | 否 | 否 | — | icd9诊断 |
| 12 | `icd10_dx_code` | character varying | 64 | — | — | 否 | 否 | — | icd10诊断 |
| 13 | `icd_dx_code` | character varying | 64 | — | — | 否 | 否 | — | icd11诊断 |
| 14 | `xml_path` | character varying | 256 | — | — | 否 | 否 | — | xml模板路径 |
| 15 | `current_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 当前标志 |
| 16 | `hospital_soid` | character varying | 64 | — | — | 否 | 是 | — | 医院SOID |
| 17 | `sys_soid` | character varying | 64 | — | — | 否 | 是 | — | 系统SOID |
| 18 | `is_del` | smallint | — | 16 | 0 | 否 | 否 | — | 逻辑删除 |
| 19 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建日期时间 |
| 20 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改日期时间 |
| 21 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源系统时间戳 |
| 22 | `is_current` | numeric | — | 4 | 0 | 否 | 否 | 1 | 是否有效 |
| 23 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院机构SOID |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；23 列，主键 hosp_scope_soid, sd_code。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
