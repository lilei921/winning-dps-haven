# ads_oph_sur_proc_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_oph_sur_proc_d` |
| 对象类型 | TABLE |
| 表注释 | — |
| 字段数 | 39 |
| 主键 | `sys_soid`, `time_key`, `surgery_id`, `hospital_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | CURRENT_TIMESTAMP | — |
| 2 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | — |
| 3 | `time_key` | timestamp without time zone | — | — | — | 是 | 是 | — | — |
| 4 | `dept_key` | character varying | 64 | — | — | 否 | 否 | — | — |
| 5 | `hospital_soid` | character varying | 64 | — | — | 是 | 是 | — | — |
| 6 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | — |
| 7 | `surgery_key` | character varying | 64 | — | — | 否 | 否 | — | — |
| 8 | `encounter_key` | character varying | 64 | — | — | 否 | 否 | — | — |
| 9 | `surgery_id` | character varying | 64 | — | — | 是 | 是 | — | — |
| 10 | `encounter_id` | character varying | 64 | — | — | 否 | 否 | — | — |
| 11 | `oph_sur_total_cnt` | integer | — | 32 | 0 | 否 | 否 | 0 | — |
| 12 | `oph_sur_cataract_cnt` | integer | — | 32 | 0 | 否 | 否 | 0 | — |
| 13 | `oph_sur_cat_phaco_cnt` | integer | — | 32 | 0 | 否 | 否 | 0 | — |
| 14 | `oph_sur_cat_phaco_iol_cnt` | integer | — | 32 | 0 | 否 | 否 | 0 | — |
| 15 | `oph_sur_glaucoma_cnt` | integer | — | 32 | 0 | 否 | 否 | 0 | — |
| 16 | `oph_sur_gl_trab_cnt` | integer | — | 32 | 0 | 否 | 否 | 0 | — |
| 17 | `oph_sur_retinal_cnt` | integer | — | 32 | 0 | 否 | 否 | 0 | — |
| 18 | `oph_sur_ret_vitre_cnt` | integer | — | 32 | 0 | 否 | 否 | 0 | — |
| 19 | `oph_sur_cornea_cnt` | integer | — | 32 | 0 | 否 | 否 | 0 | — |
| 20 | `oph_sur_cor_trans_cnt` | integer | — | 32 | 0 | 否 | 否 | 0 | — |
| 21 | `oph_sur_strabismus_cnt` | integer | — | 32 | 0 | 否 | 否 | 0 | — |
| 22 | `oph_sur_str_rectus_cnt` | integer | — | 32 | 0 | 否 | 否 | 0 | — |
| 23 | `oph_sur_lacrimal_cnt` | integer | — | 32 | 0 | 否 | 否 | 0 | — |
| 24 | `oph_sur_lacr_dcr_cnt` | integer | — | 32 | 0 | 否 | 否 | 0 | — |
| 25 | `oph_sur_tumor_cnt` | integer | — | 32 | 0 | 否 | 否 | 0 | — |
| 26 | `oph_sur_tumor_enuc_cnt` | integer | — | 32 | 0 | 否 | 否 | 0 | — |
| 27 | `day_surgery_cnt` | integer | — | 32 | 0 | 否 | 否 | 0 | 眼科日间手术人次 |
| 28 | `func_iol_implant_cnt` | integer | — | 32 | 0 | 否 | 否 | 0 | 功能性人工晶状体植入人次 |
| 29 | `iol_disorder_reop_cnt` | integer | — | 32 | 0 | 否 | 否 | 0 | 功能性人工晶状体植入后人工晶体障碍再次手术人次 |
| 30 | `pterygium_surgery_cnt` | integer | — | 32 | 0 | 否 | 否 | 0 | 翼状胬肉手术人次 |
| 31 | `recurrent_pterygium_cnt` | integer | — | 32 | 0 | 否 | 否 | 0 | 复发性翼状胬肉手术人次 |
| 32 | `dr_vitrectomy_cnt` | integer | — | 32 | 0 | 否 | 否 | 0 | 糖尿病视网膜病变患者眼底并发症玻璃体切除术人次 |
| 33 | `dr_anti_vegf_30d_cnt` | integer | — | 32 | 0 | 否 | 否 | 0 | 糖尿病视网膜病变患者玻切前30天内抗VEGF治疗人次 |
| 34 | `dr_vitrec_reop_1y_cnt` | integer | — | 32 | 0 | 否 | 否 | 0 | 糖尿病视网膜病变患者玻切术后1年内因眼底病变再次玻切人次 |
| 35 | `icl_implant_eye_cnt` | integer | — | 32 | 0 | 否 | 否 | 0 | 有晶体眼人工晶体植入手术眼数 |
| 36 | `icl_repos_1y_eye_cnt` | integer | — | 32 | 0 | 否 | 否 | 0 | 有晶体眼人工晶体植入术后1年内调位或取出眼数 |
| 37 | `rrd_diag_surg_interval` | numeric | — | 18 | 4 | 否 | 否 | — | 孔源性视网膜脱离确诊至手术时间间隔(天) |
| 38 | `dr_vegf_vitrec_interval` | numeric | — | 18 | 4 | 否 | 否 | — | 糖尿病视网膜病变患者抗VEGF治疗至玻璃体切除术时间间隔(天) |
| 39 | `open_trauma_surg_interval` | numeric | — | 18 | 4 | 否 | 否 | — | 开放性眼外伤患者首诊到手术缝合时间间隔(小时) |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；39 列，主键 sys_soid, time_key, surgery_id, hospital_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
