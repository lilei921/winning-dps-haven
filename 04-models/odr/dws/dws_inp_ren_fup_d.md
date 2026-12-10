# dws_inp_ren_fup_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_inp_ren_fup_d` |
| 对象类型 | TABLE |
| 表注释 | dws_住院诊疗(inp)_肾病专业IgA肾病出院随访业务表 |
| 字段数 | 26 |
| 主键 | `sys_soid`, `followup_id`, `encounter_id`, `hosp_scope_soid` |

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
| 14 | `followup_id` | character varying | 64 | — | — | 是 | 是 | — | 随访记录标识 |
| 15 | `followup_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 随访完成时间 |
| 16 | `treatment_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 治疗开始时间 |
| 17 | `systolic_bp` | numeric | — | 19 | 4 | 否 | 否 | — | 收缩压 |
| 18 | `diastolic_bp` | numeric | — | 19 | 4 | 否 | 否 | — | 舒张压 |
| 19 | `baseline_creatinine_umol_l` | numeric | — | 19 | 4 | 否 | 否 | — | 基线血肌酐umol/L |
| 20 | `followup_creatinine_umol_l` | numeric | — | 19 | 4 | 否 | 否 | — | 随访血肌酐umol/L |
| 21 | `followup_24h_urine_protein_g` | numeric | — | 19 | 4 | 否 | 否 | — | 随访24小时尿蛋白克数 |
| 22 | `iga_diag_flag` | numeric | — | 4 | 0 | 否 | 否 | — | IgA肾病主诊断标志 |
| 23 | `iga_followup_done_flag` | numeric | — | 4 | 0 | 否 | 否 | — | IgA肾病随访完成标志 |
| 24 | `iga_bp_control_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 血压控制达标标志 |
| 25 | `iga_creatinine_double_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 肾功能恶化标志 |
| 26 | `iga_protein_lt1g_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 尿蛋白控制达标标志 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；26 列，主键 sys_soid, followup_id, encounter_id, hosp_scope_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
