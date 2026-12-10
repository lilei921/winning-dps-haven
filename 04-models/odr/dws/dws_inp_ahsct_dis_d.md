# dws_inp_ahsct_dis_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_inp_ahsct_dis_d` |
| 对象类型 | TABLE |
| 表注释 | dws_住院诊疗(inp)_异基因造血干细胞移植技术住院出院及术后结局质控业务表 |
| 字段数 | 41 |
| 主键 | `sys_soid`, `encounter_id`, `hosp_scope_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构SOID |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 4 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构编码 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 6 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 7 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 8 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志 |
| 9 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 10 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |
| 11 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 12 | `encounter_id` | character varying | 64 | — | — | 是 | 是 | — | 就诊标识 |
| 13 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 |
| 14 | `discharged_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 出院时间 |
| 15 | `transplant_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 移植日期 |
| 16 | `oper_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 手术开始时间 |
| 17 | `oper_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 手术结束时间 |
| 18 | `surgery_id` | character varying | 64 | — | — | 否 | 否 | — | 移植手术标识 |
| 19 | `oper_key` | numeric | — | 19 | 0 | 否 | 否 | — | 手术操作代理键 |
| 20 | `main_oper_code` | character varying | 64 | — | — | 否 | 否 | — | 主手术操作编码 |
| 21 | `main_oper_name` | character varying | 256 | — | — | 否 | 否 | — | 主手术操作名称 |
| 22 | `ahsct_surgery_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 异基因造血干细胞移植手术标志 |
| 23 | `hospital_stay_days` | numeric | — | 19 | 4 | 否 | 否 | — | 出院占床日数 |
| 24 | `inp_total_fee_amt` | numeric | — | 19 | 4 | 否 | 否 | — | 住院总费用金额 |
| 25 | `inp_drug_fee_amt` | numeric | — | 19 | 4 | 否 | 否 | — | 住院药品费用金额 |
| 26 | `drug_charge_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 药品费标志 |
| 27 | `indication_assessment_result` | character varying | 64 | — | — | 否 | 否 | — | 适应证评估结果 |
| 28 | `engraftment_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 造血重建达标时间 |
| 29 | `neutrophil_count_value` | numeric | — | 19 | 4 | 否 | 否 | — | 外周血中性粒细胞值 |
| 30 | `platelet_count_value` | numeric | — | 19 | 4 | 否 | 否 | — | 血小板计数值 |
| 31 | `stable_days` | numeric | — | 19 | 4 | 否 | 否 | — | 血象连续稳定天数 |
| 32 | `agvhd_grade_code` | character varying | 64 | — | — | 否 | 否 | — | 急性GVHD分级代码 |
| 33 | `agvhd_onset_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 急性GVHD发生时间 |
| 34 | `cgvhd_diagnosis_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 慢性GVHD诊断时间 |
| 35 | `death_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 死亡时间 |
| 36 | `death_cause_class_code` | character varying | 64 | — | — | 否 | 否 | — | 死因分类代码 |
| 37 | `indication_ok_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 适应证正确标志 |
| 38 | `engraftment_100d_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术后100天内造血重建标志 |
| 39 | `severe_agvhd_100d_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 重度急性GVHD标志 |
| 40 | `cgvhd_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 慢性GVHD标志 |
| 41 | `nrm_100d_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术后100天内非复发死亡标志 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；41 列，主键 sys_soid, encounter_id, hosp_scope_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
