# 卫宁医院安全（不良）事件管理软件(V5.5)数据字典知识库

来源文件：`C:\Users\Administrator\Desktop\新版skill\hdw-etl-generator\input\业务系统数据字典\9、不良事件-V5.5.2603\卫宁医院安全（不良）事件管理软件(V5.5)_数据字典.docx`  
生成时间：`2026-06-14T00:10:49`

## 用途

该知识库来自卫宁医院安全（不良）事件管理软件 Word 数据字典，用于生成、校验和修复不良事件、医疗安全、护理不良事件、药品不良反应、输血不良反应、跌倒坠床、压疮、导管脱落、院感事件、信息安全、行政后勤、事件上报、审核、转发、跟踪、考核、预警和鱼骨图分析相关 HDW 抽取 SQL 时查证源系统表、字段、字段类型、主键、可空约束、备注和中文说明。

## 文件说明

- `adverse_event_db_metadata.tables.jsonl`：逐表知识库，一行一张表。
- `adverse_event_db_metadata.fields.jsonl`：逐字段知识库，一行一个字段，适合按表名、字段名和中文说明检索。
- `adverse_event_db_metadata.table_index.json`：按 `wn_aers.table_name` 建立的表级索引，包含字段列表。
- `adverse_event_db_metadata.column_index.json`：按字段名反查出现在哪些不良事件源系统表。
- `metadata.json`：来源、生成时间、表/字段规模、类型分布等元数据。

## 规模

- 表数量：158
- 字段数量：3297
- 有字段中文名的字段：3220
- 有备注的字段：116
- 有主键定义的表：144
- source schema：`wn_aers`

## 复用规则

1. 生成或修复不良事件/医疗安全/AERS 相关逻辑前，先查 `adverse_event_db_metadata.table_index.json` 和 `adverse_event_db_metadata.fields.jsonl`。
2. 不要仅凭英文字段名猜逻辑；必须结合表中文名、字段中文名、字段类型、主键、可空约束和备注。
3. 该知识库证明不良事件源系统侧字段含义；写可执行 HDW/ODS SQL 前，还必须结合 ODS schema manifest、ODS 字段知识库或实际数据库确认字段已落地。
4. 如果不良事件源系统有字段但 ODS/实际库未确认，报告“源系统字段存在，ODS 落地/可执行来源未确认”，不要直接臆造可执行 SQL。

## 字段数最多的表 Top 20

| 表 | 注释 | 字段数 | 主键 |
|---|---|---:|---|
| `wn_aers.AERS_EVENT` | 事件主表 | 370 | ID |
| `wn_aers.AERS_YWBL_HL_DDZC` | 跌倒事件 | 221 | EVENTID |
| `wn_aers.AERS_YWBL_HL_YLXSS` | 压力性损伤 | 187 | EVENTID |
| `wn_aers.AERS_YWBL_HL_GL` | 护理不良事件（管路事件） | 122 | EVENTID |
| `wn_aers.AERS_YWBLSJ_YG` | 院感 | 119 | EVENTID |
| `wn_aers.AERS_YWBL_HL_YC` | 护理不良事件（压疮事件） | 103 | EVENTID |
| `wn_aers.AERS_YWBLSJ_QX` | 器械不良反应 | 91 | EVENTID |
| `wn_aers.AERS_BLFY_SX` | 输血不良反应 | 77 | EVENTID |
| `wn_aers.AERS_YWBLSJ_QT` | 其他不良事件 | 61 | EVENTID |
| `wn_aers.AERS_BLFY_YP_GYCWJD` | 护理不良事件（给药阶段错误） | 60 | EVENTID |
| `wn_aers.AERS_YWBL_HL_YCBW` | 压疮部位组件快表 | 54 | ID |
| `wn_aers.AERS_BLFY_YP` | 药品不良反应 | 50 | EVENTID |
| `wn_aers.AERS_ZGDMK` | 职工代码库 | 49 | ID |
| `wn_aers.AERS_YWBLSJ_SX` | 医疗不良事件（输血不良事件） | 44 | EVENTID |
| `wn_aers.AERS_YWBLSJ_XZHQ` | 行政后勤 | 43 | EVENTID |
| `wn_aers.AERS_YWBL_HL_SJXGXPY` | 护理不良事件（失禁性皮炎事件） | 40 | EVENTID |
| `wn_aers.AERS_YWBL_HL_STS` | 护理不良事件（难免性压疮事件） | 38 | EVENTID |
| `wn_aers.AERS_EVENT_EMPLOYEE` | 职工信息组件块 | 38 | ID |
| `wn_aers.AERS_YWBL_HL_YWWS` | 护理不良事件（药物外渗事件） | 37 | EVENTID |
| `wn_aers.AERS_YWBL_YL_SS` | 医疗不良事件（手术事件） | 37 | EVENTID |
