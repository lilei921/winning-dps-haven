# dim_endo_tech_level

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DIM |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dim_endo_tech_level` |
| 对象类型 | TABLE |
| 表注释 | dim_消化内镜(endo)_内镜技术等级 |
| 字段数 | 11 |
| 主键 | `hosp_scope_soid`, `endotech_level_key`, `sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构SOID 主键组成部分 |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID 主键组成部分 |
| 3 | `endotech_level_key` | numeric | — | 19 | 0 | 是 | 是 | — | 内镜技术等级代理键 主键 |
| 4 | `endotech_level_id` | character varying | 64 | — | — | 否 | 否 | — | 内镜技术等级标识 业务主键 |
| 5 | `endotech_level_no` | character varying | 64 | — | — | 否 | 否 | — | 内镜技术等级编码 等级代码 |
| 6 | `endotech_level_name` | character varying | 128 | — | — | 否 | 否 | — | 内镜技术等级名称 等级名称 |
| 7 | `endotech_category` | character varying | 64 | — | — | 否 | 否 | — | 技术类别 检查类/治疗类 |
| 8 | `endotech_description` | character varying | 256 | — | — | 否 | 否 | — | 技术描述 技术说明 |
| 9 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志 0:否,1:是 |
| 10 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 11 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；11 列，主键 hosp_scope_soid, endotech_level_key, sys_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
