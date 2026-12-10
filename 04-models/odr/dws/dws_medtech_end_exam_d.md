# dws_medtech_end_exam_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_medtech_end_exam_d` |
| 对象类型 | TABLE |
| 表注释 | dws_医技(medtech)_消化内镜检查执行 |
| 字段数 | 73 |
| 主键 | `hosp_scope_soid`, `sys_soid`, `exam_id` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构SOID 主键组成部分 |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID 主键组成部分 |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 关联维度：dim_hospital |
| 4 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院soid |
| 6 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 7 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 8 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志 1:是,0:否 |
| 9 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 10 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |
| 11 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 12 | `exam_id` | character varying | 64 | — | — | 是 | 是 | — | 内镜检查标识 业务主键 |
| 13 | `encounter_id` | character varying | 64 | — | — | 否 | 否 | — | 就诊标识 关联DWS_INP_ENCOUNTER_D |
| 14 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 |
| 15 | `full_name` | character varying | 128 | — | — | 否 | 否 | — | 患者姓名 |
| 16 | `mrn` | character varying | 64 | — | — | 否 | 否 | — | 病历号 |
| 17 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 关联维度：dim_encounter_type |
| 18 | `encounter_type_code` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型代码 |
| 19 | `encounter_type_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型编码 |
| 20 | `encounter_type_name` | character varying | 128 | — | — | 否 | 否 | — | 就诊类型名称 |
| 21 | `exam_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 检查类型代理键 关联维度：dim_exam_type |
| 22 | `exam_type_id` | character varying | 64 | — | — | 否 | 否 | — | 检查类型标识 |
| 23 | `exam_type_no` | character varying | 64 | — | — | 否 | 否 | — | 检查类型编码 |
| 24 | `exam_type_name` | character varying | 128 | — | — | 否 | 否 | — | 检查类型名称 |
| 25 | `exec_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 执行科室代理键 关联维度：dim_dept |
| 26 | `exec_dept_id` | character varying | 64 | — | — | 否 | 否 | — | 执行科室标识 |
| 27 | `exec_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 执行科室编码 |
| 28 | `exec_dept_name` | character varying | 128 | — | — | 否 | 否 | — | 执行科室名称 |
| 29 | `req_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 开单科室代理键 关联维度：dim_dept |
| 30 | `req_dept_id` | character varying | 64 | — | — | 否 | 否 | — | 开单科室标识 |
| 31 | `req_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 开单科室编码 |
| 32 | `req_dept_name` | character varying | 128 | — | — | 否 | 否 | — | 开单科室名称 |
| 33 | `rpt_doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 报告医生代理键 关联维度：dim_doctor |
| 34 | `rpt_doctor_id` | character varying | 64 | — | — | 否 | 否 | — | 报告医生标识 |
| 35 | `rpt_doctor_no` | character varying | 64 | — | — | 否 | 否 | — | 报告医生编码 |
| 36 | `rpt_doctor_name` | character varying | 128 | — | — | 否 | 否 | — | 报告医生名称 |
| 37 | `req_doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 申请医生代理键 关联维度：dim_doctor |
| 38 | `req_doctor_id` | character varying | 64 | — | — | 否 | 否 | — | 申请医生标识 |
| 39 | `req_doctor_no` | character varying | 64 | — | — | 否 | 否 | — | 申请医生编码 |
| 40 | `req_doctor_name` | character varying | 128 | — | — | 否 | 否 | — | 申请医生名称 |
| 41 | `exam_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 检查时间 主要统计时间 |
| 42 | `diagnosis_code` | character varying | 64 | — | — | 否 | 否 | — | 诊断代码 ICD编码 |
| 43 | `diagnosis_no` | character varying | 64 | — | — | 否 | 否 | — | 诊断编号 |
| 44 | `diagnosis_name` | character varying | 128 | — | — | 否 | 否 | — | 诊断名称 |
| 45 | `endotech_level_key` | numeric | — | 19 | 0 | 否 | 否 | — | 内镜技术等级代理键 关联维度：dim_endo_tech_level |
| 46 | `endotech_level_no` | character varying | 64 | — | — | 否 | 否 | — | 内镜技术等级编码 |
| 47 | `endotech_level_name` | character varying | 128 | — | — | 否 | 否 | — | 内镜技术等级名称 |
| 48 | `withdrawal_time` | numeric | — | 10 | 2 | 否 | 否 | — | 退镜检查时间 单位:分钟 |
| 49 | `boston_score` | numeric | — | 19 | 0 | 否 | 否 | — | 波士顿量表评分 |
| 50 | `ugi_exam_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 上消化道内镜检查标志 1:是,0:否 |
| 51 | `colo_exam_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 结肠镜检查标志 1:是,0:否 |
| 52 | `eus_exam_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 超声内镜检查标志 1:是,0:否 |
| 53 | `mcce_exam_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 磁控胶囊胃镜检查标志 1:是,0:否 |
| 54 | `endo_center_dept_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 消化内镜中心科室标志 1:是,0:否 |
| 55 | `endo_tech_l4_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 四级内镜技术标志 1:是,0:否 |
| 56 | `endo_tech_l3_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 三级内镜技术标志 1:是,0:否 |
| 57 | `esophageal_ca_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 发现食管癌标志 1:是,0:否 |
| 58 | `gastric_ca_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 发现胃癌标志 1:是,0:否 |
| 59 | `colorectal_ca_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 发现结直肠癌标志 1:是,0:否 |
| 60 | `ugi_exam_complete_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 上消化道内镜检查完整标志 1:是,0:否 |
| 61 | `bowel_prep_good_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 肠道准备优良标志 1:是,0:否 |
| 62 | `cecum_intubation_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 盲肠插镜成功标志 1:是,0:否 |
| 63 | `withdrawal_ge6min_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 退镜检查时间≥6分钟标志 1:是,0:否 |
| 64 | `eus_exam_complete_flag` | numeric | — | 4 | 0 | 否 | 否 | — | EUS检查完整标志 1:是,0:否 |
| 65 | `mcce_exam_complete_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 磁控胶囊胃镜检查完整标志 1:是,0:否 |
| 66 | `early_esophageal_ca_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 早期食管癌标志 1:是,0:否 |
| 67 | `early_gastric_ca_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 早期胃癌标志 1:是,0:否 |
| 68 | `colorectal_adenoma_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 结直肠腺瘤检出标志 1:是,0:否 |
| 69 | `early_colorectal_ca_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 早期结直肠癌标志 1:是,0:否 |
| 70 | `severe_complication_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 消化内镜相关严重并发症标志 1:是,0:否 |
| 71 | `exam_finish_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 检查完成时间；指标统计时间：检查完成时间；与清单事件时间字段 exam_finish_time 对应；无单独 STAT_DATE |
| 72 | `gie_exam_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 胃肠镜检查标志；1:是,0:否；DICT物化：DICT_EXAM_ITEM.内镜类型 ∈ {胃镜,肠镜} |
| 73 | `painless_anes_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 无痛麻醉标志；1:是,0:否；TAG物化：内镜检查在麻醉/镇静下完成 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；73 列，主键 hosp_scope_soid, sys_soid, exam_id。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
