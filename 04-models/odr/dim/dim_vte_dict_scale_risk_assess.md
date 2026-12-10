# dim_vte_dict_scale_risk_assess

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DIM |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dim_vte_dict_scale_risk_assess` |
| 对象类型 | TABLE |
| 表注释 | dim_静脉血栓(VTE)_VTE量表风险评估标准字典 |
| 字段数 | 17 |
| 主键 | `vte_dict_scale_risk_assess_id` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键 |
| 2 | `hospital_no` | character varying | 32 | — | — | 否 | 否 | — | 医院代码 |
| 3 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 4 | `etl_time` | timestamp without time zone | — | — | — | 否 | 是 | — | 数据加载日期 |
| 5 | `vte_dict_scale_risk_assess_key` | numeric | — | 19 | 0 | 否 | 是 | — | VTE 量表风险评估标准代理健 |
| 6 | `vte_dict_scale_risk_assess_id` | character varying | 64 | — | — | 是 | 是 | — | VTE 量表风险评估标准字典标识 |
| 7 | `vte_scale_no` | character varying | 64 | — | — | 否 | 否 | — | 量表编码 |
| 8 | `risk_assess_no` | character varying | 64 | — | — | 否 | 否 | — | 风险评估编码 |
| 9 | `risk_assess_name` | character varying | 128 | — | — | 否 | 否 | — | 风险评估项名称 |
| 10 | `risk_assess_ref_value` | character varying | 64 | — | — | 否 | 否 | — | 风险评估参考标准 |
| 11 | `entry_group_no` | character varying | 64 | — | — | 否 | 否 | — | 条目分组代码 |
| 12 | `risk_assess_ref_value_max` | numeric | — | 12 | 2 | 否 | 否 | — | 最大参考值 |
| 13 | `risk_assess_ref_value_min` | numeric | — | 12 | 2 | 否 | 否 | — | 最小参考值 |
| 14 | `use_status_no` | character varying | 10 | — | — | 否 | 否 | — | 使用状态 |
| 15 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | ''::character varying | 系统SOID |
| 16 | `is_current` | numeric | — | 4 | 0 | 否 | 否 | 1 | 是否有效 |
| 17 | `hosp_scope_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院机构SOID |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；17 列，主键 vte_dict_scale_risk_assess_id。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
