# basedata_dict_chn_dx

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `basedata_dict_chn_dx` |
| 对象类型 | TABLE |
| 表注释 | — |
| 字段数 | 9 |
| 主键 | `diagnosis_oid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `diagnosis_oid` | character varying(255) | 255 | — | — | 是 | 是 | — | 诊断编码OID |
| 2 | `diagnosis_no` | character varying(255) | 255 | — | — | 否 | 否 | — | 诊断编码 |
| 3 | `diagnosis_name` | character varying(255) | 255 | — | — | 否 | 否 | — | 诊断名称 |
| 4 | `diagnosis_status` | character varying(255) | 255 | — | — | 否 | 否 | — | 诊断状态 |
| 5 | `description` | character varying(255) | 255 | — | — | 否 | 否 | — | 诊断名称 |
| 6 | `tcm_disease_name_flag` | character varying(255) | 255 | — | — | 否 | 否 | — | 中医病名标志 |
| 7 | `tcm_syndrome_flag` | character varying(255) | 255 | — | — | 否 | 否 | — | 中医证候标志 |
| 8 | `encounter_type_code_list` | text | — | — | — | 否 | 否 | — | 中医就诊类型代码 |
| 9 | `med_insti_basic_data_mapping` | character varying(10) | 10 | — | — | 否 | 否 | — | 中医诊断医疗保险数据对照 |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；9 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
