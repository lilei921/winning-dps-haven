# ads_medtech_ris_cdu_report_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_medtech_ris_cdu_report_d` |
| 对象类型 | TABLE |
| 表注释 | ads_医技(medtech)_超声专业质控报告信息 |
| 字段数 | 37 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键 |
| 2 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 3 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 4 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 5 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间代理键 |
| 6 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键 |
| 7 | `ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 病区代理键 |
| 8 | `doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医生代理键 |
| 9 | `ris_instrument_key` | numeric | — | 19 | 0 | 否 | 否 | — | 检查仪器代理键 |
| 10 | `cdu_report_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 超声报告数 |
| 11 | `cdu_report_qualified_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 超声合格报告数 |
| 12 | `cdu_in48hcpt_report_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 住院超声报告48小时内完成数 |
| 13 | `cdu_in_report_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 住院超声报告数 |
| 14 | `cdu_out_report_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 门急诊超声报告数 |
| 15 | `cdu_breast_report_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 乳腺病变超声报告数 |
| 16 | `cdu_breastrads_report_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 行BI?RADS分类的乳腺病变超声报告数 |
| 17 | `cdu_in_pos_report_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 住院超声阳性报告数 |
| 18 | `cdu_out_pos_report_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 门急诊超声阳性报告数 |
| 19 | `cdu_diag_report_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 有对应病理或临床诊断超声报告数 |
| 20 | `cdu_diagvalid_report_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 超声诊断与病理或临床诊断符合报告数 |
| 21 | `cdu_breastmass_diag_report_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 超声诊断为乳腺占位并送病理检验报告数 |
| 22 | `cdu_breastmass_diagvalid_report_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 乳腺超声诊断为乳腺癌或非乳腺癌与病理检验结果相一致报告数 |
| 23 | `cdu_interpose_report_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 超声介入报告数 |
| 24 | `cdu_interpose_com_report_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 超声介入相关主要并发症发生报告数 |
| 25 | `cdu_critical_report_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 超声危急值报告数 |
| 26 | `cdu_critical_in10m_report_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 超声危急值10分钟内通报报告数 |
| 27 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统SOID |
| 28 | `cdu_cas50_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 超声诊断颈动脉狭窄并可获得DSA或CTA等其他影像结果人数 |
| 29 | `cdu_cas50_diagfit_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 超声诊断为颈动脉狭窄与DSA或CTA等其他影像结果相符合人数 |
| 30 | `cdu_puerpera_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 超声产检的孕妇数量 |
| 31 | `cdu_fetal_abn_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 超声查出胎儿重大致死性畸形的孕妇数量 |
| 32 | `cdu_abnormal_rpt_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 异常报告数量 |
| 33 | `cdu_thyroid_path_report_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 甲状腺结节送病理检查报告数；对应指标 EXM_USX_RPT_RPTD_CNT_THYROID_PATH |
| 34 | `cdu_in_order_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 临床开具住院超声检查申请单数 |
| 35 | `cdu_thyroid_dxmatch_report_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 甲状腺超声诊断与病理一致报告数；对应指标 EXM_USX_RPT_RPTD_CNT_THYROID_DX_MATCH |
| 36 | `cdu_ovary_path_report_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 卵巢附件病变送病理检查报告数；对应指标 EXM_USX_RPT_RPTD_CNT_OVARY_PATH |
| 37 | `cdu_ovary_dxmatch_report_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 卵巢附件超声诊断与病理一致报告数；对应指标 EXM_USX_RPT_RPTD_CNT_OVARY_DX_MATCH |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；37 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
