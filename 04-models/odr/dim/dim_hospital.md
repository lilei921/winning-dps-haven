# dim_hospital

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DIM |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dim_hospital` |
| 对象类型 | TABLE |
| 表注释 | dim_全院(enp)_医院 |
| 字段数 | 49 |
| 主键 | `hospital_no` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 是 | — | 医院代理键 |
| 2 | `hospital_no` | character varying | 64 | — | — | 是 | 是 | — | 医院代码 |
| 3 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 4 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载日期 |
| 5 | `hospital_name` | character varying | 64 | — | — | 否 | 否 | — | 医院名称 |
| 6 | `is_current` | numeric | — | 19 | 0 | 否 | 否 | — | 是否有效 |
| 7 | `short_name` | character varying | 50 | — | — | 否 | 否 | — | 简称 |
| 8 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | ''::character varying | 系统SOID |
| 9 | `stat_standard_hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 标准代理健 |
| 10 | `stat_standard_hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 标准编码 |
| 11 | `stat_standard_hospital_name` | character varying | 128 | — | — | 否 | 否 | — | 标准名称 |
| 12 | `hosp_scope_soid` | character varying | 64 | — | — | 否 | 否 | — | 集团医院代码 |
| 13 | `hosp_scope_name` | character varying | 255 | — | — | 否 | 否 | — | 集团医院名称 |
| 14 | `hosp_scope_key` | numeric | — | 19 | 0 | 否 | 否 | — | 集团医院代理键 |
| 15 | `hosp_scope_no` | character varying | 64 | — | — | 否 | 否 | — | 集团医院代码(冗) |
| 16 | `hospital_no_f5` | character varying | 32 | — | — | 否 | 否 | — | 医院代码[标化结果] |
| 17 | `source_hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 源医院代码 |
| 18 | `superior_org_code` | character varying | 64 | — | — | 否 | 否 | — | 上级机构编码 |
| 19 | `superior_org_name` | character varying | 256 | — | — | 否 | 否 | — | 上级机构名称 |
| 20 | `district_code` | character varying | 64 | — | — | 否 | 否 | — | 区县编码 |
| 21 | `district_name` | character varying | 256 | — | — | 否 | 否 | — | 区县名称 |
| 22 | `city_code` | character varying | 64 | — | — | 否 | 否 | — | 市级编码 |
| 23 | `city_name` | character varying | 256 | — | — | 否 | 否 | — | 市级名称 |
| 24 | `province_code` | character varying | 64 | — | — | 否 | 否 | — | 省级编码 |
| 25 | `province_name` | character varying | 256 | — | — | 否 | 否 | — | 省级名称 |
| 26 | `county_medical_community_code` | character varying | 64 | — | — | 否 | 否 | — | 县域医共体编码 |
| 27 | `county_medical_community_name` | character varying | 256 | — | — | 否 | 否 | — | 县域医共体名称 |
| 28 | `medical_consortium_code` | character varying | 64 | — | — | 否 | 否 | — | 医联体编码 |
| 29 | `medical_consortium_name` | character varying | 256 | — | — | 否 | 否 | — | 医联体名称 |
| 30 | `grassroots_flag` | character varying | 10 | — | — | 否 | 否 | — | 基层标记 |
| 31 | `org_type_code` | character varying | 64 | — | — | 否 | 否 | — | 机构类别代码 |
| 32 | `org_type_name` | character varying | 256 | — | — | 否 | 否 | — | 机构类别名称 |
| 33 | `hospital_level_code` | character varying | 64 | — | — | 否 | 否 | — | 医院等级代码 |
| 34 | `hospital_level_name` | character varying | 256 | — | — | 否 | 否 | — | 医院等级名称 |
| 35 | `institutional_nature_code` | character varying | 64 | — | — | 否 | 否 | — | 机构性质编码 |
| 36 | `institutional_nature_name` | character varying | 256 | — | — | 否 | 否 | — | 机构性质名称 |
| 37 | `org_sort` | character varying | 64 | — | — | 否 | 否 | — | 排序 |
| 38 | `org_subclass_type_code` | character varying | 64 | — | — | 否 | 否 | — | 机构类别代码（小类） |
| 39 | `org_subclass_type_name` | character varying | 64 | — | — | 否 | 否 | — | 机构类别名称（小类） |
| 40 | `is_public_hospital` | character varying | 64 | — | — | 否 | 否 | — | 是否公立医院 |
| 41 | `hospital_grad_code` | character varying | 64 | — | — | 否 | 否 | — | 医院等级代码（等） |
| 42 | `hospital_grad_name` | character varying | 64 | — | — | 否 | 否 | — | 医院等级名称（等） |
| 43 | `is_county_medical_community` | character varying | 10 | — | — | 否 | 否 | — | 是否医共体单位 |
| 44 | `org_type_zdy1_code` | character varying | 64 | — | — | 否 | 否 | — | 机构类别代码（自定义1） |
| 45 | `org_type_zdy1_name` | character varying | 64 | — | — | 否 | 否 | — | 机构类别名称（自定义1） |
| 46 | `org_address` | character varying | 500 | — | — | 否 | 否 | — | 机构地址 |
| 47 | `superior_org_sort` | integer | — | 32 | 0 | 否 | 否 | — | 上级机构排序 |
| 48 | `hosp_grade_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院等级代理键 |
| 49 | `superior_org_short_name` | character varying | 64 | — | — | 否 | 否 | — | 上级机构简称 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；49 列，主键 hospital_no。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
