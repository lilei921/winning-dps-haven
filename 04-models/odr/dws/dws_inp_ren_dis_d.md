# dws_inp_ren_dis_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_inp_ren_dis_d` |
| 对象类型 | TABLE |
| 表注释 | dws_住院诊疗(inp)_肾病专业IgA肾病住院出院及肾活检诊疗业务表 |
| 字段数 | 35 |
| 主键 | `sys_soid`, `hosp_scope_soid`, `encounter_id` |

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
| 14 | `discharge_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 出院时间 |
| 15 | `biopsy_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 肾活检时间 |
| 16 | `path_report_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 肾脏病理报告时间 |
| 17 | `medication_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 药物治疗开始时间 |
| 18 | `pathology_report_id` | character varying | 64 | — | — | 否 | 否 | — | 病理报告标识 |
| 19 | `lee_grade` | character varying | 64 | — | — | 否 | 否 | — | Lee分级 |
| 20 | `haas_type` | character varying | 64 | — | — | 否 | 否 | — | Haas分型 |
| 21 | `oxford_type` | character varying | 64 | — | — | 否 | 否 | — | Oxford分型 |
| 22 | `baseline_24h_urine_protein_g` | numeric | — | 19 | 4 | 否 | 否 | — | 基线24小时尿蛋白克数 |
| 23 | `baseline_creatinine_umol_l` | numeric | — | 19 | 4 | 否 | 否 | — | 基线血肌酐umol/L |
| 24 | `iga_diag_flag` | numeric | — | 4 | 0 | 否 | 否 | — | IgA肾病主诊断标志 |
| 25 | `renal_biopsy_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 经皮肾穿刺活检术标志 |
| 26 | `iga_preop_check_done_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 肾活检术前检查完成标志 |
| 27 | `iga_renal_path_stained_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 完成肾脏病理切片染色标志 |
| 28 | `iga_renal_path_stain_norm_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 肾脏病理切片染色规范完成标志 |
| 29 | `iga_renal_path_diag_done_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 完成肾脏病理诊断标志 |
| 30 | `iga_renal_path_type_done_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 肾脏病理分型诊断完成标志 |
| 31 | `iga_ras_indication_flag` | numeric | — | 4 | 0 | 否 | 否 | — | RAS阻断剂适用标志 |
| 32 | `iga_ras_use_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 使用RAS阻断剂标志 |
| 33 | `iga_biopsy_severe_compl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 肾活检严重并发症标志 |
| 34 | `iga_immunosupp_use_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 使用激素或免疫抑制剂标志 |
| 35 | `iga_immunosupp_severe_compl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 激素免疫抑制剂严重并发症标志 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；35 列，主键 sys_soid, hosp_scope_soid, encounter_id。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
