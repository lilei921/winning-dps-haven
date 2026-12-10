# basedata_dict_employee

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `basedata_dict_employee` |
| 对象类型 | TABLE |
| 表注释 | — |
| 字段数 | 22 |
| 主键 | `employee_oid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `employee_oid` | character varying(255) | 255 | — | — | 是 | 是 | — | 员工标识 |
| 2 | `employee_no` | character varying(255) | 255 | — | — | 否 | 否 | — | 员工编码 |
| 3 | `employee_name` | character varying(255) | 255 | — | — | 否 | 否 | — | 员工姓名 |
| 4 | `gender_code` | character varying(255) | 255 | — | — | 否 | 否 | — | 性别代码 |
| 5 | `birth_date` | character varying(255) | 255 | — | — | 否 | 否 | — | 出生日期 |
| 6 | `employee_intro` | character varying(1024) | 1024 | — | — | 否 | 否 | — | 员工简介 |
| 7 | `expertise_code` | character varying(255) | 255 | — | — | 否 | 否 | — | 专业技术职务代码 |
| 8 | `employment_type_code` | character varying(255) | 255 | — | — | 否 | 否 | — | 职工类型代码 |
| 9 | `marital_status_code` | character varying(255) | 255 | — | — | 否 | 否 | — | 婚姻状况代码 |
| 10 | `personal_work_start_date` | character varying(255) | 255 | — | — | 否 | 否 | — | 入职日期 |
| 11 | `personal_work_end_date` | character varying(255) | 255 | — | — | 否 | 否 | — | 离职日期 |
| 12 | `employment_profile` | character varying(255) | 255 | — | — | 否 | 否 | — | 员工特长 |
| 13 | `employment_status` | character varying(255) | 255 | — | — | 否 | 否 | — | 在职状态 |
| 14 | `employee_status` | character varying(255) | 255 | — | — | 否 | 否 | — | 员工状态 |
| 15 | `associated_dept_oid` | character varying(64) | 64 | — | — | 否 | 否 | — | 隶属科室标识 |
| 16 | `service_dept_oid_list` | text | — | — | — | 否 | 否 | — | 员工服务科室 |
| 17 | `employee_telecom_list` | character varying(255) | 255 | — | — | 否 | 否 | — | 员工联系方式 |
| 18 | `employee_idcard_list` | character varying(255) | 255 | — | — | 否 | 否 | — | 员工证件 |
| 19 | `pro_qua_cet_list` | character varying(255) | 255 | — | — | 否 | 否 | — | 员工专业资格证书 |
| 20 | `service_org_oid_list` | text | — | — | — | 否 | 否 | — | 员工服务院区 |
| 21 | `occup_category` | character varying(255) | 255 | — | — | 否 | 否 | — | 职业类别 |
| 22 | `staffing` | character varying(255) | 255 | — | — | 否 | 否 | — | 人员编制 |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；22 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
