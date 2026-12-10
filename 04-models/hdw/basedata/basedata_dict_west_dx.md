# basedata_dict_west_dx

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `basedata_dict_west_dx` |
| 对象类型 | TABLE |
| 表注释 | — |
| 字段数 | 6 |
| 主键 | `dz_classifi_code_oid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `dz_classifi_code_oid` | character varying(255) | 255 | — | — | 是 | 是 | — | 疾病分类代码OID |
| 2 | `dz_classifi_code_no` | character varying(255) | 255 | — | — | 否 | 否 | — | 疾病分类代码编码 |
| 3 | `dz_classifi_code_name` | character varying(255) | 255 | — | — | 否 | 否 | — | 疾病分类代码名称 |
| 4 | `dz_classifi_status` | character varying(255) | 255 | — | — | 否 | 否 | — | 疾病分类代码状态 |
| 5 | `encounter_type_code_list` | character varying(255) | 255 | — | — | 否 | 否 | — | 疾病分类与代码就诊类型 |
| 6 | `med_insti_basic_data_mapping` | text | — | — | — | 否 | 否 | — | 西医诊断医疗保险数据对照 |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；6 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
