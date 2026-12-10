# basedata_dict_emp_proquacetlist

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `basedata_dict_emp_proquacetlist` |
| 对象类型 | TABLE |
| 表注释 | — |
| 字段数 | 6 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `employee_oid` | character varying(255) | 255 | — | — | 否 | 否 | — | 主表员工标识 |
| 2 | `pro_qua_cet_type_code` | character varying(255) | 255 | — | — | 否 | 否 | — | 专业资格证书类别代码 |
| 3 | `pro_qua_cet_no` | character varying(255) | 255 | — | — | 否 | 否 | — | 专业资格证书号码 |
| 4 | `physician_practice_scope` | character varying(255) | 255 | — | — | 否 | 否 | — | 医师执业范围 |
| 5 | `attachment` | text | — | — | — | 否 | 否 | — | 附件 |
| 6 | `attachment_url` | character varying(1024) | 1024 | — | — | 否 | 否 | — | 附件url |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；6 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
