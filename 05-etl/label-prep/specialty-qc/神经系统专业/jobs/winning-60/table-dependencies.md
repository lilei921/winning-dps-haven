# 神经系统专业_60 — 表依赖与模型补充清单

解析日期：2026-12-01。依据 [神经系统专业_60.json](神经系统专业_60.json) 中 `etl_task_step.sql_script` 与专题内对应 Task 的 5 份 SQL（逐一比对，内容一致，仅忽略首尾空白）。本文件记录作业的实际表级依赖，不是模型定义。

目录迁移：2026-12-02；原 Excel、JSON 和 SQL 的 Git Blob 保持不变，仅更新本依赖清单中的 SQL 相对链接。原始证据见迁移基线 `f6c7acc2af2003a6ae47989f19a23a31c0bd2a34`。

## 作业及数据源

- Job：`神经系统专业_60`，ID：`501348867435390979`。
- 数据源：`HDW_greenplum_GA`，ID：`331555549422239744`，Greenplum，数据库 `HOSPITAL_HDW_GA2604`。源端和目标端使用同一数据源；实际 schema 以 SQL 为准，不使用 DF Job 默认 `ods` 替代。
- 5 个 DF Task 均为 `ExecuteScript`，`etl_task_table.table_name=ExecuteScript` 为配置占位，不是真实业务表。
- 通过 SQL 的 FROM/JOIN/USING、DELETE FROM/INSERT INTO 等语句识别实际读写表；排除注释、字符串、函数表达式与脚本自建的 `tmp` 中间表。
- 统计：32 张去重来源表（ods_win60 28、ods_sf 2、public 2），5 张目标表，合计 37 张待核实模型；60 张脚本中间表不纳入模型补充清单。

## Task 与目标表

| Task | Task ID | SQL | 来源表数 | 目标表 | 写入证据（SQL 行号） | 中间表数 |
| --- | --- | --- | ---: | --- | --- | ---: |
| `NEU_QCTAG_INP_CAG_60` | `501349159493167107` | [neu_qctag_inp_cag.sql](../../neu_qctag_inp_cag/winning-60.sql) | 14 | `public.neu_qctag_inp_cag` | DELETE FROM L1015；INSERT INTO L1023 | 10 |
| `NEU_QCTAG_INP_CAS_60` | `501349314111989762` | [neu_qctag_inp_cas.sql](../../neu_qctag_inp_cas/winning-60.sql) | 19 | `public.neu_qctag_inp_cas` | DELETE FROM L1400；INSERT INTO L1408 | 14 |
| `NEU_QCTAG_INP_CI_60` | `501349548187707394` | [neu_qctag_inp_ci.sql](../../neu_qctag_inp_ci/winning-60.sql) | 19 | `public.neu_qctag_inp_ci` | DELETE FROM L1691；INSERT INTO L1699 | 15 |
| `NEU_QCTAG_INP_EP_CSE_60` | `501349743608719362` | [neu_qctag_inp_ep_cse.sql](../../neu_qctag_inp_ep_cse/winning-60.sql) | 23 | `public.neu_qctag_inp_ep_cse` | DELETE FROM L1548；INSERT INTO L1556 | 14 |
| `NEU_QCTAG_INP_PD_60` | `501349900375025667` | [neu_qctag_inp_pd.sql](../../neu_qctag_inp_pd/winning-60.sql) | 13 | `public.neu_qctag_inp_pd` | DELETE FROM L887；INSERT INTO L895 | 7 |

## 来源表清单（32 张，去重）

同一 schema.table 只登记一次；Task 列为 `NEU_QCTAG_INP_` 后缀。后续 MCP 按完整限定名查询模型，不按表名猜测 schema。

| 来源表 | 依赖 Task | 模型补充 |
| --- | --- | --- |
| `ods_sf.p_visit_plan_patient` | CAS_60、EP_CSE_60 | 待核实 |
| `ods_sf.p_visit_record` | CAS_60、CI_60、EP_CSE_60 | 待核实 |
| `ods_win60.chart_item_value` | EP_CSE_60 | 待核实 |
| `ods_win60.chart_main` | CAS_60、CI_60、EP_CSE_60 | 待核实 |
| `ods_win60.emg_emr_data_element` | EP_CSE_60 | 待核实 |
| `ods_win60.emg_emr_set` | EP_CSE_60 | 待核实 |
| `ods_win60.employee_info` | CI_60 | 待核实 |
| `ods_win60.frequency` | EP_CSE_60 | 待核实 |
| `ods_win60.inp_cli_order` | CAG_60、CAS_60、CI_60、EP_CSE_60、PD_60 | 待核实 |
| `ods_win60.inp_cli_order_item` | CAG_60、CAS_60、CI_60、EP_CSE_60、PD_60 | 待核实 |
| `ods_win60.inp_emr_section_data_element` | CI_60 | 待核实 |
| `ods_win60.inp_patient_enc_diagnosis` | CI_60 | 待核实 |
| `ods_win60.inp_surgical_plan` | CI_60 | 待核实 |
| `ods_win60.inpat_health_condition` | EP_CSE_60 | 待核实 |
| `ods_win60.inpatient_bill_detail` | CAG_60、CAS_60 | 待核实 |
| `ods_win60.inpatient_emr_content` | CAG_60、CAS_60、EP_CSE_60、PD_60 | 待核实 |
| `ods_win60.inpatient_emr_section` | CAS_60、EP_CSE_60 | 待核实 |
| `ods_win60.inpatient_emr_set` | CAG_60、CAS_60、CI_60、EP_CSE_60、PD_60 | 待核实 |
| `ods_win60.inpatient_encounter` | CAG_60、CAS_60、CI_60、EP_CSE_60、PD_60 | 待核实 |
| `ods_win60.inpatient_participant` | CI_60 | 待核实 |
| `ods_win60.inpatient_record` | CAG_60 | 待核实 |
| `ods_win60.mahp_dmts_icd_diagnosis` | CAG_60、CAS_60、CI_60、EP_CSE_60、PD_60 | 待核实 |
| `ods_win60.mahp_dmts_icd_operation` | CAG_60、CAS_60、EP_CSE_60、PD_60 | 待核实 |
| `ods_win60.mahp_dmts_main` | CAG_60、CAS_60、CI_60、EP_CSE_60、PD_60 | 待核实 |
| `ods_win60.mahp_dmts_patient` | CAS_60、CI_60、EP_CSE_60、PD_60 | 待核实 |
| `ods_win60.medtech_lis_report_result` | CI_60 | 待核实 |
| `ods_win60.medtech_report` | CAG_60、CAS_60、CI_60、EP_CSE_60、PD_60 | 待核实 |
| `ods_win60.medtech_ris_report_result` | CAG_60、CAS_60、EP_CSE_60 | 待核实 |
| `ods_win60.nis_chart_base_template` | CAS_60、CI_60、EP_CSE_60 | 待核实 |
| `ods_win60.organization` | PD_60 | 待核实 |
| `public.basedata_organization` | CAG_60、CAS_60、CI_60、EP_CSE_60、PD_60 | 待核实 |
| `public.value_set` | CAG_60、CAS_60、CI_60、EP_CSE_60、PD_60 | 待核实 |

## 目标表清单（5 张）

| 目标表 | 写入 Task | 模型补充 |
| --- | --- | --- |
| `public.neu_qctag_inp_cag` | NEU_QCTAG_INP_CAG_60 | 待核实 |
| `public.neu_qctag_inp_cas` | NEU_QCTAG_INP_CAS_60 | 待核实 |
| `public.neu_qctag_inp_ci` | NEU_QCTAG_INP_CI_60 | 待核实 |
| `public.neu_qctag_inp_ep_cse` | NEU_QCTAG_INP_EP_CSE_60 | 待核实 |
| `public.neu_qctag_inp_pd` | NEU_QCTAG_INP_PD_60 | 待核实 |

## 本地 MCP 补充要求

1. 连接与上述数据源对应的实际环境；以数据库、schema、table 组合定位物理表，保留 schema 差异。
2. 对 37 张表查询真实表结构、表说明、字段名/类型/长度或精度/可空性/字段注释、主键及其他已知约束；已有模型先复用，不重复建档。
3. 根据仓库 `03-sources/` 与 `04-models/` 现行模型组织规范及实际归属保存模型；本目录仅维护依赖清单，补充后将“待核实”更新为模型路径。脚本中的 `tmp` 表结构由 SQL 自身维护，无须独立补充。
4. 本次仅完成静态 SQL 与配置快照核对，未连接数据库；表是否存在、真实字段、物理表/视图类型、主键及模型归属尚未通过 MCP 验证，不以 SQL 注释替代数据库事实。
