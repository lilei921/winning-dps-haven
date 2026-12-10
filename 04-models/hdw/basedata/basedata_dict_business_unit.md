# basedata_dict_business_unit

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `basedata_dict_business_unit` |
| 对象类型 | TABLE |
| 表注释 | — |
| 字段数 | 14 |
| 主键 | `org_oid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `org_oid` | character varying(255) | 255 | — | — | 是 | 是 | — | 组织标识 |
| 2 | `org_no` | character varying(255) | 255 | — | — | 否 | 否 | — | 组织编码 |
| 3 | `org_name` | character varying(255) | 255 | — | — | 否 | 否 | — | 组织名称 |
| 4 | `org_desc` | character varying(255) | 255 | — | — | 否 | 否 | — | 组织介绍 |
| 5 | `org_level_code` | character varying(255) | 255 | — | — | 否 | 否 | — | 科室级别 |
| 6 | `parent_org_oid` | character varying(255) | 255 | — | — | 否 | 否 | — | 上级组织标识 |
| 7 | `parent_org_no` | character varying(255) | 255 | — | — | 否 | 否 | — | 上级组织编码 |
| 8 | `parent_org_name` | character varying(255) | 255 | — | — | 否 | 否 | — | 上级组织名称 |
| 9 | `org_status` | character varying(255) | 255 | — | — | 否 | 否 | — | 组织状态 |
| 10 | `service_org_oid` | character varying(255) | 255 | — | — | 否 | 否 | — | 服务院区 |
| 11 | `encounter_type_code_list` | text | — | — | — | 否 | 否 | — | 组织开展就诊类型 |
| 12 | `bu_type_code_list` | text | — | — | — | 否 | 否 | — | 业务单元类型 |
| 13 | `med_insti_basic_data_mapping` | character varying(10) | 10 | — | — | 否 | 否 | — | 贯标码 |
| 14 | `clinical_specialty_code` | character varying(255) | 255 | — | — | 否 | 否 | — | 诊疗科目 |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；14 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
