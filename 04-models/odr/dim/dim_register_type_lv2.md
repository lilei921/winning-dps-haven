# dim_register_type_lv2

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DIM |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dim_register_type_lv2` |
| 对象类型 | TABLE |
| 表注释 | dim_门诊(outp)门诊就诊_二级挂号类别 |
| 字段数 | 26 |
| 主键 | `hosp_scope_soid`, `hospital_no`, `lv2_register_type_no`, `sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键 |
| 2 | `hospital_no` | character varying | 64 | — | — | 是 | 是 | — | 医院代码 |
| 3 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 4 | `etl_time` | timestamp without time zone | — | — | — | 否 | 是 | — | 数据加载日期 |
| 5 | `lv2_register_type_key` | numeric | — | 19 | 0 | 否 | 是 | — | 二级挂号类别代理键 |
| 6 | `lv2_register_type_no` | character varying | 128 | — | — | 是 | 是 | — | 二级挂号类别编码 |
| 7 | `lv2_register_type_name` | character varying | 128 | — | — | 否 | 是 | — | 二级挂号类别名称 |
| 8 | `is_current` | numeric | — | 19 | 0 | 否 | 否 | — | 当前是否可用 |
| 9 | `register_type_no` | character varying | 64 | — | — | 否 | 否 | — | 一级挂号类别代码 |
| 10 | `enc_charge_service_id` | character varying | 64 | — | — | 否 | 否 | — | 就诊服务项目代码 |
| 11 | `enc_charge_service_name` | character varying | 255 | — | — | 否 | 否 | — | 就诊服务项目名称 |
| 12 | `comm_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 普通标志 |
| 13 | `expert_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 专家标志 |
| 14 | `free_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 免费标志 |
| 15 | `volunteer_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 义诊标志 |
| 16 | `sys_soid` | character varying | 25 | — | — | 是 | 是 | ''::character varying | 系统ID |
| 17 | `vip_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 特需标志 |
| 18 | `stat_standard_reg_type_lv2_key` | numeric | — | 19 | 0 | 否 | 否 | — | 标准代理健 |
| 19 | `stat_standard_reg_type_lv2_no` | character varying | 64 | — | — | 否 | 否 | — | 标准编码 |
| 20 | `stat_standard_reg_type_lv2_name` | character varying | 128 | — | — | 否 | 否 | — | 标准名称 |
| 21 | `register_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 一级挂号类别代理键 |
| 22 | `register_type_name` | character varying | 64 | — | — | 否 | 否 | — | 一级挂号类别名称 |
| 23 | `lv2_register_type_id` | character varying | 64 | — | — | 否 | 否 | — | 二级挂号类别标识 |
| 24 | `ess_category_id` | character varying | 64 | — | — | 否 | 否 | — | 就诊科目服务类别标识 |
| 25 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院机构SOID |
| 26 | `source_lv2_register_type_no` | character varying | 64 | — | — | 否 | 否 | — | 原二级挂号类别编码 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；26 列，主键 hosp_scope_soid, hospital_no, lv2_register_type_no, sys_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
