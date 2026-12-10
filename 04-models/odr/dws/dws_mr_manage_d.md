# dws_mr_manage_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_mr_manage_d` |
| 对象类型 | TABLE |
| 表注释 | dws_病历文书(mr)_病历文书管理事实 |
| 字段数 | 46 |
| 主键 | `mr_manage_id`, `hosp_scope_soid`, `sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `key_record_complete_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 关键诊疗记录完整标志 |
| 2 | `surg4_mdt_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术前完成多学科讨论的四级手术标志 |
| 3 | `key_record_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 关键诊疗行为相关记录完整的住院标志 |
| 4 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构SOID |
| 5 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID |
| 6 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 7 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 8 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 9 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 10 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 11 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志 |
| 12 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 13 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |
| 14 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 15 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 |
| 16 | `encounter_id` | character varying | 64 | — | — | 否 | 否 | — | 就诊标识 |
| 17 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 |
| 18 | `encounter_type_id` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型标识 |
| 19 | `encounter_type_code` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型代码 |
| 20 | `encounter_type_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型编码 |
| 21 | `encounter_type_name` | character varying | 128 | — | — | 否 | 否 | — | 就诊类型名称 |
| 22 | `mr_manage_id` | character varying | 64 | — | — | 是 | 是 | — | 病历文书管理标识 |
| 23 | `mr_submit_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 病历提交时间 |
| 24 | `handover_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 床旁交接班记录时间 |
| 25 | `mr_type_code` | character varying | 64 | — | — | 否 | 否 | — | 病历类型代码 |
| 26 | `mr_type_no` | character varying | 64 | — | — | 否 | 否 | — | 病历类型编码 |
| 27 | `mr_type_name` | character varying | 128 | — | — | 否 | 否 | — | 病历类型名称 |
| 28 | `mr_name` | character varying | 256 | — | — | 否 | 否 | — | 病历文书名称 |
| 29 | `oper_exec_id` | character varying | 64 | — | — | 否 | 否 | — | 手术执行标识 |
| 30 | `oper_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 手术结束时间 |
| 31 | `transfusion_id` | character varying | 64 | — | — | 否 | 否 | — | 输血标识 |
| 32 | `admission_record_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 入院记录标识 |
| 33 | `discharge_summary_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 出院小结标识 |
| 34 | `transfusion_eval_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 输血记录评估单标识 |
| 35 | `transfusion_eval_norm_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 输血后评估记录规范标识 |
| 36 | `surgery_patient_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术患者标志 |
| 37 | `surgery_day_handover_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术当日床旁交接班标志 |
| 38 | `preop_discussion_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术前讨论完成标志 |
| 39 | `surgeon_in_discussion_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术者参加术前讨论标志 |
| 40 | `planned_procedure_match_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术前计划手术一致标志 |
| 41 | `surgeon_match_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术者一致标志 |
| 42 | `surgeon_overlap_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术医师时间重合标志 |
| 43 | `anesthetist_overlap_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 麻醉医师时间重合标志 |
| 44 | `preop_mdt_discussion_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术前MDT讨论完成标志 |
| 45 | `handover_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 交接班时间 |
| 46 | `discharged_from_ward_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；46 列，主键 mr_manage_id, hosp_scope_soid, sys_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
