# ads_inp_neu_cas_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_inp_neu_cas_d` |
| 对象类型 | TABLE |
| 表注释 | ads_神经系统(neu)_颈动脉支架置入术汇总 |
| 字段数 | 40 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 2 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院维度键 |
| 3 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间代理键（出院时间） |
| 4 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室维度键 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 6 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统SOID |
| 7 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 |
| 8 | `gender_key` | numeric | — | 19 | 0 | 否 | 否 | — | 性别代理键 |
| 9 | `age_segment_key` | numeric | — | 19 | 0 | 否 | 否 | — | 年龄分段代理键 |
| 10 | `doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医生代理键 |
| 11 | `ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 当前病区代理键 |
| 12 | `current_medical_group_key` | numeric | — | 19 | 0 | 否 | 否 | — | 当前医疗组代理键 |
| 13 | `discharge_outcome_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院情况代理键 |
| 14 | `discharge_diag_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院诊断代理键 |
| 15 | `cas_premrs_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术前mRS评估完成颈动脉支架置入术患者例数 |
| 16 | `cas_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 颈动脉支架置入术患者例数 |
| 17 | `cas_preimg_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术前颈动脉无创影像评估完成颈动脉支架置入术患者例数 |
| 18 | `cas_surind_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 手术指征符合颈动脉支架置入术患者例数 |
| 19 | `cas_asym_surind_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 手术指征符合无症状颈动脉狭窄行颈动脉支架置入术患者例数 |
| 20 | `cas_asym_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 无症状颈动脉狭窄行颈动脉支架置入术患者例数 |
| 21 | `cas_sym_surind_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 手术指征符合症状性颈动脉狭窄行颈动脉支架置入术患者例数 |
| 22 | `cas_sym_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 症状性颈动脉狭窄行颈动脉支架置入术患者例数 |
| 23 | `cas_predrg_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术前规范化药物治疗颈动脉支架置入术患者例数 |
| 24 | `cas_predapt_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术前双重抗血小板药物治疗颈动脉支架置入术患者例数 |
| 25 | `cas_prestat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术前他汀类药物治疗颈动脉支架置入术患者例数 |
| 26 | `cas_protdev_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 保护装置使用颈动脉支架置入术患者例数 |
| 27 | `cas_techsuc_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 技术成功颈动脉支架置入术患者例数 |
| 28 | `cas_compl_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术后并发症发生颈动脉支架置入术患者例数 |
| 29 | `cas_disdapt_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 出院双重抗血小板药物治疗颈动脉支架置入术患者例数 |
| 30 | `cas_disstat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 出院他汀类药物治疗颈动脉支架置入术患者例数 |
| 31 | `cas_htn_ahtn_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 出院降压药物治疗合并高血压颈动脉支架置入术患者例数 |
| 32 | `cas_htn_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 合并高血压颈动脉支架置入术患者例数 |
| 33 | `cas_dm_adm_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 出院降糖药物治疗合并糖尿病颈动脉支架置入术患者例数 |
| 34 | `cas_dm_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 合并糖尿病颈动脉支架置入术患者例数 |
| 35 | `cas_strdth_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术后住院期间卒中和死亡颈动脉支架置入术患者例数 |
| 36 | `cas_fu30_strdth_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术后30天内卒中和死亡颈动脉支架置入术患者例数 |
| 37 | `cas_fu30_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术后30天随访完成颈动脉支架置入术患者例数 |
| 38 | `cas_fu30_ipsstk_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术后30天内同侧缺血性卒中颈动脉支架置入术患者例数 |
| 39 | `cas_fu1y_ipsstk_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术后1年内同侧缺血性卒中颈动脉支架置入术患者例数 |
| 40 | `cas_fu1y_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术后1年随访完成颈动脉支架置入术患者例数 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；40 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
