# dim_hai_dict_hai_hosp

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DIM |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dim_hai_dict_hai_hosp` |
| 对象类型 | TABLE |
| 表注释 | dim_医院感染(hai)_院感医院信息 |
| 字段数 | 23 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键 |
| 2 | `hospital_no` | character varying | 32 | — | — | 否 | 否 | — | 医院代码 |
| 3 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 4 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 5 | `hai_dict_hai_hospital_id` | character varying | 64 | — | — | 否 | 否 | — | 院感业务字典表标识 |
| 6 | `type_code` | character varying | 64 | — | — | 否 | 否 | — | 类型编码 |
| 7 | `type_name` | character varying | 64 | — | — | 否 | 否 | — | 类型名称 |
| 8 | `code` | character varying | 64 | — | — | 否 | 否 | — | 值编码 |
| 9 | `name` | character varying | 64 | — | — | 否 | 否 | — | 值名称 |
| 10 | `display_sequence_num` | integer | — | 32 | 0 | 否 | 否 | — | 显示顺序 升序排列,小的在前面 |
| 11 | `has_used` | integer | — | 32 | 0 | 否 | 否 | — | 是否使用 0:停用 1:使用 |
| 12 | `class_code` | character varying | 32 | — | — | 否 | 否 | — | 分类编码 |
| 13 | `class_name` | character varying | 64 | — | — | 否 | 否 | — | 分类名称 |
| 14 | `third_num` | character varying | 64 | — | — | 否 | 否 | — | 第三方记录唯一序号 |
| 15 | `api_name` | character varying | 256 | — | — | 否 | 否 | — | 应用程序接口名称 |
| 16 | `data_timestamp` | bigint | — | 64 | 0 | 否 | 否 | — | 第三方数据时间戳 |
| 17 | `py` | character varying | 32 | — | — | 否 | 否 | — | 拼音 |
| 18 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 19 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统SOID |
| 20 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建日期时间 |
| 21 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改日期时间 |
| 22 | `is_current` | numeric | — | 4 | 0 | 否 | 否 | 1 | 是否有效 |
| 23 | `hosp_scope_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院机构SOID |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；23 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
