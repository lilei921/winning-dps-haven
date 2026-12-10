# dim_drgs_dict_type

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DIM |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dim_drgs_dict_type` |
| 对象类型 | TABLE |
| 表注释 | dim_诊断相关分组(drgs)_drgs诊断相关分组 |
| 字段数 | 31 |
| 主键 | `hosp_scope_soid`, `drgs_type_no`, `sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键 |
| 2 | `hospital_no` | character varying | 32 | — | — | 否 | 否 | — | 医院代码 |
| 3 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 4 | `etl_time` | timestamp without time zone | — | — | — | 否 | 是 | — | 数据加载日期 |
| 5 | `drgs_type_key` | numeric | — | 19 | 0 | 否 | 是 | — | 诊断相关分组代理键 |
| 6 | `drgs_dict_type_id` | character varying | 64 | — | — | 否 | 否 | — | DRGS分类信息字典标识 |
| 7 | `drgs_type_code` | character varying | 64 | — | — | 否 | 否 | — | DRGS分类代码 |
| 8 | `drgs_type_no` | character varying | 128 | — | — | 是 | 是 | — | DRGS分类编码 |
| 9 | `drgs_type_name` | character varying | 265 | — | — | 否 | 是 | — | DRGS分类名称 |
| 10 | `weight` | character varying | 64 | — | — | 否 | 否 | — | 权重 |
| 11 | `avg_inp_day_count` | numeric | — | 9 | 2 | 否 | 否 | — | 平均住院天数 |
| 12 | `inp_std_day_count` | numeric | — | 9 | 2 | 否 | 否 | — | 标准住院天数 |
| 13 | `pccl_score_range` | character varying | 64 | — | — | 否 | 否 | — | PCCL评分范围 |
| 14 | `avg_inp_cost` | numeric | — | 19 | 6 | 否 | 否 | — | 医疗综合成本 |
| 15 | `inp_std_cost` | numeric | — | 19 | 6 | 否 | 否 | — | 标准住院费用 |
| 16 | `risk_assess_level_key` | numeric | — | 19 | 0 | 否 | 否 | — | 诊断相关分组的风险评估等级代理键 |
| 17 | `risk_assess_level_no` | character varying | 8 | — | — | 否 | 否 | — | 风险评估等级编码 |
| 18 | `risk_assess_level_desc` | character varying | 32 | — | — | 否 | 否 | — | 风险评估等级名称 |
| 19 | `diag_record_count` | integer | — | 32 | 0 | 否 | 否 | — | 诊断收录数 |
| 20 | `surg_record_count` | integer | — | 32 | 0 | 否 | 否 | — | 手术收录数 |
| 21 | `enable_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 记录状态 |
| 22 | `drgs_group_no` | character varying | 32 | — | — | 否 | 否 | — | 分组编码 |
| 23 | `drgs_group_name` | character varying | 64 | — | — | 否 | 否 | — | 分组名称 |
| 24 | `use_status_no` | character varying | 32 | — | — | 否 | 否 | — | 使用状态 |
| 25 | `sys_soid` | character varying | 32 | — | — | 是 | 是 | — | 系统ID |
| 26 | `is_current` | numeric | — | 4 | 0 | 否 | 否 | 1 | 是否有效 |
| 27 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院机构SOID |
| 28 | `drgs_dict_type_no_f5` | character varying | 128 | — | — | 否 | 否 | — | DRGS分类编码[标化结果] |
| 29 | `source_drgs_type_no` | character varying | 128 | — | — | 否 | 否 | — | 原DRGS分类编码 |
| 30 | `stat_standard_no` | character varying | 64 | — | — | 否 | 否 | — | 标准编码 |
| 31 | `stat_standard_name` | character varying | 128 | — | — | 否 | 否 | — | 标准名称 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；31 列，主键 hosp_scope_soid, drgs_type_no, sys_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
