# basedata_dict_admin_division

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `basedata_dict_admin_division` |
| 对象类型 | TABLE |
| 表注释 | — |
| 字段数 | 16 |
| 主键 | `admin_div_oid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `admin_div_oid` | character varying(255) | 255 | — | — | 是 | 是 | — | 行政区划OID |
| 2 | `admin_div_no` | character varying(255) | 255 | — | — | 否 | 否 | — | 行政区划编码 |
| 3 | `admin_div_name` | character varying(255) | 255 | — | — | 否 | 否 | — | 行政区划名称 |
| 4 | `admin_div_status` | character varying(255) | 255 | — | — | 否 | 否 | — | 行政区划状态 |
| 6 | `parent_admin_div_no` | character varying(255) | 255 | — | — | 否 | 否 | — | 上级行政区划代码 |
| 7 | `parent_admin_div_name` | character varying(255) | 255 | — | — | 否 | 否 | — | 上级行政区划名称 |
| 8 | `admin_div_type_code` | character varying(255) | 255 | — | — | 否 | 否 | — | 行政区划类型代码 |
| 9 | `province_code` | character varying(255) | 255 | — | — | 否 | 否 | — | 省代码 |
| 10 | `city_code` | character varying(255) | 255 | — | — | 否 | 否 | — | 市代码 |
| 11 | `county_code` | character varying(255) | 255 | — | — | 否 | 否 | — | 区县代码 |
| 12 | `full_text` | character varying(255) | 255 | — | — | 否 | 否 | — | 中文全称 |
| 13 | `postal_code` | character varying(255) | 255 | — | — | 否 | 否 | — | 邮政编码 |
| 14 | `town_code` | character varying(255) | 255 | — | — | 否 | 否 | — | 乡（镇、街道办事处）代码 |
| 15 | `village_code` | character varying(255) | 255 | — | — | 否 | 否 | — | 村 |
| 16 | `village_group_code` | character varying(255) | 255 | — | — | 否 | 否 | — | 组（村民小组、居民小区）代码 |
| 17 | `parent_admin_div_oid` | character varying(255) | 255 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；16 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
