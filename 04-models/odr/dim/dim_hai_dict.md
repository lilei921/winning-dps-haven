# dim_hai_dict

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DIM |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dim_hai_dict` |
| 对象类型 | TABLE |
| 表注释 | dim_医院感染(hai)_院感常用字典表 |
| 字段数 | 23 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键 |
| 2 | `hospital_no` | character varying | 32 | — | — | 否 | 否 | — | 医院代码 |
| 3 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 4 | `etl_time` | timestamp without time zone | — | — | — | 否 | 是 | — | 数据加载时间 |
| 5 | `hai_dict_id` | character varying | 64 | — | — | 否 | 是 | — | 常用字典标识 |
| 6 | `type_code` | character varying | 64 | — | — | 否 | 否 | — | 类型编码 |
| 7 | `type_name` | character varying | 64 | — | — | 否 | 否 | — | 类型名称 |
| 8 | `code` | character varying | 64 | — | — | 否 | 是 | — | 编码 |
| 9 | `name` | character varying | 256 | — | — | 否 | 是 | — | 名称 |
| 10 | `created_by` | character varying | 32 | — | — | 否 | 否 | — | 创建者 |
| 11 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 12 | `modified_by` | character varying | 32 | — | — | 否 | 否 | — | 修改者 |
| 13 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 修改日期 |
| 14 | `display_sequence_num` | integer | — | 32 | 0 | 否 | 否 | — | 显示顺序 升序排列,小的在前面 |
| 15 | `has_delete` | integer | — | 32 | 0 | 否 | 否 | — | 0:未删除 1:已删除 |
| 16 | `has_used` | integer | — | 32 | 0 | 否 | 否 | — | 启用标识 0:停用 1:在用 |
| 17 | `extend_first` | character varying | 64 | — | — | 否 | 否 | — | 扩展字段1 |
| 18 | `extend_second` | character varying | 64 | — | — | 否 | 否 | — | 扩展字段2 |
| 19 | `extend_third` | character varying | 64 | — | — | 否 | 否 | — | 扩展字段3 |
| 20 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 21 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统SOID |
| 22 | `is_current` | numeric | — | 4 | 0 | 否 | 否 | 1 | 是否有效 |
| 23 | `hosp_scope_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院机构SOID |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；23 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
