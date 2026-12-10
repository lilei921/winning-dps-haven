# dim_medicine_pharm_class

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DIM |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dim_medicine_pharm_class` |
| 对象类型 | TABLE |
| 表注释 | dim_药事(med)_药品药理类别 |
| 字段数 | 19 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键 |
| 2 | `hospital_no` | character varying | 32 | — | — | 否 | 否 | — | 医院代码 |
| 3 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 4 | `etl_time` | timestamp without time zone | — | — | — | 否 | 是 | — | 数据加载日期 |
| 5 | `pharm_lv1_class_key` | numeric | — | 19 | 0 | 否 | 否 | — | 一级药理类别代理健 |
| 6 | `pharm_lv1_class_no` | character varying | 64 | — | — | 否 | 否 | — | 一级药理类别代码 |
| 7 | `pharm_lv1_class_name` | character varying | 64 | — | — | 否 | 否 | — | 一级药理类别名称 |
| 8 | `pharm_lv2_class_key` | numeric | — | 19 | 0 | 否 | 否 | — | 二级药理类别代理健 |
| 9 | `pharm_lv2_class_no` | character varying | 64 | — | — | 否 | 否 | — | 二级药理类别代码 |
| 10 | `pharm_lv2_class_name` | character varying | 64 | — | — | 否 | 否 | — | 二级药理类别名称 |
| 11 | `pharm_lv3_class_key` | numeric | — | 19 | 0 | 否 | 否 | — | 三级药理类别代理健 |
| 12 | `pharm_lv3_class_no` | character varying | 64 | — | — | 否 | 否 | — | 三级药理类别代码 |
| 13 | `pharm_lv3_class_name` | character varying | 64 | — | — | 否 | 否 | — | 三级药理类别名称 |
| 14 | `pharm_lv4_class_key` | numeric | — | 19 | 0 | 否 | 否 | — | 四级药理类别代理健 |
| 15 | `pharm_lv4_class_no` | character varying | 64 | — | — | 否 | 否 | — | 四级药理类别代码 |
| 16 | `pharm_lv4_class_name` | character varying | 64 | — | — | 否 | 否 | — | 四级药理类别名称 |
| 17 | `sys_soid` | character varying | 32 | — | — | 否 | 否 | — | 系统ID |
| 18 | `is_current` | numeric | — | 4 | 0 | 否 | 否 | 1 | 是否有效 |
| 19 | `hosp_scope_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院机构SOID |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；19 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
