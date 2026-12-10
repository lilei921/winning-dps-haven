# dws_oper_surg_type_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_oper_surg_type_d` |
| 对象类型 | TABLE |
| 表注释 | dws_手术与麻醉(oper)_手术术种字典快照 |
| 字段数 | 27 |
| 主键 | `hosp_scope_soid`, `surgery_type_code`, `snapshot_date`, `hospital_soid`, `sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `icd9cm3_4digit_code` | character varying | 64 | — | — | 否 | 否 | — | ICD-9-CM-3四位亚目编码 |
| 2 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构SOID |
| 3 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID |
| 4 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 5 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 6 | `hospital_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院SOID |
| 7 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 8 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 9 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志 |
| 10 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 11 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |
| 12 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 13 | `surgery_type_code` | character varying | 64 | — | — | 是 | 是 | — | 术种代码 |
| 14 | `surgery_type_no` | character varying | 64 | — | — | 否 | 否 | — | 术种编码 |
| 15 | `snapshot_date` | date | — | — | — | 是 | 是 | — | 快照日期 |
| 16 | `registration_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 备案时间 |
| 17 | `last_performed_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 最近实际开展时间 |
| 18 | `surgery_type_name` | character varying | 256 | — | — | 否 | 否 | — | 术种名称 |
| 19 | `surgery_level_key` | numeric | — | 19 | 0 | 否 | 否 | — | 手术分级代理键 |
| 20 | `surgery_level_code` | character varying | 64 | — | — | 否 | 否 | — | 手术分级代码 |
| 21 | `surgery_level_name` | character varying | 128 | — | — | 否 | 否 | — | 手术分级名称 |
| 22 | `surgery_level3_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 三级手术标识 |
| 23 | `surgery_level4_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 四级手术标识 |
| 24 | `registered_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 备案标识 |
| 25 | `actual_performed_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 实际开展标识 |
| 26 | `last_performed_at` | timestamp without time zone | — | — | — | 否 | 否 | — | LAST_PERFORMED_TIME |
| 27 | `registration_at` | timestamp without time zone | — | — | — | 否 | 否 | — | REGISTRATION_TIME |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；27 列，主键 hosp_scope_soid, surgery_type_code, snapshot_date, hospital_soid, sys_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
