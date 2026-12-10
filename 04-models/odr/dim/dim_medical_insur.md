# dim_medical_insur

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DIM |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dim_medical_insur` |
| 对象类型 | TABLE |
| 表注释 | dim_全院(enp)_医疗保险 |
| 字段数 | 37 |
| 主键 | `hosp_scope_soid`, `sys_soid`, `med_insti_insur_no` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键 |
| 2 | `hospital_no` | character varying | 64 | — | — | 否 | 是 | — | 医院代码 |
| 3 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 4 | `etl_time` | timestamp without time zone | — | — | — | 否 | 是 | — | 数据加载日期 |
| 5 | `med_insti_insur_id` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构的医疗保险标识 |
| 6 | `med_insti_insur_class_id` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构的保险分类标识 |
| 7 | `med_insti_interface_id` | character varying | 64 | — | — | 否 | 否 | — | 医院的接口标识 |
| 8 | `seq_no` | numeric | — | 19 | 0 | 否 | 否 | — | 排序序号 |
| 9 | `med_insti_insur_key` | numeric | — | 19 | 0 | 否 | 是 | — | 医疗机构的医疗保险代理键 |
| 10 | `med_insti_insur_name` | character varying | 64 | — | — | 否 | 是 | — | 医疗机构的医疗保险名称 |
| 11 | `med_insti_insur_no` | character varying | 36 | — | — | 是 | 是 | — | 医疗机构的医疗保险编码 |
| 12 | `medical_insurance_code` | character varying | 64 | — | — | 否 | 否 | — | 医疗保险代码 |
| 13 | `enabled_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 启用标志 |
| 14 | `med_insur_approval_needed_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 需要医保审批标志 |
| 15 | `insur_arrearage_ctrl_type_code` | character varying | 64 | — | — | 否 | 否 | — | 医保欠费控制类型代码 |
| 16 | `reconciliation_cycle_code` | character varying | 64 | — | — | 否 | 否 | — | 对账周期代码 |
| 17 | `category_med_insur_class_id` | character varying | 64 | — | — | 否 | 否 | — | 目录的医保分类标识 |
| 18 | `insur_simulate_calc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 医保模拟计算标志 |
| 19 | `medicine_self_pay_ratio` | numeric | — | 3 | 2 | 否 | 否 | — | 药品自付比例 |
| 20 | `insur_simulate_calc_rule_code` | character varying | 64 | — | — | 否 | 否 | — | 医保模拟计算规则代码 |
| 21 | `non_medicine_self_pay_ratio` | numeric | — | 3 | 2 | 否 | 否 | — | 非药品自付比例 |
| 22 | `settlement_priority` | integer | — | 32 | 0 | 否 | 否 | — | 结算优先级 |
| 23 | `med_insur_type_code` | character varying | 64 | — | — | 否 | 否 | — | 医疗保险类型代码 |
| 24 | `dual_channel_medicine_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 双通道药品标志 |
| 25 | `contract_required_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 需要签约标志 |
| 26 | `outp_default_effective_days` | integer | — | 32 | 0 | 否 | 否 | — | 门诊默认有效天数 |
| 27 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | NULL::character varying | 医院SOID |
| 28 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID |
| 29 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建日期时间 |
| 30 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改日期时间 |
| 31 | `is_current` | numeric | — | 4 | 0 | 否 | 否 | 1 | 是否有效 |
| 32 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院机构SOID |
| 33 | `med_insti_insur_no_f5` | character varying | 128 | — | — | 否 | 否 | — | 医疗机构的医疗保险编码[标化结果] |
| 34 | `source_med_insti_insur_no` | character varying | 64 | — | — | 否 | 否 | — | 原医疗机构的医疗保险编码 |
| 35 | `stat_standard_no` | character varying | 64 | — | — | 否 | 否 | — | 标准编码 |
| 36 | `stat_standard_name` | character varying | 128 | — | — | 否 | 否 | — | 标准名称 |
| 37 | `stat_standard_key` | numeric | — | 19 | 0 | 否 | 否 | — | 标准代理健 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；37 列，主键 hosp_scope_soid, sys_soid, med_insti_insur_no。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
