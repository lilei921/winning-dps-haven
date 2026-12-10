# dws_inp_record_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_inp_record_d` |
| 对象类型 | TABLE |
| 表注释 | 住院就诊事实记录表（医院管理新增口径扩充） |
| 字段数 | 75 |
| 主键 | `sys_soid`, `encounter_id`, `hosp_scope_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构SOID；ODR information_schema 已存在字段 |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID；ODR information_schema 已存在字段 |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键；ODR information_schema 已存在字段 |
| 4 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码；ODR information_schema 已存在字段 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID；ODR information_schema 已存在字段 |
| 6 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳；ODR information_schema 已存在字段 |
| 7 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源；ODR information_schema 已存在字段 |
| 8 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志；ODR information_schema 已存在字段 |
| 9 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间；ODR information_schema 已存在字段 |
| 10 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间；ODR information_schema 已存在字段 |
| 11 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间；ODR information_schema 已存在字段 |
| 12 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识；ODR information_schema 已存在字段 |
| 13 | `encounter_id` | character varying | 64 | — | — | 是 | 是 | — | 就诊标识；ODR information_schema 已存在字段 |
| 14 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键；ODR information_schema 已存在字段 |
| 15 | `encounter_type_id` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型标识；ODR information_schema 已存在字段 |
| 16 | `encounter_type_code` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型代码；ODR information_schema 已存在字段 |
| 17 | `encounter_type_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型编码；ODR information_schema 已存在字段 |
| 18 | `encounter_type_name` | character varying | 128 | — | — | 否 | 否 | — | 就诊类型名称；ODR information_schema 已存在字段 |
| 19 | `admission_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 入院时间；ODR information_schema 已存在字段 |
| 20 | `first_order_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 首次检查/治疗医嘱时间；ODR information_schema 已存在字段 |
| 21 | `first_transfer_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 首次转科时间；ODR information_schema 已存在字段 |
| 22 | `discharge_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 出院时间；ODR information_schema 已存在字段 |
| 23 | `death_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 死亡时间；ODR information_schema 已存在字段 |
| 24 | `medical_record_upload_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 病案上传时间；ODR information_schema 已存在字段 |
| 25 | `hqms_feedback_time` | timestamp without time zone | — | — | — | 否 | 否 | — | HQMS反馈时间；ODR information_schema 已存在字段 |
| 26 | `total_cost` | numeric | — | 18 | 2 | 否 | 否 | — | 住院总费用；ODR information_schema 已存在字段 |
| 27 | `nursing_level_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院护理级别代理键；ODR information_schema 已存在字段 |
| 28 | `nursing_level_code` | character varying | 64 | — | — | 否 | 否 | — | 出院护理级别代码；ODR information_schema 已存在字段 |
| 29 | `medical_record_no` | character varying | 64 | — | — | 否 | 否 | — | 病案号；ODR information_schema 已存在字段 |
| 30 | `hqms_upload_status` | character varying | 64 | — | — | 否 | 否 | — | HQMS上传状态；ODR information_schema 已存在字段 |
| 31 | `surgery_lv4_complication_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 四级手术并发症发生标志；ODR information_schema 已存在字段 |
| 32 | `surgery_lv4_patient_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 四级手术患者标志；ODR information_schema 已存在字段 |
| 33 | `surgery_lv3_complication_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 三级手术并发症发生标志；ODR information_schema 已存在字段 |
| 34 | `surgery_lv3_patient_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 三级手术患者标志；ODR information_schema 已存在字段 |
| 35 | `transfer_within_48h_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 入院48小时内转科标志；ODR information_schema 已存在字段 |
| 36 | `icu_transfer_flag` | numeric | — | 4 | 0 | 否 | 否 | — | ICU转科标志；ODR information_schema 已存在字段 |
| 37 | `order_within_8h_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 入院8小时内开具医嘱标志；ODR information_schema 已存在字段 |
| 38 | `senior_round_record_norm_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 上级医师查房记录规范完整标志；ODR information_schema 已存在字段 |
| 39 | `unplanned_surgery_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 非计划手术标志；ODR information_schema 已存在字段 |
| 40 | `surgery_patient_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术患者标志；ODR information_schema 已存在字段 |
| 41 | `discharge_nursing_lv1_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 出院时护理级别为特级或一级标志；ODR information_schema 已存在字段 |
| 42 | `unplanned_readmit_reop_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 非计划再次住院或手术标志；ODR information_schema 已存在字段 |
| 43 | `difficult_case_discussion_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 完成疑难病例讨论标志；ODR information_schema 已存在字段 |
| 44 | `discussion_conclusion_record_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 讨论结论记入病历标志；ODR information_schema 已存在字段 |
| 45 | `high_cost_patient_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 高额异常费用患者标志；ODR information_schema 已存在字段 |
| 46 | `death_discussion_5d_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 死亡病例5日内完成讨论标志；ODR information_schema 已存在字段 |
| 47 | `medical_admin_death_discussion_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 医务部门组织死亡讨论标志；ODR information_schema 已存在字段 |
| 48 | `medical_dispute_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 发生医疗纠纷标志；ODR information_schema 已存在字段 |
| 49 | `dept_director_chair_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 科主任主持死亡讨论标志；ODR information_schema 已存在字段 |
| 50 | `hqms_death_record_required_flag` | numeric | — | 4 | 0 | 否 | 否 | — | HQMS应上传死亡病案标志；ODR information_schema 已存在字段 |
| 51 | `death_record_uploaded_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 死亡患者病案已上传标志；ODR information_schema 已存在字段 |
| 52 | `surgical_complication_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术并发症标志；ODR information_schema 已存在字段 |
| 53 | `intraop_transfusion_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术中输血标志；ODR information_schema 已存在字段 |
| 54 | `autologous_blood_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 自体血回输标志；ODR information_schema 已存在字段 |
| 55 | `death_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 住院总死亡标志；ODR information_schema 已存在字段 |
| 56 | `first_order_at` | timestamp without time zone | — | — | — | 否 | 否 | — | FIRST_ORDER_TIME；ODR information_schema 已存在字段 |
| 57 | `first_transfer_at` | timestamp without time zone | — | — | — | 否 | 否 | — | FIRST_TRANSFER_TIME；ODR information_schema 已存在字段 |
| 58 | `hqms_feedback_at` | timestamp without time zone | — | — | — | 否 | 否 | — | HQMS_FEEDBACK_TIME；ODR information_schema 已存在字段 |
| 59 | `medical_record_upload_at` | timestamp without time zone | — | — | — | 否 | 否 | — | MEDICAL_RECORD_UPLOAD_TIME；ODR information_schema 已存在字段 |
| 60 | `neo_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 新生儿标志；ODR information_schema 已存在字段 |
| 61 | `readmit31d_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 出院后0-31天非预期再住院标志；ODR information_schema 已存在字段 |
| 62 | `airt_surgery_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 人工智能辅助治疗标志；ODR information_schema 已存在字段 |
| 63 | `auto_discharge_irreversible_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 不可逆疾病自动出院标志；ODR information_schema 已存在字段 |
| 64 | `inp_day_count` | numeric | — | 19 | 4 | 否 | 否 | — | 住院日数/出院占床日；ODR information_schema 已存在字段 |
| 65 | `intraop_postop_death_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术中及术后死亡标志；ODR information_schema 已存在字段 |
| 66 | `unplanned_reop48h_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术后48h非预期再手术标志；ODR information_schema 已存在字段 |
| 67 | `unplanned_reop31d_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术后31天非预期再手术标志；ODR information_schema 已存在字段 |
| 68 | `transfusion_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 接受输血出院标志；ODR information_schema 已存在字段 |
| 69 | `unplanned_reop_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 非计划重返手术室再次手术标志；1:是(同次住院术后计划外重返手术室再次手术，含48h内),0:否 |
| 70 | `sur_d0_death_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术当日0点前死亡标志；1:是(死亡时间在手术当日截止0点前),0:否 |
| 71 | `post24h_death_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术后24小时内死亡标志；1:是(死亡时间距末次手术结束<=24小时),0:否 |
| 72 | `post48h_death_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术后48小时内死亡标志；1:是(死亡时间距末次手术结束<=48小时),0:否 |
| 73 | `elective_surgery_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 择期手术标志；1:是(实施择期手术或择期介入治疗),0:否 |
| 74 | `low_risk_disease_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 低风险病种标志；1:是(主要诊断命中天津115个低风险病种目录),0:否 |
| 75 | `clinical_pathway_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 临床路径管理标志；1:是(纳入临床路径管理的出院病例),0:否 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；75 列，主键 sys_soid, encounter_id, hosp_scope_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
