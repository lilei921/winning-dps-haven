# ads_inp_onc_bc_surg_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_inp_onc_bc_surg_d` |
| 对象类型 | TABLE |
| 表注释 | ADS_住院(inp)_乳腺癌手术治疗住院出院质控汇总表（关联住院就诊模型） |
| 字段数 | 27 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院维度键 |
| 2 | `time_key` | timestamp without time zone | — | — | — | 否 | 是 | — | 时间代理键（出院） |
| 3 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室维度键 |
| 4 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院范围标识 |
| 6 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统标识 |
| 7 | `gender_key` | numeric | — | 19 | 0 | 否 | 否 | — | 性别代理键 |
| 8 | `medinsur_category_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医保类别代理键 |
| 9 | `bc_bcs_surg_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 乳腺癌保乳手术出院人次 |
| 10 | `bc_surg_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 乳腺癌手术出院人次 |
| 11 | `bc_sln_surg_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 行前哨淋巴结活检的乳腺癌手术出院人次 |
| 12 | `bc_mast_recon_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 乳腺癌全乳切除术后乳房重建出院人次 |
| 13 | `bc_mast_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 乳腺癌全乳切除术出院人次 |
| 14 | `bc_1trt_tnm_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 首次治疗前完成临床TNM分期的乳腺癌出院人次 |
| 15 | `bc_1trt_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 接受首次治疗的乳腺癌出院人次 |
| 16 | `bc_1trt_tnmstrat_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 首次治疗前临床TNM分期检查评估策略符合的乳腺癌出院人次 |
| 17 | `bc_early_sln_surg_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 行前哨淋巴结活检的早期乳腺癌手术出院人次 |
| 18 | `bc_early_surg_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 早期乳腺癌手术出院人次 |
| 19 | `bc_alnd_ge10_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 腋窝淋巴结清扫≥10个的乳腺癌出院人次 |
| 20 | `bc_alnd_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 行腋窝淋巴结清扫术的乳腺癌出院人次 |
| 21 | `bc_ic1_ssi_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 发生I类切口手术部位感染的乳腺癌出院人次 |
| 22 | `bc_ic1_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 乳腺癌I类切口手术出院人次 |
| 23 | `bc_surg_bed_day_cnt` | numeric | — | 19 | 4 | 否 | 否 | — | 乳腺癌手术出院占床日数 |
| 24 | `bc_surg_inp_total_amt` | numeric | — | 19 | 4 | 否 | 否 | — | 乳腺癌手术出院患者住院总费用 |
| 25 | `bc_surg_inp_drug_amt` | numeric | — | 19 | 4 | 否 | 否 | — | 乳腺癌手术出院患者住院药品总费用 |
| 26 | `bc_surg_inp_oper_amt` | numeric | — | 19 | 4 | 否 | 否 | — | 乳腺癌手术出院患者住院手术治疗总费用 |
| 27 | `bc_surg_inp_dspmat_amt` | numeric | — | 19 | 4 | 否 | 否 | — | 乳腺癌手术出院患者住院一次性医用材料总费用 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；27 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
