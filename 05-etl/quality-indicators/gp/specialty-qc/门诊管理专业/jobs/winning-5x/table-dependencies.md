# 门诊管理专业_5X — 表依赖与模型补充清单

解析日期：2026-12-02。依据 [门诊管理专业_5X.json](门诊管理专业_5X.json) 的脚本内容及专题内对应 Task SQL，逐字核对一致。

目录迁移：2026-12-02。保留原 Excel、JSON、SQL 的 Git Blob，仅更新本清单中的 SQL 相对链接；原路径见固定迁移基线 `4bc09f9236fea62e78533c10927d7fe99f430364`。

- Job ID：`523266686842300424`；6 个 Task、6 份脚本。
- 原始 Excel：[门诊管理专业_5X_20261202092014.xlsx](门诊管理专业_5X_20261202092014.xlsx)，保留原始 blob。
- JSON：保留 25 个 Sheet 的列序、别名和行值。首个重复“步骤代码”列有值，现行导出映射尚未确认该列，不丢弃未知字段，暂不输出 model-oriented v1。bigint 使用字符串，已确认 integer/smallint 使用整数。
- 静态候选：限定 schema 的读写表分别登记；tmp/pg_temp 和识别的中间表排除。未限定 schema 的引用单列；不猜测模型归属。静态扫描非完整 SQL AST，不保证覆盖动态 SQL、复杂语法或存储过程。

## Task 与目标表候选

| Task | Task ID | SQL | 来源表数 | 写入表及证据 | 中间表数 |
| --- | --- | --- | ---: | --- | ---: |
| `OUTP_QCTAG_AE_RPT_5X` | `523266650335078402` | [outp_qctag_ae_rpt.sql](../../outp_qctag_ae_rpt/winning-5x.sql) | 1 | `public.outp_qctag_ae_rpt` DELETE FROM L244；INSERT INTO L248 | 2 |
| `CRV_QCTAG_RPT_5X` | `501330274521966592` | [crv_qctag_rpt.sql](../../crv_qctag_rpt/winning-5x.sql) | 1 | `public.crv_qctag_rpt` DELETE FROM L157；INSERT INTO L161 | 2 |
| `OUTP_QCTAG_LIS_SPEC_5X` | `523266738381907970` | [outp_qctag_lis_spec.sql](../../outp_qctag_lis_spec/winning-5x.sql) | 2 | `public.outp_qctag_lis_spec` DELETE FROM L163；INSERT INTO L167 | 2 |
| `OUTP_QCTAG_OPER_REC_5X` | `523267167878637570` | [outp_qctag_oper_rec.sql](../../outp_qctag_oper_rec/winning-5x.sql) | 3 | `public.outp_qctag_oper_rec` DELETE FROM L166；INSERT INTO L170 | 2 |
| `OUTP_QCTAG_ENC_5X` | `501374901379655683` | [outp_qctag_enc.sql](../../outp_qctag_enc/winning-5x.sql) | 6 | `public.outp_qctag_enc` DELETE FROM L170；INSERT INTO L174 | 2 |
| `OUTP_QCTAG_SHIFT_REC_5X` | `501409387819558914` | [outp_qctag_shift_rec.sql](../../outp_qctag_shift_rec/winning-5x.sql) | 3 | `public.outp_qctag_shift_rec` DELETE FROM L151；INSERT INTO L155 | 2 |

## 来源表候选（13 张，去重）

| 来源表 | 依赖 Task | 模型补充 |
| --- | --- | --- |
| `ods_blsj.aers_event` | OUTP_QCTAG_AE_RPT_5X | 待核实 |
| `ods_his.gh_ghlbk` | OUTP_QCTAG_ENC_5X | 待核实 |
| `ods_his.gh_ghzdk` | OUTP_QCTAG_ENC_5X | 待核实 |
| `ods_his.gh_yy_pbzb` | OUTP_QCTAG_SHIFT_REC_5X | 待核实 |
| `ods_his.gh_yy_pbzbmx` | OUTP_QCTAG_SHIFT_REC_5X | 待核实 |
| `ods_his.sf_brxxk` | OUTP_QCTAG_ENC_5X | 待核实 |
| `ods_his.sf_ys_mzblzdk` | OUTP_QCTAG_ENC_5X | 待核实 |
| `ods_his.ss_ssdjk` | OUTP_QCTAG_OPER_REC_5X | 待核实 |
| `ods_his.yy_ksbmk` | OUTP_QCTAG_OPER_REC_5X、OUTP_QCTAG_ENC_5X、OUTP_QCTAG_SHIFT_REC_5X | 待核实 |
| `ods_his.yy_zgbmk` | OUTP_QCTAG_OPER_REC_5X、OUTP_QCTAG_ENC_5X | 待核实 |
| `ods_wn_lis.dv_qt_panic_list` | CRV_QCTAG_RPT_5X | 待核实 |
| `ods_wn_lis.lis_acceptitems` | OUTP_QCTAG_LIS_SPEC_5X | 待核实 |
| `ods_wn_lis.lis_ordermaster` | OUTP_QCTAG_LIS_SPEC_5X | 待核实 |

## 写入表候选（6 张，去重）

| 写入表 | 关联 Task | 模型补充 |
| --- | --- | --- |
| `public.crv_qctag_rpt` | CRV_QCTAG_RPT_5X | 待核实 |
| `public.outp_qctag_ae_rpt` | OUTP_QCTAG_AE_RPT_5X | 待核实 |
| `public.outp_qctag_enc` | OUTP_QCTAG_ENC_5X | 待核实 |
| `public.outp_qctag_lis_spec` | OUTP_QCTAG_LIS_SPEC_5X | 待核实 |
| `public.outp_qctag_oper_rec` | OUTP_QCTAG_OPER_REC_5X | 待核实 |
| `public.outp_qctag_shift_rec` | OUTP_QCTAG_SHIFT_REC_5X | 待核实 |

## 待核实引用

未限定 schema 的候选标识符（可能包含 CTE、函数或语法片段）：无。

通过本地 MCP 查询实际数据源中的表、字段与约束；已有模型复用，实际 schema、系统及厂商版本需核实。未执行 SQL 或连接数据库。
