# dim_ids_user_inf

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DIM |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dim_ids_user_inf` |
| 对象类型 | TABLE |
| 表注释 | — |
| 字段数 | 18 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键 |
| 2 | `hospital_no` | character varying | 32 | — | — | 否 | 否 | — | 医院代码 |
| 3 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 4 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间戳 |
| 5 | `ids_user_key` | numeric | — | 19 | 0 | 否 | 是 | — | 用户主键代理键 |
| 6 | `user_id` | numeric | — | 19 | 0 | 否 | 是 | — | 用户主键标识 |
| 7 | `gender` | numeric | — | 9 | 0 | 否 | 否 | — | 性别  1-男 2-女 0-未说明性别 |
| 8 | `nick_name` | character varying | 256 | — | — | 否 | 否 | — | 姓名 |
| 9 | `phone` | character varying | 128 | — | — | 否 | 否 | — | 联系电话 |
| 10 | `user_desc` | character varying | 512 | — | — | 否 | 否 | — | 用户描述 |
| 11 | `user_name` | character varying | 256 | — | — | 否 | 否 | — | 用户名 |
| 12 | `user_status` | numeric | — | 9 | 0 | 否 | 否 | — | 用户状态 |
| 13 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 14 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建日期时间 |
| 15 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改日期时间 |
| 16 | `sys_soid` | character varying | 32 | — | — | 否 | 否 | — | 系统ID |
| 17 | `is_current` | numeric | — | 4 | 0 | 否 | 否 | 1 | 是否有效 |
| 18 | `hosp_scope_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院机构SOID |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；18 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
