# dws_inp_neu_cas_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_inp_neu_cas_d` |
| 对象类型 | TABLE |
| 表注释 | dws_神经系统(neu)_颈动脉支架置入术日粒度业务表 |
| 字段数 | 52 |
| 主键 | `encounter_id`, `hosp_scope_soid`, `sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构SOID |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 4 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 6 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 7 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 8 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志 |
| 9 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 10 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |
| 11 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 12 | `encounter_id` | character varying | 64 | — | — | 是 | 是 | — | 就诊标识 |
| 13 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 |
| 14 | `admission_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 入院时间 |
| 15 | `discharge_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 出院时间 |
| 16 | `death_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 死亡时间 |
| 17 | `oper_key` | numeric | — | 19 | 0 | 否 | 否 | — | 手术操作代理键 |
| 18 | `oper_code` | character varying | 64 | — | — | 否 | 否 | — | 手术操作代码 |
| 19 | `oper_name` | character varying | 256 | — | — | 否 | 否 | — | 手术操作名称 |
| 20 | `oper_type_name` | character varying | 128 | — | — | 否 | 否 | — | 手术类型 |
| 21 | `oper_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 手术开始时间 |
| 22 | `oper_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 手术结束时间 |
| 23 | `mrs_pre_score` | numeric | — | 10 | 2 | 否 | 否 | — | 术前mRS评分 |
| 24 | `stenosis_rate` | numeric | — | 10 | 2 | 否 | 否 | — | 颈动脉狭窄率 |
| 25 | `followup_30d_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 术后30天随访时间 |
| 26 | `followup_1y_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 术后1年随访时间 |
| 27 | `cas_premrs_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术前mRS评估完成颈动脉支架置入术患者标志 |
| 28 | `cas_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 颈动脉支架置入术患者标志 |
| 29 | `cas_preimg_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术前颈动脉无创影像评估完成颈动脉支架置入术患者标志 |
| 30 | `cas_surind_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术指征符合颈动脉支架置入术患者标志 |
| 31 | `cas_asym_surind_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术指征符合无症状颈动脉狭窄行颈动脉支架置入术患者标志 |
| 32 | `cas_asym_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 无症状颈动脉狭窄行颈动脉支架置入术患者标志 |
| 33 | `cas_sym_surind_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术指征符合症状性颈动脉狭窄行颈动脉支架置入术患者标志 |
| 34 | `cas_sym_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 症状性颈动脉狭窄行颈动脉支架置入术患者标志 |
| 35 | `cas_predrg_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术前规范化药物治疗颈动脉支架置入术患者标志 |
| 36 | `cas_predapt_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术前双重抗血小板药物治疗颈动脉支架置入术患者标志 |
| 37 | `cas_prestat_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术前他汀类药物治疗颈动脉支架置入术患者标志 |
| 38 | `cas_protdev_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 保护装置使用颈动脉支架置入术患者标志 |
| 39 | `cas_techsuc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 技术成功颈动脉支架置入术患者标志 |
| 40 | `cas_compl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术后并发症发生颈动脉支架置入术患者标志 |
| 41 | `cas_disdapt_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 出院双重抗血小板药物治疗颈动脉支架置入术患者标志 |
| 42 | `cas_disstat_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 出院他汀类药物治疗颈动脉支架置入术患者标志 |
| 43 | `cas_htn_ahtn_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 出院降压药物治疗合并高血压颈动脉支架置入术患者标志 |
| 44 | `cas_htn_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 合并高血压颈动脉支架置入术患者标志 |
| 45 | `cas_dm_adm_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 出院降糖药物治疗合并糖尿病颈动脉支架置入术患者标志 |
| 46 | `cas_dm_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 合并糖尿病颈动脉支架置入术患者标志 |
| 47 | `cas_strdth_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术后住院期间卒中和死亡颈动脉支架置入术患者标志 |
| 48 | `cas_fu30_strdth_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术后30天内卒中和死亡颈动脉支架置入术患者标志 |
| 49 | `cas_fu30_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术后30天随访完成颈动脉支架置入术患者标志 |
| 50 | `cas_fu30_ipsstk_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术后30天内同侧缺血性卒中颈动脉支架置入术患者标志 |
| 51 | `cas_fu1y_ipsstk_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术后1年内同侧缺血性卒中颈动脉支架置入术患者标志 |
| 52 | `cas_fu1y_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术后1年随访完成颈动脉支架置入术患者标志 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；52 列，主键 encounter_id, hosp_scope_soid, sys_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
