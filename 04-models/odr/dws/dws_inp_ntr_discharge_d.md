# dws_inp_ntr_discharge_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_inp_ntr_discharge_d` |
| 对象类型 | TABLE |
| 表注释 | dws_临床营养(ntr)_住院出院事实 |
| 字段数 | 39 |
| 主键 | `encounter_id`, `hosp_scope_soid`, `sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构SOID 主键组成部分 |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID 主键组成部分 |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 关联维度：dim_hospital |
| 4 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 6 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 7 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 8 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志 0:否,1:是 |
| 9 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 10 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |
| 11 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 12 | `encounter_id` | character varying | 64 | — | — | 是 | 是 | — | 就诊标识 业务主键 |
| 13 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 |
| 14 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 关联维度：dim_encounter_type |
| 15 | `encounter_type_code` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型代码 |
| 16 | `encounter_type_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型编码 |
| 17 | `encounter_type_name` | character varying | 128 | — | — | 否 | 否 | — | 就诊类型名称 |
| 18 | `discharge_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院科室代理键 关联维度：dim_dept |
| 19 | `discharge_dept_id` | character varying | 64 | — | — | 否 | 否 | — | 出院科室标识 |
| 20 | `discharge_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 出院科室编号 |
| 21 | `discharge_dept_name` | character varying | 128 | — | — | 否 | 否 | — | 出院科室名称 |
| 22 | `discharge_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 出院时间 事件时间discharge_time |
| 23 | `dm_diag_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 糖尿病诊断标志 1:是,0:否; TERM物化 ICD-10 E10-E14 |
| 24 | `nrs_screen_complete_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 营养风险筛查完成标志 1:是,0:否; TAG物化 |
| 25 | `nrp_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 营养风险阳性标志 1:是,0:否; TAG物化 |
| 26 | `nutrition_therapy_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 接受营养治疗标志 1:是,0:否; TAG物化 |
| 27 | `nutrition_assess_complete_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 营养评估完成标志 1:是,0:否; TAG物化 |
| 28 | `insulin_therapy_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 使用胰岛素治疗标志 1:是,0:否; TAG物化 |
| 29 | `post_ntx_insulin_reduce_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 营养治疗后胰岛素剂量减少标志 1:是,0:否; TAG物化 |
| 30 | `nrs24_screen_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 入院24小时内完成营养风险筛查标志；1:是,0:否；TAG物化：筛查记录完成时间-入院时间≤24h且采用NRS2002/STAMP等经验证工具；承载 IP_WDO_DIS_PAT_CNT_NRS24 |
| 31 | `emm_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 完成能量代谢测定标志；1:是,0:否；TAG物化：住院期间完成能量代谢测定检测；承载 IP_WDO_DIS_PAT_CNT_EMM |
| 32 | `bca_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 完成人体成分分析标志；1:是,0:否；TAG物化：住院期间完成人体成分分析检测；承载 IP_WDO_DIS_PAT_CNT_BCA |
| 33 | `pn_therapy_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 实施肠外营养治疗标志(出院口径)；1:是,0:否；TAG物化：住院期间存在TPN/PN医嘱或PIVAS配制记录；承载 IP_WDO_DIS_PAT_CNT_PN |
| 34 | `en_therapy_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 实施肠内营养治疗标志(出院口径)；1:是,0:否；TAG物化：住院期间存在肠内营养医嘱或营养科配制记录；承载 IP_WDO_DIS_PAT_CNT_EN |
| 35 | `fsmp_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 使用特殊医学用途配方食品标志；1:是,0:否；TAG物化：住院期间使用特殊医学用途配方食品治疗；承载 IP_WDO_DIS_PAT_CNT_FSMP |
| 36 | `htf_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 使用食物匀浆标志；1:是,0:否；TAG物化：住院期间使用食物匀浆进行肠内营养治疗；承载 IP_WDO_DIS_PAT_CNT_HTF |
| 37 | `ckd_diag_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 慢性肾脏病诊断标志；1:是,0:否；TERM物化：ICD-10 诊断 属于 N18 慢性肾脏病；承载 IP_WDO_DIS_PAT_CNT_CKD 系列 |
| 38 | `mnd_diag_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 营养不良诊断标志；1:是,0:否；TERM物化：ICD-10 诊断 属于 E40-E46 营养不良（津卫医政〔2021〕483号附件1）；承载 IP_WDO_DIS_PAT_CNT_MND |
| 39 | `ntx_effective_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 营养治疗有效标志；1:是,0:否；TAG物化：营养治疗后临床症状/膳食摄入/人体测量/实验室/代谢检测改善；承载 IP_WDO_DIS_PAT_CNT_CKD_NTX_EFF |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；39 列，主键 encounter_id, hosp_scope_soid, sys_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
