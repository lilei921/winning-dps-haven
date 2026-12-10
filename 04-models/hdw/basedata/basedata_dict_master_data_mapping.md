# basedata_dict_master_data_mapping

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `basedata_dict_master_data_mapping` |
| 对象类型 | TABLE |
| 表注释 | — |
| 字段数 | 21 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `source_hospital_oid` | character varying(64) | 64 | — | — | 否 | 否 | — | 源医院oid |
| 2 | `target_hospital_oid` | character varying(64) | 64 | — | — | 否 | 否 | — | 目标医院oid |
| 3 | `collect_type_name` | character varying(256) | 256 | — | — | 否 | 否 | — | 映射采集类型名称 |
| 4 | `task_code` | character varying(128) | 128 | — | — | 否 | 否 | — | 任务编码 |
| 5 | `task_name` | character varying(256) | 256 | — | — | 否 | 否 | — | 任务名称 |
| 6 | `source_task_name` | character varying(256) | 256 | — | — | 否 | 否 | — | 源-任务值对应名称 |
| 7 | `target_task_name` | character varying(256) | 256 | — | — | 否 | 否 | — | 目标-任务值对应名称 |
| 8 | `source_ref_system_oid` | character varying(64) | 64 | — | — | 否 | 否 | — | 源引用系统标识(注意自动注册,使用公共) |
| 9 | `target_ref_system_oid` | character varying(64) | 64 | — | — | 否 | 否 | — | 目标引用系统标识(注意自动注册,使用公共) |
| 10 | `source_data_mapping_code` | character varying(128) | 128 | — | — | 否 | 否 | — | 源-映射编码(具备唯一性) |
| 11 | `source_biz_code` | character varying(128) | 128 | — | — | 否 | 否 | — | 源-业务编码 |
| 12 | `source_data_no` | character varying(128) | 128 | — | — | 否 | 否 | — | 源-数据编号 |
| 13 | `source_data_name` | character varying(128) | 128 | — | — | 否 | 否 | — | 源-数据名称 |
| 14 | `source_data_desc` | character varying(128) | 128 | — | — | 否 | 否 | — | 源-数据描述 |
| 15 | `source_data_status` | character varying(128) | 128 | — | — | 否 | 否 | — | 源-数据状态 |
| 16 | `target_data_mapping_code` | character varying(128) | 128 | — | — | 否 | 否 | — | 目标-映射编码(具备唯一性) |
| 17 | `target_biz_code` | character varying(128) | 128 | — | — | 否 | 否 | — | 目标-业务编码 |
| 18 | `target_data_no` | character varying(128) | 128 | — | — | 否 | 否 | — | 目标-数据编号 |
| 19 | `target_data_name` | character varying(128) | 128 | — | — | 否 | 否 | — | 目标-数据名称 |
| 20 | `target_data_desc` | character varying(128) | 128 | — | — | 否 | 否 | — | 目标-数据描述 |
| 21 | `target_data_status` | character varying(128) | 128 | — | — | 否 | 否 | — | 目标-数据状态 |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；21 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
