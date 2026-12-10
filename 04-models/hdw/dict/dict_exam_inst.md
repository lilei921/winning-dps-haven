# dict_exam_inst

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `dict_exam_inst` |
| 对象类型 | TABLE |
| 表注释 | 字典-检查仪器 |
| 字段数 | 27 |
| 主键 | `exam_inst_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `serial_no` | integer | — | — | — | 否 | 是 | nextval('dict_exam_inst_serial_no_seq'::regclass) | — |
| 2 | `exam_inst_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 3 | `exam_inst_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `exam_inst_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 5 | `pinyin` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `wubi` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 9 | `dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `device_type_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 11 | `device_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `inspection_date` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 13 | `next_inspection_date` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 14 | `use_status_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 15 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 17 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 18 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 19 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 20 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 21 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 23 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 24 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 25 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 26 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；27 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
