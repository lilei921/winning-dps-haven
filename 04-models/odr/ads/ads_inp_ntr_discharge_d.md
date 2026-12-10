# ads_inp_ntr_discharge_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_inp_ntr_discharge_d` |
| 对象类型 | TABLE |
| 表注释 | ADS_临床营养(ntr)_住院出院患者营养质量汇总表 |
| 字段数 | 38 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 2 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间代理键（出院时间） |
| 3 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院科室代理键 |
| 4 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 6 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统SOID |
| 7 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 |
| 8 | `gender_key` | numeric | — | 19 | 0 | 否 | 否 | — | 性别代理键 |
| 9 | `addr_province_key` | numeric | — | 19 | 0 | 否 | 否 | — | 地址-省代理键 |
| 10 | `addr_city_key` | numeric | — | 19 | 0 | 否 | 否 | — | 地址-市代理键 |
| 11 | `addr_county_key` | numeric | — | 19 | 0 | 否 | 否 | — | 地址-县代理键 |
| 12 | `medinsur_category_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医保类别代理键 |
| 13 | `doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 当前主治医生代理键 |
| 14 | `ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 当前病区代理键 |
| 15 | `diag_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院诊断代理键 |
| 16 | `dis_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 出院人次 |
| 17 | `nrs_dis_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 完成营养风险筛查住院患者出院人次 |
| 18 | `nrp_dis_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 存在营养风险住院患者出院人次 |
| 19 | `nrp_ntx_dis_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 存在营养风险并接受营养治疗的住院患者出院人次 |
| 20 | `dm_dis_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 糖尿病住院患者出院人次 |
| 21 | `dm_nasx_dis_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 进行营养评估的糖尿病住院患者出院人次 |
| 22 | `dm_ntx_dis_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 接受营养治疗的糖尿病住院患者出院人次 |
| 23 | `dm_inst_ntx_dis_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 使用胰岛素治疗并接受营养治疗的糖尿病住院患者出院人次 |
| 24 | `dm_inst_ntx_idrd_dis_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 营养治疗后胰岛素剂量减少的糖尿病住院患者出院人次 |
| 25 | `nrs24_dis_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 入院24小时内完成营养风险筛查住院患者出院人次 |
| 26 | `nrs_nrp_dis_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 完成营养风险筛查且阳性的住院患者出院人次 |
| 27 | `nasx_dis_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 完成营养评估的住院患者出院人次 |
| 28 | `emm_dis_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 完成能量代谢测定的住院患者出院人次 |
| 29 | `bca_dis_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 完成人体成分分析的住院患者出院人次 |
| 30 | `pn_dis_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 接受肠外营养治疗的住院患者出院人次 |
| 31 | `en_dis_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 接受肠内营养治疗的住院患者出院人次 |
| 32 | `fsmp_dis_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 使用特殊医学用途配方食品治疗的住院患者出院人次 |
| 33 | `htf_dis_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 使用食物匀浆治疗的住院患者出院人次 |
| 34 | `ckd_dis_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 慢性肾脏病住院患者出院人次 |
| 35 | `ckd_nasx_dis_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 进行营养评估的慢性肾脏病住院患者出院人次 |
| 36 | `ckd_ntx_dis_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 接受营养治疗的慢性肾脏病住院患者出院人次 |
| 37 | `ckd_ntx_eff_dis_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 慢性肾脏病住院患者营养治疗有效出院人次 |
| 38 | `mnd_dis_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 病案首页含营养不良相关诊断的出院患者出院人次 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；38 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
