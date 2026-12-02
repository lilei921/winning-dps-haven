# 门诊专项_60 — 表依赖与模型补充清单

解析日期：2026-12-01。依据 [门诊专项_60.json](门诊专项_60.json) 中 `etl_task_step.sql_script` 与专题内对应 Task 的 6 份 SQL（逐一比对，内容一致，仅忽略首尾空白）。本文件记录作业的实际表级依赖，不是模型定义。

目录迁移：2026-12-02。保留原 Excel、JSON、SQL 的 Git Blob，仅更新本清单中的 SQL 相对链接；原路径见固定迁移基线 `4bc09f9236fea62e78533c10927d7fe99f430364`。

## 作业及数据源

- Job：`门诊专项_60`，ID：`532040876789760`。
- 数据源：`HDW_greenplum_GA`，ID：`331555549422239744`，Greenplum，数据库 `HOSPITAL_HDW_GA2604`。源端和目标端使用同一数据源；实际 schema 以 SQL 为准，不使用 DF Job 默认 `public` 替代。
- 6 个 DF Task 均为 `ExecuteScript`，实际读写表依据 SQL 判定，而非仅依赖 Task 配置中的 table_name。
- 通过 SQL 的 FROM/JOIN/USING、DELETE FROM/INSERT INTO 等语句识别实际读写表；排除注释、字符串、函数表达式与脚本自建的 `tmp`、`pg_temp` 中间表。
- 统计：24 张去重来源表（ods_win60 22、public 2），6 张目标表，合计 30 张待核实模型；13 张脚本中间表不纳入模型补充清单。

## Task 与目标表

| Task | Task ID | SQL | 来源表数 | 目标表 | 写入证据（SQL 行号） | 中间表数 |
| --- | --- | --- | ---: | --- | --- | ---: |
| `outp_qctag_rx_dtl` | `532040876867584` | [outp_qctag_rx_dtl.sql](../../outp_qctag_rx_dtl/winning-60.sql) | 10 | `public.outp_qctag_rx_dtl` | DELETE FROM L258；INSERT INTO L260 | 2 |
| `outp_qctag_settlement_dtl` | `532040881762304` | [outp_qctag_settlement_dtl.sql](../../outp_qctag_settlement_dtl/winning-60.sql) | 11 | `public.outp_qctag_settlement_dtl` | DELETE FROM L261；INSERT INTO L263 | 3 |
| `outp_qctag_settlement` | `532040886697984` | [outp_qctag_settlement.sql](../../outp_qctag_settlement/winning-60.sql) | 6 | `public.outp_qctag_settlement` | DELETE FROM L194；INSERT INTO L196 | 2 |
| `outp_qctag_enc_app` | `532040891437056` | [outp_qctag_enc_app.sql](../../outp_qctag_enc_app/winning-60.sql) | 6 | `public.outp_qctag_enc_app` | DELETE FROM L124；INSERT INTO L126 | 2 |
| `outp_qctag_enc_reg` | `532040896524288` | [outp_qctag_enc_reg.sql](../../outp_qctag_enc_reg/winning-60.sql) | 7 | `public.outp_qctag_enc_reg` | DELETE FROM L159；INSERT INTO L161 | 2 |
| `outp_qctag_enc` | `532040901718016` | [outp_qctag_enc.sql](../../outp_qctag_enc/winning-60.sql) | 11 | `public.outp_qctag_enc` | DELETE FROM L548；INSERT INTO L555 | 2 |

## 来源表清单（24 张，去重）

同一 schema.table 只登记一次。后续 MCP 按完整限定名查询模型，不按表名猜测 schema。

| 来源表 | 依赖 Task | 模型补充 |
| --- | --- | --- |
| `ods_win60.appointment` | outp_qctag_enc_app、outp_qctag_enc_reg | 待核实 |
| `ods_win60.charging_item` | outp_qctag_settlement_dtl、outp_qctag_settlement | 待核实 |
| `ods_win60.clinical_order` | outp_qctag_rx_dtl | 待核实 |
| `ods_win60.clinical_order_item` | outp_qctag_rx_dtl | 待核实 |
| `ods_win60.diagnosis_encounter` | outp_qctag_enc | 待核实 |
| `ods_win60.diagnosis_principal` | outp_qctag_enc | 待核实 |
| `ods_win60.drug_order` | outp_qctag_rx_dtl | 待核实 |
| `ods_win60.employee_info` | outp_qctag_rx_dtl、outp_qctag_enc | 待核实 |
| `ods_win60.emr_set` | outp_qctag_enc | 待核实 |
| `ods_win60.ess_category` | outp_qctag_enc_reg | 待核实 |
| `ods_win60.medical_service` | outp_qctag_settlement_dtl | 待核实 |
| `ods_win60.medicine` | outp_qctag_rx_dtl、outp_qctag_settlement_dtl、outp_qctag_settlement | 待核实 |
| `ods_win60.medicine_detail` | outp_qctag_rx_dtl、outp_qctag_settlement_dtl | 待核实 |
| `ods_win60.organization` | outp_qctag_rx_dtl、outp_qctag_enc_app、outp_qctag_enc_reg、outp_qctag_enc | 待核实 |
| `ods_win60.outp_emr_section` | outp_qctag_enc | 待核实 |
| `ods_win60.outpatient_encounter` | outp_qctag_rx_dtl、outp_qctag_settlement_dtl、outp_qctag_enc_app、outp_qctag_enc_reg、outp_qctag_enc | 待核实 |
| `ods_win60.outpatient_record` | outp_qctag_enc | 待核实 |
| `ods_win60.register` | outp_qctag_settlement_dtl、outp_qctag_enc_app、outp_qctag_enc_reg | 待核实 |
| `ods_win60.settlement` | outp_qctag_settlement_dtl、outp_qctag_settlement | 待核实 |
| `ods_win60.settlement_detail` | outp_qctag_settlement_dtl、outp_qctag_settlement | 待核实 |
| `ods_win60.settlement_detail_ext` | outp_qctag_settlement_dtl | 待核实 |
| `ods_win60.triage` | outp_qctag_enc | 待核实 |
| `public.basedata_organization` | outp_qctag_rx_dtl、outp_qctag_settlement_dtl、outp_qctag_settlement、outp_qctag_enc_app、outp_qctag_enc_reg、outp_qctag_enc | 待核实 |
| `public.value_set` | outp_qctag_rx_dtl、outp_qctag_settlement_dtl、outp_qctag_settlement、outp_qctag_enc_app、outp_qctag_enc_reg、outp_qctag_enc | 待核实 |

## 目标表清单（6 张）

| 目标表 | 写入 Task | 模型补充 |
| --- | --- | --- |
| `public.outp_qctag_enc` | outp_qctag_enc | 待核实 |
| `public.outp_qctag_enc_app` | outp_qctag_enc_app | 待核实 |
| `public.outp_qctag_enc_reg` | outp_qctag_enc_reg | 待核实 |
| `public.outp_qctag_rx_dtl` | outp_qctag_rx_dtl | 待核实 |
| `public.outp_qctag_settlement` | outp_qctag_settlement | 待核实 |
| `public.outp_qctag_settlement_dtl` | outp_qctag_settlement_dtl | 待核实 |

## 本地 MCP 补充要求

1. 连接与上述数据源对应的实际环境；以数据库、schema、table 组合定位物理表，保留 schema 差异。
2. 对 30 张表查询真实表结构、表说明、字段名/类型/长度或精度/可空性/字段注释、主键及其他已知约束；已有模型先复用，不重复建档。跨专业共享表亦复用同一模型。
3. 根据仓库 `03-sources/` 与 `04-models/` 现行模型组织规范及实际归属保存模型；本目录仅维护依赖清单，补充后将“待核实”更新为模型路径。脚本中的中间表结构由 SQL 自身维护，无须独立补充。
4. 本次仅完成静态 SQL 与配置快照核对，未连接数据库；表是否存在、真实字段、物理表/视图类型、主键及模型归属尚未通过 MCP 验证，不以 SQL 注释替代数据库事实。
