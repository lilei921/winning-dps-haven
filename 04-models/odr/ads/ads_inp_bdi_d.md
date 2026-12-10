# ads_inp_bdi_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_inp_bdi_d` |
| 对象类型 | TABLE |
| 表注释 | ADS_住院(inp)_脑损伤评价 |
| 字段数 | 30 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | (now())::timestamp(0) without time zone | ETL执行时间 |
| 2 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 3 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间代理键（出院） |
| 4 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构SOID |
| 6 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统SOID |
| 7 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 |
| 8 | `gender_key` | numeric | — | 19 | 0 | 否 | 否 | — | 性别代理键 |
| 9 | `medinsur_category_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医保类别代理键 |
| 10 | `doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 主治医生代理键 |
| 11 | `ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 病区代理键 |
| 12 | `discharge_outcome_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院情况代理键 |
| 13 | `discharge_diag_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院诊断代理键 |
| 14 | `current_medical_group_key` | numeric | — | 19 | 0 | 否 | 否 | — | 当前医疗组代理键 |
| 15 | `sich_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 自发性脑出血出院人次 |
| 16 | `sich_cta_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 行CTA的自发性脑出血出院人次 |
| 17 | `sich_gcs_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 完成GCS评分的自发性脑出血出院人次 |
| 18 | `sich_mrs_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 完成mRS评估的自发性脑出血出院人次 |
| 19 | `sich_mild_ehyp_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 行紧急降压的轻中度自发性脑出血出院人次 |
| 20 | `sich_mild_ahpn_eff_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 降压有效缓解的轻中度自发性脑出血出院人次 |
| 21 | `sich_fu6m_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 完成6个月随访的自发性脑出血出院人次 |
| 22 | `stbi_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 急性重型颅脑创伤出院人次 |
| 23 | `stbi_icp_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 行ICP监测的急性重型颅脑创伤出院人次 |
| 24 | `tbi_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 急性颅脑创伤出院人次 |
| 25 | `tbi_gcs_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 完成GCS评估的急性颅脑创伤出院人次 |
| 26 | `tbi_fu6m_gos_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 完成6个月随访GOS评估的急性颅脑创伤出院人次 |
| 27 | `aci_first_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 急性脑梗死初诊出院人次 |
| 28 | `aci_first_cvimg_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 完成脑血管影像学评估的急性脑梗死初诊出院人次 |
| 29 | `ci_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 脑梗死出院人次 |
| 30 | `ci_rehab_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 接受康复治疗的脑梗死出院人次 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；30 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
