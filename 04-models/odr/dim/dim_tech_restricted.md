# dim_tech_restricted

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DIM |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dim_tech_restricted` |
| 对象类型 | TABLE |
| 表注释 | dim_病案(mahp)限制类技术_限制类技术信息 |
| 字段数 | 23 |
| 主键 | `tech_restricted_key` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键 |
| 2 | `hospital_no` | character varying | 32 | — | — | 否 | 否 | — | 医院代码 |
| 3 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 4 | `etl_time` | timestamp without time zone | — | — | — | 否 | 是 | — | 数据加载日期 |
| 5 | `tech_restricted_key` | numeric | — | 19 | 0 | 是 | 是 | — | 限制类技术代理键 |
| 6 | `tech_restricted_no` | character varying | 64 | — | — | 否 | 否 | — | 限制类技术代码 |
| 7 | `tech_restricted_name` | character varying | 500 | — | — | 否 | 是 | — | 限制类技术名称 |
| 8 | `area_key` | numeric | — | 19 | 0 | 否 | 否 | — | 地区代理键 |
| 9 | `belong_year` | character varying | 20 | — | — | 否 | 否 | — | 技术对应文档年份 |
| 10 | `standard_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 标准例数 |
| 11 | `standard_qty_memo` | character varying | 200 | — | — | 否 | 否 | — | 标准例数备注 |
| 12 | `recommend_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 推荐标志 |
| 13 | `recommend_flag_coefficient` | numeric | — | 19 | 0 | 否 | 否 | — | 标准推荐字段对应系数 |
| 14 | `diff_disease_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 疑难疾病标志 |
| 15 | `diff_disease_flag_coefficient` | numeric | — | 19 | 0 | 否 | 否 | — | 疑难疾病技术字段对应系数 |
| 16 | `tr_spec_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 专科科室代理键 |
| 17 | `seq_sort` | numeric | — | 19 | 0 | 否 | 否 | — | 排序 |
| 18 | `score_numerator` | numeric | — | 19 | 0 | 否 | 否 | — | 得分系数分子 |
| 19 | `score_denominator` | numeric | — | 19 | 0 | 否 | 否 | — | 得分系数分母 |
| 20 | `sys_soid` | character varying | 32 | — | — | 否 | 否 | — | 系统ID |
| 21 | `is_current` | numeric | — | 4 | 0 | 否 | 否 | 1 | 是否有效 |
| 22 | `tech_restricted_type_key` | numeric | — | 6 | 0 | 否 | 否 | — | 限制类技术类别代理键 |
| 23 | `hosp_scope_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院机构SOID |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；23 列，主键 tech_restricted_key。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
