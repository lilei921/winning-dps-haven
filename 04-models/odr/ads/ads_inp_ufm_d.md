# ads_inp_ufm_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_inp_ufm_d` |
| 对象类型 | TABLE |
| 表注释 | ADS_住院(inp)_子宫肌瘤出院质控汇总 |
| 字段数 | 35 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 2 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院维度键 |
| 3 | `time_key` | timestamp without time zone | — | — | — | 否 | 是 | — | 时间代理键（出院） |
| 4 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室维度键（来自就诊模型current_dept_key） |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院范围标识 |
| 6 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统标识 |
| 7 | `gender_key` | numeric | — | 19 | 0 | 否 | 否 | — | 性别维度键 |
| 8 | `addr_province_key` | numeric | — | 19 | 0 | 否 | 否 | — | 地址-省代理键 |
| 9 | `addr_city_key` | numeric | — | 19 | 0 | 否 | 否 | — | 地址-市代理键 |
| 10 | `addr_county_key` | numeric | — | 19 | 0 | 否 | 否 | — | 地址-县代理键 |
| 11 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 |
| 12 | `current_medical_group_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗组代理键 |
| 13 | `doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 主治医生代理键 |
| 14 | `ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 病区代理键 |
| 15 | `discharge_outcome_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院情况代理键 |
| 16 | `discharge_diag_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院诊断代理键 |
| 17 | `medinsur_category_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医保类别代理键 |
| 18 | `ufm_docqual_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 手术医师资质符合的子宫肌瘤手术出院患者人次 |
| 19 | `ufm_prepop_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 根据病情完成术前准备的子宫肌瘤手术出院患者人次 |
| 20 | `ufm_opnorm_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术中操作规范的子宫肌瘤手术出院患者人次 |
| 21 | `ufm_preass_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术前评估完整的肌瘤患者人次 |
| 22 | `ufm_indic_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 手术指征符合规范的肌瘤患者人次 |
| 23 | `ufm_consent_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术前知情同意完整的肌瘤患者人次 |
| 24 | `ufm_notumor_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术中无瘤操作规范的肌瘤患者人次 |
| 25 | `ufm_hemost_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术中止血操作规范的肌瘤患者人次 |
| 26 | `ufm_oprec_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 手术记录完整的肌瘤患者人次 |
| 27 | `ufm_bldgt1k_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 出血量大于 1000ml 的肌瘤手术患者人次 |
| 28 | `ufm_comp_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 子宫肌瘤手术患者并发症发生人次 |
| 29 | `ufm_edu_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术后进行书面宣教的肌瘤患者人次 |
| 30 | `ufm_stay_day_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 子宫肌瘤手术出院患者占用总床日数 |
| 31 | `ufm_dis_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 子宫肌瘤手术出院患者总人次 |
| 32 | `ufm_inp_amt` | numeric | — | 19 | 4 | 否 | 否 | — | 子宫肌瘤手术出院患者住院总费用 |
| 33 | `ufm_drug_amt` | numeric | — | 19 | 4 | 否 | 否 | — | 子宫肌瘤手术出院患者住院药品总费用 |
| 34 | `ufm_oper_amt` | numeric | — | 19 | 4 | 否 | 否 | — | 子宫肌瘤手术出院患者住院手术治疗总费用 |
| 35 | `ufm_dspmat_amt` | numeric | — | 19 | 4 | 否 | 否 | — | 子宫肌瘤手术出院患者住院手术用一次性医用材料总费用 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；35 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
