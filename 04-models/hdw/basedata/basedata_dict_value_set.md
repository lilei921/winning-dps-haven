# basedata_dict_value_set

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `basedata_dict_value_set` |
| 对象类型 | TABLE |
| 表注释 | — |
| 字段数 | 16 |
| 主键 | `value_oid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `concept_domain_oid` | character varying(64) | 64 | — | — | 否 | 否 | — | 概念域OID |
| 2 | `code_system_oid` | character varying(64) | 64 | — | — | 否 | 否 | — | 说明：代码系统OID |
| 3 | `code_system_no` | character varying(64) | 64 | — | — | 否 | 否 | — | 代码系统编码 |
| 4 | `code_system_name` | character varying(128) | 128 | — | — | 否 | 否 | — | 代码系统名称 |
| 5 | `value_oid` | character varying(64) | 64 | — | — | 是 | 是 | — | 值OID |
| 6 | `value_no` | character varying(64) | 64 | — | — | 否 | 否 | — | 值编码 |
| 7 | `value_desc` | character varying(128) | 128 | — | — | 否 | 否 | — | 值含义 |
| 8 | `pinyin` | character varying(255) | 255 | — | — | 否 | 否 | — | 拼音码 |
| 9 | `wubi` | character varying(255) | 255 | — | — | 否 | 否 | — | 五笔码 |
| 10 | `parent_value_oid` | character varying(64) | 64 | — | — | 否 | 否 | — | 上级值OID |
| 11 | `parent_value_no` | character varying(64) | 64 | — | — | 否 | 否 | — | 上级值编码 |
| 12 | `parent_value_name` | character varying(128) | 128 | — | — | 否 | 否 | — | 上级值名称 |
| 13 | `value_status` | character varying(64) | 64 | — | — | 否 | 否 | — | 值状态 |
| 14 | `description` | character varying(256) | 256 | — | — | 否 | 否 | — | 描述 |
| 15 | `seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | 序号 |
| 16 | `mapping_flag` | character varying(64) | 64 | — | — | 否 | 否 | — | 说明：映射标志 |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；16 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
