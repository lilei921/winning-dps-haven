# child_birth

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `child_birth` |
| 对象类型 | TABLE |
| 表注释 | 儿童出生信息 |
| 字段数 | 56 |
| 主键 | `child_birth_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `child_birth_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `child_document_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `birth_no` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 4 | `birth_at` | date | — | — | — | 否 | 否 | — | — |
| 5 | `gestation_week` | smallint | — | — | — | 否 | 否 | — | — |
| 6 | `gestation_day` | smallint | — | — | — | 否 | 否 | — | — |
| 7 | `dlvr_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `dlvr_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `dlvr_desc` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 10 | `fetus_num` | smallint | — | — | — | 否 | 否 | — | — |
| 11 | `birth_seq` | smallint | — | — | — | 否 | 否 | — | — |
| 12 | `gravidity` | smallint | — | — | — | 否 | 否 | — | — |
| 13 | `parity` | smallint | — | — | — | 否 | 否 | — | — |
| 14 | `high_risk_gest_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `high_risk_gest_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `high_risk_gest_desc` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 17 | `phy_exam_hgt` | numeric(5,2) | — | 5 | 2 | 否 | 否 | — | — |
| 18 | `phy_exam_wt` | numeric(5,0) | — | 5 | 0 | 否 | 否 | — | — |
| 19 | `bmi` | numeric(5,2) | — | 5 | 2 | 否 | 否 | — | — |
| 20 | `early_birth_defect_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `early_birth_defect_cntnt_code` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 22 | `early_birth_defect_desc` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 23 | `later_birth_defect_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `later_birth_defect_cntnt_code` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 25 | `later_birth_defect_desc` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 26 | `one_min_apgar_score` | smallint | — | — | — | 否 | 否 | — | — |
| 27 | `five_min_apgar_score` | smallint | — | — | — | 否 | 否 | — | — |
| 28 | `ten_min_apgar_score` | smallint | — | — | — | 否 | 否 | — | — |
| 29 | `birth_addr_province_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `birth_addr_province_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `birth_addr_province_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 32 | `birth_addr_city_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `birth_addr_city_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `birth_addr_city_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 35 | `birth_addr_county_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `birth_addr_county_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `birth_addr_county_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 38 | `birth_addr_town_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `birth_addr_town_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `birth_addr_town_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 41 | `birth_addr_detail` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 42 | `birth_loc_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 43 | `birth_loc_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 44 | `birth_loc_type_desc` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 45 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 46 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 47 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 48 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 49 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 50 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 51 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 52 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 53 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 54 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 55 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 56 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；56 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
