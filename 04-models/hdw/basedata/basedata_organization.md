# basedata_organization

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `basedata_organization` |
| 对象类型 | TABLE |
| 表注释 | 组织机构表 |
| 字段数 | 46 |
| 主键 | `id` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `id` | character varying(255) | 255 | — | — | 是 | 是 | — | 机构ID;无意义的唯一标识符 |
| 2 | `code_system_id` | character varying(255) | 255 | — | — | 否 | 是 | — | 编码体系ID |
| 3 | `code_system_code` | character varying(255) | 255 | — | — | 否 | 否 | — | 编码体系编码 |
| 4 | `code_system_name` | character varying(255) | 255 | — | — | 否 | 否 | — | 编码体系名称 |
| 5 | `parent_id` | character varying(255) | 255 | — | — | 否 | 否 | — | 上级机构ID |
| 6 | `unified_social_credit_code` | character varying(255) | 255 | — | — | 否 | 否 | — | 统一社会信用代码 |
| 7 | `code` | character varying(255) | 255 | — | — | 否 | 是 | — | 机构编码 |
| 8 | `name` | character varying(255) | 255 | — | — | 否 | 是 | — | 机构名称 |
| 9 | `short_name` | character varying(255) | 255 | — | — | 否 | 否 | — | 机构简称 |
| 10 | `pinyin` | character varying(255) | 255 | — | — | 否 | 否 | — | 机构名称拼音码 |
| 11 | `wubi` | character varying(255) | 255 | — | — | 否 | 否 | — | 机构名称五笔码 |
| 12 | `brief_introduction` | character varying(255) | 255 | — | — | 否 | 否 | — | 机构简介 |
| 13 | `address_code` | character varying(255) | 255 | — | — | 否 | 否 | — | 所在地行政区划编码（街道） |
| 14 | `address` | character varying(255) | 255 | — | — | 否 | 否 | — | 详细地址 |
| 15 | `establishment_date` | character varying(255) | 255 | — | — | 否 | 否 | — | 成立日期 |
| 16 | `telephone_no` | character varying(255) | 255 | — | — | 否 | 否 | — | 联系电话 |
| 17 | `official_website` | character varying(255) | 255 | — | — | 否 | 否 | — | 官方网站 |
| 18 | `legal_representative` | character varying(255) | 255 | — | — | 否 | 否 | — | 法定代表人 |
| 19 | `legal_representative_idcard_type` | character varying(255) | 255 | — | — | 否 | 否 | — | 法定代表人证件类型代码 |
| 20 | `legal_representative_idcard_no` | character varying(255) | 255 | — | — | 否 | 否 | — | 法定代表人证件号码 |
| 21 | `economic_category` | character varying(255) | 255 | — | — | 否 | 否 | — | 经济类型分类;GB/T 12402-2000 |
| 22 | `health_institution_category` | character varying(255) | 255 | — | — | 否 | 否 | — | 卫生机构（组织）分类;WS218-2002 |
| 23 | `classification_management_code` | character varying(255) | 255 | — | — | 否 | 否 | — | 机构分类管理代码 |
| 24 | `subordination_code` | character varying(255) | 255 | — | — | 否 | 否 | — | 隶属关系代码;GBT12404—1997 |
| 25 | `hospital_classification` | character varying(255) | 255 | — | — | 否 | 否 | — | 医院级别 |
| 26 | `hospital_classification_level` | character varying(255) | 255 | — | — | 否 | 否 | — | 医院等级 |
| 27 | `created_by` | character varying(255) | 255 | — | — | 否 | 否 | — | 创建人 |
| 28 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 29 | `updated_by` | character varying(255) | 255 | — | — | 否 | 否 | — | 更新人 |
| 30 | `updated_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 更新时间 |
| 31 | `is_del` | character varying(255) | 255 | — | — | 否 | 否 | — | 逻辑删除 |
| 32 | `is_institution` | character varying(1) | 1 | — | — | 否 | 是 | '2'::character varying | — |
| 33 | `is_mapping_done` | character varying(1) | 1 | — | — | 否 | 否 | — | — |
| 34 | `is_valueset_done` | character varying(1) | 1 | — | — | 否 | 否 | — | — |
| 35 | `is_master_done` | character varying(1) | 1 | — | — | 否 | 否 | — | — |
| 36 | `district_code` | character varying(64) | 64 | — | — | 否 | 否 | — | 区县编码 |
| 37 | `district_name` | character varying(256) | 256 | — | — | 否 | 否 | — | 区县名称 |
| 38 | `county_medical_community_code` | character varying(64) | 64 | — | — | 否 | 否 | — | 县域医共体编码 |
| 39 | `county_medical_community_name` | character varying(256) | 256 | — | — | 否 | 否 | — | 县域医共体名称 |
| 40 | `grassroots_flag` | character varying(10) | 10 | — | — | 否 | 否 | — | 基层标记 |
| 41 | `org_sort` | character varying(64) | 64 | — | — | 否 | 否 | — | 排序 |
| 42 | `is_county_medical_community` | character varying(10) | 10 | — | — | 否 | 否 | — | 是否医共体单位 |
| 43 | `mdm_oid` | character varying(255) | 255 | — | — | 否 | 否 | — | — |
| 44 | `parent_mdm_oid` | character varying(255) | 255 | — | — | 否 | 否 | — | — |
| 45 | `hospital_district_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 46 | `hospital_district_id` | character varying(255) | 255 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；46 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
