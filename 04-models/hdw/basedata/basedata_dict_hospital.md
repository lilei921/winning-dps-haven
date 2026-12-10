# basedata_dict_hospital

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `basedata_dict_hospital` |
| 对象类型 | TABLE |
| 表注释 | — |
| 字段数 | 9 |
| 主键 | `org_oid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `org_oid` | character varying(255) | 255 | — | — | 是 | 是 | — | 组织标识 |
| 2 | `org_id` | character varying(255) | 255 | — | — | 否 | 否 | — | 业务系统自定义标识号，非数据主键 |
| 3 | `org_no` | character varying(255) | 255 | — | — | 否 | 否 | — | 组织编码 |
| 4 | `org_name` | character varying(255) | 255 | — | — | 否 | 否 | — | 组织名称 |
| 5 | `hosp_level_code` | character varying(255) | 255 | — | — | 否 | 否 | — | 医疗机构等级 |
| 6 | `hosp_type_code` | character varying(255) | 255 | — | — | 否 | 否 | — | 组织类型代码(区域机构用) |
| 7 | `ownership` | character varying(255) | 255 | — | — | 否 | 否 | — | 医院性质(公办、民营) |
| 8 | `org_status` | character varying(255) | 255 | — | — | 否 | 否 | — | 组织状态 |
| 9 | `hospital_level_code` | character varying(255) | 255 | — | — | 否 | 否 | — | 医疗机构级别 |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；9 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
