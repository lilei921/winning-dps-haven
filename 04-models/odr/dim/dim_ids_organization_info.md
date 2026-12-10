# dim_ids_organization_info

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DIM |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dim_ids_organization_info` |
| 对象类型 | TABLE |
| 表注释 | — |
| 字段数 | 26 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键 |
| 2 | `hospital_no` | character varying | 32 | — | — | 否 | 否 | — | 医院代码 |
| 3 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 4 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间戳 |
| 5 | `ids_org_key` | numeric | — | 19 | 0 | 否 | 是 | — | 机构主键代理键 |
| 6 | `org_id` | numeric | — | 19 | 0 | 否 | 是 | — | 机构主键标识 |
| 7 | `org_status` | numeric | — | 9 | 0 | 否 | 否 | — | 机构状态 98360-启用，98361-停用 |
| 8 | `org_type` | numeric | — | 9 | 0 | 否 | 否 | — | 机构类型 1-中心医院, 2-共同体成员, 3-其他医疗机构, 4-监管机构 |
| 9 | `org_feature` | numeric | — | 9 | 0 | 否 | 否 | — | 机构特色 1-综合,2-专科,3-其他 |
| 10 | `org_level` | numeric | — | 9 | 0 | 否 | 否 | — | 机构等级 1-三级特等医院,2-三级甲等医院,3-三级乙等医院,4-三级丙等医院,5-二级甲等医院,6-二级乙等医院,7-二级丙等医院,8-一级甲等医院,9-一级乙等医院,10-一级丙等医院,11-其他 |
| 11 | `grade_code` | character varying | 64 | — | — | 否 | 否 | — | 等级编码 |
| 12 | `city` | character varying | 128 | — | — | 否 | 否 | — | 城市 |
| 13 | `district` | character varying | 128 | — | — | 否 | 否 | — | 地区 |
| 14 | `org_addr` | character varying | 256 | — | — | 否 | 否 | — | 机构地址 |
| 15 | `org_desc` | character varying | 512 | — | — | 否 | 否 | — | 机构描述 |
| 16 | `org_name` | character varying | 128 | — | — | 否 | 否 | — | 机构名称 |
| 17 | `org_no` | character varying | 64 | — | — | 否 | 否 | — | 机构编码 |
| 18 | `org_phone` | character varying | 128 | — | — | 否 | 否 | — | 联系电话 |
| 19 | `province` | character varying | 64 | — | — | 否 | 否 | — | 省份 |
| 20 | `register_addr` | character varying | 256 | — | — | 否 | 否 | — | 挂号地址 |
| 21 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 22 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建日期时间 |
| 23 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改日期时间 |
| 24 | `sys_soid` | character varying | 32 | — | — | 否 | 否 | — | 系统ID |
| 25 | `is_current` | numeric | — | 4 | 0 | 否 | 否 | 1 | 是否有效 |
| 26 | `hosp_scope_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院机构SOID |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；26 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
