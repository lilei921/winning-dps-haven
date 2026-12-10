# dim_hai_dict_org_info_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DIM |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dim_hai_dict_org_info_d` |
| 对象类型 | TABLE |
| 表注释 | dim_医院感染(hai)_院感组织机构信息 |
| 字段数 | 27 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键 |
| 2 | `hospital_no` | character varying | 32 | — | — | 否 | 否 | — | 医院代码 |
| 3 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 4 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 5 | `hai_dict_org_info_id` | character varying | 64 | — | — | 否 | 否 | — | 组织机构信息标识 |
| 6 | `code` | character varying | 32 | — | — | 否 | 否 | — | 编码 |
| 7 | `name` | character varying | 256 | — | — | 否 | 否 | — | 名称 |
| 8 | `org_cls` | integer | — | 32 | 0 | 否 | 否 | — | 0 : 院区 1:科室 2:病区 |
| 9 | `parent_code` | character varying | 32 | — | — | 否 | 否 | — | 父结点编码 |
| 10 | `created_by` | character varying | 32 | — | — | 否 | 否 | — | 创建者 |
| 11 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 12 | `modified_by` | character varying | 32 | — | — | 否 | 否 | — | 修改者 |
| 13 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 修改日期 |
| 14 | `has_delete` | integer | — | 32 | 0 | 否 | 否 | — | 逻辑删除 0:未删除 1:已删除 |
| 15 | `has_used` | integer | — | 32 | 0 | 否 | 否 | — | 启用标识 0:停用 1:在用 |
| 16 | `third_num` | character varying | 64 | — | — | 否 | 否 | — | 第三方记录唯一序号 |
| 17 | `org_range` | integer | — | 32 | 0 | 否 | 否 | — | 组织应用范围 |
| 18 | `org_type` | integer | — | 32 | 0 | 否 | 否 | — | 组织机构类型 |
| 19 | `api_name` | character varying | 256 | — | — | 否 | 否 | — | 应用程序接口名称 |
| 20 | `icu_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 是否 ICU |
| 21 | `nicu_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 新生儿重症标识 |
| 22 | `has_modify` | integer | — | 32 | 0 | 否 | 否 | — | 修改标识 |
| 23 | `data_timestamp` | bigint | — | 64 | 0 | 否 | 否 | — | 第三方数据时间戳 |
| 24 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 25 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统SOID |
| 26 | `is_current` | numeric | — | 4 | 0 | 否 | 否 | 1 | 是否有效 |
| 27 | `hosp_scope_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院机构SOID |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；27 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
