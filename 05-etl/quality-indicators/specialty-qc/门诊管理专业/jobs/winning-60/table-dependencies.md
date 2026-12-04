# 门诊管理_60 — 表依赖与模型补充清单

解析日期：2026-12-02。依据 [门诊管理_60.json](门诊管理_60.json) 的脚本内容及专题内对应 Task SQL，逐字核对一致。

目录迁移：2026-12-02。保留原 Excel、JSON、SQL 的 Git Blob，仅更新本清单中的 SQL 相对链接；原路径见固定迁移基线 `4bc09f9236fea62e78533c10927d7fe99f430364`。

- Job ID：`501329563704879105`；4 个 Task、4 份脚本。
- 原始 Excel：[门诊管理_60_20261202092657.xlsx](门诊管理_60_20261202092657.xlsx)，保留原始 blob。
- JSON：保留 25 个 Sheet 的列序、别名和行值。首个重复“步骤代码”列有值，现行导出映射尚未确认该列，不丢弃未知字段，暂不输出 model-oriented v1。bigint 使用字符串，已确认 integer/smallint 使用整数。
- 静态候选：限定 schema 的读写表分别登记；tmp/pg_temp 和识别的中间表排除。未限定 schema 的引用单列；不猜测模型归属。静态扫描非完整 SQL AST，不保证覆盖动态 SQL、复杂语法或存储过程。

## Task 与目标表候选

| Task | Task ID | SQL | 来源表数 | 写入表及证据 | 中间表数 |
| --- | --- | --- | ---: | --- | ---: |
| `CRV_QCTAG_RPT_60` | `501329769863309315` | [crv_qctag_rpt.sql](../../crv_qctag_rpt/winning-60.sql) | 9 | `public.crv_qctag_rpt` DELETE FROM L818；INSERT INTO L834 | 2 |
| `OUTP_QCTAG_CHEMO_REC_60` | `501350327724271619` | [outp_qctag_chemo_rec.sql](../../outp_qctag_chemo_rec/winning-60.sql) | 7 | `public.outp_qctag_chemo_rec` DELETE FROM L3269；INSERT INTO L3333 | 2 |
| `OUTP_QCTAG_ENC_60` | `501375154782726147` | [outp_qctag_enc.sql](../../outp_qctag_enc/winning-60.sql) | 9 | `public.outp_qctag_enc` DELETE FROM L2881；INSERT INTO L2945 | 2 |
| `OUTP_QCTAG_SHIFT_REC_60` | `501409593977989122` | [outp_qctag_shift_rec.sql](../../outp_qctag_shift_rec/winning-60.sql) | 4 | `public.outp_qctag_shift_rec` DELETE FROM L1399；INSERT INTO L1447 | 2 |

## 来源表候选（20 张，去重）

| 来源表 | 依赖 Task | 模型补充 |
| --- | --- | --- |
| `ods_win60.clinical_order` | OUTP_QCTAG_CHEMO_REC_60 | 待核实 |
| `ods_win60.clinical_order_item` | OUTP_QCTAG_CHEMO_REC_60 | 待核实 |
| `ods_win60.diagnosis_encounter` | OUTP_QCTAG_ENC_60 | 待核实 |
| `ods_win60.diagnosis_principal` | OUTP_QCTAG_ENC_60 | 待核实 |
| `ods_win60.emr_set` | OUTP_QCTAG_CHEMO_REC_60、OUTP_QCTAG_ENC_60 | 待核实 |
| `ods_win60.exam_category` | CRV_QCTAG_RPT_60 | 待核实 |
| `ods_win60.exam_critical_values` | CRV_QCTAG_RPT_60 | 待核实 |
| `ods_win60.exam_encounter` | CRV_QCTAG_RPT_60 | 待核实 |
| `ods_win60.exam_report` | CRV_QCTAG_RPT_60 | 待核实 |
| `ods_win60.exam_task` | CRV_QCTAG_RPT_60 | 待核实 |
| `ods_win60.organization` | OUTP_QCTAG_ENC_60 | 待核实 |
| `ods_win60.outp_doctor_schedule` | OUTP_QCTAG_SHIFT_REC_60 | 待核实 |
| `ods_win60.outp_emr_section` | OUTP_QCTAG_ENC_60 | 待核实 |
| `ods_win60.outp_schedule` | OUTP_QCTAG_SHIFT_REC_60 | 待核实 |
| `ods_win60.outpatient_encounter` | OUTP_QCTAG_CHEMO_REC_60、OUTP_QCTAG_ENC_60、OUTP_QCTAG_SHIFT_REC_60 | 待核实 |
| `ods_win60.outpatient_record` | OUTP_QCTAG_CHEMO_REC_60、OUTP_QCTAG_ENC_60 | 待核实 |
| `ods_wn_lis.dv_qt_panic_list` | CRV_QCTAG_RPT_60 | 待核实 |
| `ods_wn_lis.slave` | CRV_QCTAG_RPT_60 | 待核实 |
| `public.basedata_organization` | CRV_QCTAG_RPT_60、OUTP_QCTAG_CHEMO_REC_60、OUTP_QCTAG_ENC_60、OUTP_QCTAG_SHIFT_REC_60 | 待核实 |
| `public.value_set` | CRV_QCTAG_RPT_60、OUTP_QCTAG_CHEMO_REC_60、OUTP_QCTAG_ENC_60 | 待核实 |

## 写入表候选（4 张，去重）

| 写入表 | 关联 Task | 模型补充 |
| --- | --- | --- |
| `public.crv_qctag_rpt` | CRV_QCTAG_RPT_60 | 待核实 |
| `public.outp_qctag_chemo_rec` | OUTP_QCTAG_CHEMO_REC_60 | 待核实 |
| `public.outp_qctag_enc` | OUTP_QCTAG_ENC_60 | 待核实 |
| `public.outp_qctag_shift_rec` | OUTP_QCTAG_SHIFT_REC_60 | 待核实 |

## 待核实引用

未限定 schema 的候选标识符（可能包含 CTE、函数或语法片段）：无。

通过本地 MCP 查询实际数据源中的表、字段与约束；已有模型复用，实际 schema、系统及厂商版本需核实。未执行 SQL 或连接数据库。
