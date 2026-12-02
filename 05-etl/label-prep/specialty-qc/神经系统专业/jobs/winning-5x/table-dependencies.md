# 神经系统专业_5X — 表依赖与模型补充清单

解析日期：2026-12-02。依据 [神经系统专业_5X.json](神经系统专业_5X.json) 的脚本内容及专题内对应 Task SQL，逐字核对一致。

目录迁移：2026-12-02；原 Excel、JSON 和 SQL 的 Git Blob 保持不变，仅更新本依赖清单中的 SQL 相对链接。原始证据见迁移基线 `f6c7acc2af2003a6ae47989f19a23a31c0bd2a34`。

- Job ID：`501349979831920640`；5 个 Task、5 份脚本。
- 原始 Excel：[神经系统专业_5X_20261202091826.xlsx](神经系统专业_5X_20261202091826.xlsx)，保留原始 blob。
- JSON：保留 25 个 Sheet 的列序、别名和行值。首个重复“步骤代码”列有值，现行导出映射尚未确认该列，不丢弃未知字段，暂不输出 model-oriented v1。bigint 使用字符串，已确认 integer/smallint 使用整数。
- 静态候选：限定 schema 的读写表分别登记；tmp/pg_temp 和识别的中间表排除。未限定 schema 的引用单列；不猜测模型归属。静态扫描非完整 SQL AST，不保证覆盖动态 SQL、复杂语法或存储过程。

## Task 与目标表候选

| Task | Task ID | SQL | 来源表数 | 写入表及证据 | 中间表数 |
| --- | --- | --- | ---: | --- | ---: |
| `NEU_QCTAG_INP_PD_5X` | `501349979831920651` | [neu_qctag_inp_pd.sql](../../neu_qctag_inp_pd/winning-5x.sql) | 9 | `public.neu_qctag_inp_pd` DELETE FROM L980；INSERT INTO L988 | 9 |
| `NEU_QCTAG_INP_EP_CSE_5X` | `501349979831920648` | [neu_qctag_inp_ep_cse.sql](../../neu_qctag_inp_ep_cse/winning-5x.sql) | 14 | `public.neu_qctag_inp_ep_cse` DELETE FROM L1167；INSERT INTO L1175 | 11 |
| `NEU_QCTAG_INP_CI_5X` | `501349979831920647` | [neu_qctag_inp_ci.sql](../../neu_qctag_inp_ci/winning-5x.sql) | 14 | `public.neu_qctag_inp_ci` DELETE FROM L1239；INSERT INTO L1247 | 11 |
| `NEU_QCTAG_INP_CAS_5X` | `501349979831920644` | [neu_qctag_inp_cas.sql](../../neu_qctag_inp_cas/winning-5x.sql) | 13 | `public.neu_qctag_inp_cas` DELETE FROM L1144；INSERT INTO L1152 | 11 |
| `NEU_QCTAG_INP_CAG_5X` | `501349979831920643` | [neu_qctag_inp_cag.sql](../../neu_qctag_inp_cag/winning-5x.sql) | 9 | `public.neu_qctag_inp_cag` DELETE FROM L932；INSERT INTO L940 | 9 |

## 来源表候选（15 张，去重）

| 来源表 | 依赖 Task | 模型补充 |
| --- | --- | --- |
| `ods_cis.cpoe_brsyk` | NEU_QCTAG_INP_PD_5X、NEU_QCTAG_INP_EP_CSE_5X、NEU_QCTAG_INP_CI_5X、NEU_QCTAG_INP_CAS_5X、NEU_QCTAG_INP_CAG_5X | 待核实 |
| `ods_cis.emr_blwjjgnrk` | NEU_QCTAG_INP_PD_5X、NEU_QCTAG_INP_EP_CSE_5X、NEU_QCTAG_INP_CI_5X、NEU_QCTAG_INP_CAS_5X、NEU_QCTAG_INP_CAG_5X | 待核实 |
| `ods_cis.emr_qtbljlk` | NEU_QCTAG_INP_PD_5X、NEU_QCTAG_INP_EP_CSE_5X、NEU_QCTAG_INP_CI_5X、NEU_QCTAG_INP_CAS_5X、NEU_QCTAG_INP_CAG_5X | 待核实 |
| `ods_his.bq_cqyzk` | NEU_QCTAG_INP_PD_5X、NEU_QCTAG_INP_EP_CSE_5X、NEU_QCTAG_INP_CI_5X、NEU_QCTAG_INP_CAS_5X、NEU_QCTAG_INP_CAG_5X | 待核实 |
| `ods_his.bq_lsyzk` | NEU_QCTAG_INP_PD_5X、NEU_QCTAG_INP_EP_CSE_5X、NEU_QCTAG_INP_CI_5X、NEU_QCTAG_INP_CAS_5X、NEU_QCTAG_INP_CAG_5X | 待核实 |
| `ods_his.ss_ssdjk` | NEU_QCTAG_INP_PD_5X、NEU_QCTAG_INP_EP_CSE_5X、NEU_QCTAG_INP_CI_5X、NEU_QCTAG_INP_CAS_5X、NEU_QCTAG_INP_CAG_5X | 待核实 |
| `ods_his.zy_brfymxk` | NEU_QCTAG_INP_CAS_5X、NEU_QCTAG_INP_CAG_5X | 待核实 |
| `ods_his.zy_brzdqk` | NEU_QCTAG_INP_PD_5X、NEU_QCTAG_INP_EP_CSE_5X、NEU_QCTAG_INP_CI_5X、NEU_QCTAG_INP_CAS_5X | 待核实 |
| `ods_sf.p_specialized_plan` | NEU_QCTAG_INP_EP_CSE_5X、NEU_QCTAG_INP_CI_5X、NEU_QCTAG_INP_CAS_5X | 待核实 |
| `ods_sf.p_visit_plan_patient` | NEU_QCTAG_INP_EP_CSE_5X、NEU_QCTAG_INP_CI_5X、NEU_QCTAG_INP_CAS_5X | 待核实 |
| `ods_sf.p_visit_record` | NEU_QCTAG_INP_EP_CSE_5X、NEU_QCTAG_INP_CI_5X、NEU_QCTAG_INP_CAS_5X | 待核实 |
| `ods_wn_lis.lis_list` | NEU_QCTAG_INP_EP_CSE_5X、NEU_QCTAG_INP_CI_5X | 待核实 |
| `ods_wn_lis.lis_result` | NEU_QCTAG_INP_EP_CSE_5X、NEU_QCTAG_INP_CI_5X | 待核实 |
| `ods_wn_ris.ris_list` | NEU_QCTAG_INP_PD_5X、NEU_QCTAG_INP_EP_CSE_5X、NEU_QCTAG_INP_CI_5X、NEU_QCTAG_INP_CAS_5X、NEU_QCTAG_INP_CAG_5X | 待核实 |
| `ods_wn_ris.ris_result` | NEU_QCTAG_INP_PD_5X、NEU_QCTAG_INP_EP_CSE_5X、NEU_QCTAG_INP_CI_5X、NEU_QCTAG_INP_CAS_5X、NEU_QCTAG_INP_CAG_5X | 待核实 |

## 写入表候选（5 张，去重）

| 写入表 | 关联 Task | 模型补充 |
| --- | --- | --- |
| `public.neu_qctag_inp_cag` | NEU_QCTAG_INP_CAG_5X | 待核实 |
| `public.neu_qctag_inp_cas` | NEU_QCTAG_INP_CAS_5X | 待核实 |
| `public.neu_qctag_inp_ci` | NEU_QCTAG_INP_CI_5X | 待核实 |
| `public.neu_qctag_inp_ep_cse` | NEU_QCTAG_INP_EP_CSE_5X | 待核实 |
| `public.neu_qctag_inp_pd` | NEU_QCTAG_INP_PD_5X | 待核实 |

## 待核实引用

未限定 schema 的候选标识符（可能包含 CTE、函数或语法片段）：无。

通过本地 MCP 查询实际数据源中的表、字段与约束；已有模型复用，实际 schema、系统及厂商版本需核实。未执行 SQL 或连接数据库。
