# ads_inp_inf_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_inp_inf_d` |
| 对象类型 | TABLE |
| 表注释 | ADS_住院(inp)_感染性疾病出院汇总 |
| 字段数 | 32 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 2 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间代理键（出院） |
| 3 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 当前科室代理键 |
| 4 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 6 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统SOID |
| 7 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 |
| 8 | `gender_key` | numeric | — | 19 | 0 | 否 | 否 | — | 性别代理键 |
| 9 | `addr_province_key` | numeric | — | 19 | 0 | 否 | 否 | — | 地址-省代理键 |
| 10 | `addr_city_key` | numeric | — | 19 | 0 | 否 | 否 | — | 地址-市代理键 |
| 11 | `addr_county_key` | numeric | — | 19 | 0 | 否 | 否 | — | 地址-县代理键 |
| 12 | `medinsur_category_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医保分类代理键 |
| 13 | `doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 当前床位医生代理键 |
| 14 | `ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 当前病区代理键 |
| 15 | `current_medical_group_key` | numeric | — | 19 | 0 | 否 | 否 | — | 当前医疗组代理键 |
| 16 | `discharge_outcome_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院情况代理键 |
| 17 | `discharge_diag_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院诊断代理键 |
| 18 | `flu_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 流感出院人次 |
| 19 | `flu_avdrug_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 使用抗流感病毒药物出院人次 |
| 20 | `flu_avdrug_pathpos_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 抗流感病毒药物使用前病原学诊断阳性出院人次 |
| 21 | `flu_abx_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 使用抗菌药物的流感出院人次 |
| 22 | `flu_sev_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 流感重症出院人次 |
| 23 | `flu_sev_death_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 死亡的流感重症出院人次 |
| 24 | `diarr_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 感染性腹泻出院人次 |
| 25 | `diarr_pathpos_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 病原学诊断阳性的感染性腹泻出院人次 |
| 26 | `diarr_abx_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 使用抗菌药物的感染性腹泻出院人次 |
| 27 | `diarr_fluid_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 行补液治疗的感染性腹泻出院人次 |
| 28 | `diarr_fluid_ors_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 使用ORS的补液治疗感染性腹泻出院人次 |
| 29 | `hcv_ab_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 首次HCV抗体阳性出院人次 |
| 30 | `hcv_ab_hcvrna_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 行HCV-RNA检测的HCV抗体阳性出院人次 |
| 31 | `hcvrna_pos_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | HCV-RNA阳性出院人次 |
| 32 | `hcvrna_pos_avt_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 行抗病毒治疗的HCV-RNA阳性出院人次 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；32 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
