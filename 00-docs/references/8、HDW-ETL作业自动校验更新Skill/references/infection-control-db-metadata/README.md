# 卫宁健康院感管理软件V3.0数据字典知识库

来源文件：`C:\Users\Administrator\Desktop\卫宁健康_院感管理软件V3.0_数据字典.docx`  
生成时间：`2026-06-13T23:42:43`

## 用途

该知识库来自卫宁健康院感管理软件V3.0 Word 数据字典，用于生成、校验和修复院感、医院感染监测、环境卫生监测、手卫生、抗菌药物、微生物、多重耐药菌、住院患者感染风险、疑似病例预警、上报记录等相关 HDW 抽取 SQL 时查证源系统表、字段、字段类型、主键、可空约束、备注和中文说明。

## 文件说明

- `infection_control_db_metadata.tables.jsonl`：逐表知识库，一行一张表。
- `infection_control_db_metadata.fields.jsonl`：逐字段知识库，一行一个字段，适合按表名、字段名和中文说明检索。
- `infection_control_db_metadata.table_index.json`：按 `wn_infection_control.table_name` 建立的表级索引，包含字段列表。
- `infection_control_db_metadata.column_index.json`：按字段名反查出现在哪些院感源系统表。
- `metadata.json`：来源、生成时间、表/字段规模、类型分布等元数据。

## 规模

- 表数量：172
- 字段数量：2291
- 有字段中文名的字段：2188
- 有备注的字段：0
- source schema：`wn_infection_control`

## 复用规则

1. 生成或修复院感相关逻辑前，先查 `infection_control_db_metadata.table_index.json` 和 `infection_control_db_metadata.fields.jsonl`。
2. 不要仅凭英文字段名猜测逻辑；必须结合表中文名、字段中文名、字段类型、主键、可空约束和备注。
3. 该知识库证明院感源系统侧字段含义；写可执行 HDW/ODS SQL 前，还必须结合 ODS schema manifest、ODS 字段知识库或实际数据库确认字段已落地。
4. 如果院感源系统有字段但 ODS/实际库未确认，报告“源系统字段存在，ODS 落地/可执行来源未确认”，不要直接臆造可执行 SQL。

## 字段数最多的表 Top 20

| 表 | 注释 | 字段数 | 主键 |
|---|---|---:|---|
| `wn_infection_control.INPAT_MICROBIAL_RESULT` | 住院微生物结果主表 | 60 | ID |
| `wn_infection_control.INPAT_MICROBIAL_RESULT_DETAIL` | 住院微生物结果明细表 | 59 | ID |
| `wn_infection_control.EHM_REGION_TASK` | 监测计划任务库 | 50 |  |
| `wn_infection_control.INPAT_ATTENTION_INFO` | 院感关注患者信息表 | 48 | ID |
| `wn_infection_control.EHM_REGION_TASK_DETAILED` | 监测计划任务库明细表 | 44 |  |
| `wn_infection_control.INPAT_OPERATION_INFO_FINAL` | 住院患者最终手术信息表 | 44 | ID |
| `wn_infection_control.REPORT_EXPOSED_TRACK_RECORD` | 职业暴露跟踪提醒记录表 | 44 | ID |
| `wn_infection_control.SYS_DICT_TYPE` | 常用字典类型表 | 35 | ID |
| `wn_infection_control.INPAT_TRANSFER_BED_INFO` | 住院患者转床信息表 | 34 | ID |
| `wn_infection_control.OUTBREAK_STATISTICS_DEPT_INFO` | 爆发预警各项目分析信息表（按科室规则） | 34 | ID |
| `wn_infection_control.EHM_REGION_TASK_REPORT` | 任务报告不合格报告上传记录表 | 33 |  |
| `wn_infection_control.INPAT_SUSPECTED_RESULT_RECORD_MODIFY` | 疑似诊断预警变更表 | 33 | ID |
| `wn_infection_control.REPORT_FOLDER` |  | 33 | ID |
| `wn_infection_control.INPAT_ORDER` | 住院患者医嘱信息表 | 32 | ID |
| `wn_infection_control.INPAT_RESIS_MCHAN` | 住院多重耐药菌结果表 | 31 | ID |
| `wn_infection_control.INPAT_DRUG_SENS_RESULT` | 住院药敏试验结果表 | 30 | ID |
| `wn_infection_control.SYS_MENU_AUTH_RECORD` | 系统菜单使用授权记录表 | 30 | ID |
| `wn_infection_control.INPAT_MEDICAL_INFO` | 住院患者病历信息表 | 28 | ID |
| `wn_infection_control.PCS_DEPT_RESULT` | 科室督导结果表 | 28 | ID |
| `wn_infection_control.HIMIS_WINEX_DICT_MAPPED` | 院感与60字典类型对应表 | 27 | ID |
