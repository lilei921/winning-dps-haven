# dws_medtech_nm_report_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_medtech_nm_report_d` |
| 对象类型 | TABLE |
| 表注释 | 核医学影像报告明细 |
| 字段数 | 70 |
| 主键 | `ris_report_id`, `sys_soid`, `hosp_scope_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构SOID |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 4 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 5 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键 |
| 6 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 科室标识 |
| 7 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 科室编号 |
| 8 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 科室名称 |
| 9 | `ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 病区代理键 |
| 10 | `ward_id` | character varying | 64 | — | — | 否 | 否 | — | 病区标识 |
| 11 | `ward_no` | character varying | 64 | — | — | 否 | 否 | — | 病区编号 |
| 12 | `ward_name` | character varying | 64 | — | — | 否 | 否 | — | 病区名称 |
| 13 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 14 | `is_current` | numeric | — | 4 | 0 | 否 | 否 | — | 当前有效标志 |
| 15 | `is_del` | numeric | — | 19 | 0 | 否 | 否 | — | 删除标志 |
| 16 | `src_sys` | character varying | 64 | — | — | 否 | 否 | — | 来源系统 |
| 17 | `encounter_id` | character varying | 64 | — | — | 否 | 否 | — | 就诊标识 |
| 18 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 |
| 19 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 |
| 20 | `encounter_type_code` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型代码 |
| 21 | `encounter_type_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型编码 |
| 22 | `encounter_type_name` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型名称 |
| 23 | `ris_report_id` | character varying | 64 | — | — | 是 | 是 | — | 检查报告标识 |
| 24 | `publish_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 报告发布时间 |
| 25 | `exam_started_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 检查开始时间 |
| 26 | `exam_completed_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 检查完成时间 |
| 27 | `critical_value_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 危急值发现时间 |
| 28 | `exam_category_key` | numeric | — | 19 | 0 | 否 | 否 | — | 检查类别代理键 |
| 29 | `exam_category_code` | character varying | 64 | — | — | 否 | 否 | — | 检查类别代码 |
| 30 | `exam_category_no` | character varying | 64 | — | — | 否 | 否 | — | 检查类别编码 |
| 31 | `exam_category_name` | character varying | 64 | — | — | 否 | 否 | — | 检查类别名称 |
| 32 | `gender_key` | numeric | — | 19 | 0 | 否 | 否 | — | 性别代理键 |
| 33 | `gender_code` | character varying | 64 | — | — | 否 | 否 | — | 性别代码 |
| 34 | `gender_no` | character varying | 64 | — | — | 否 | 否 | — | 性别编码 |
| 35 | `gender_name` | character varying | 64 | — | — | 否 | 否 | — | 性别名称 |
| 36 | `doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医生代理键 |
| 37 | `doctor_id` | character varying | 64 | — | — | 否 | 否 | — | 医生标识 |
| 38 | `doctor_no` | character varying | 64 | — | — | 否 | 否 | — | 医生编号 |
| 39 | `doctor_name` | character varying | 64 | — | — | 否 | 否 | — | 医生名称 |
| 40 | `exam_body_site` | character varying | 64 | — | — | 否 | 否 | — | 检查部位 |
| 41 | `ct_flag` | numeric | — | 4 | 0 | 否 | 否 | — | CT检查标志 |
| 42 | `mri_flag` | numeric | — | 4 | 0 | 否 | 否 | — | MRI检查标志 |
| 43 | `xray_flag` | numeric | — | 4 | 0 | 否 | 否 | — | X线检查标志 |
| 44 | `rad_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 放射影像标志 |
| 45 | `mri_pros_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 前列腺MRI检查标志 |
| 46 | `mg_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 乳腺钼靶检查标志 |
| 47 | `artifact_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 不良伪影标志 |
| 48 | `emergency_order_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 急诊开单标志 |
| 49 | `emergency_complete_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 急诊2小时完成标志 |
| 50 | `writing_standard_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 报告书写规范标志 |
| 51 | `critical_value_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 报告存在危急值标志 |
| 52 | `cv_communicated_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 危急值10分钟通报完成标志 |
| 53 | `pi_rads_used_flag` | numeric | — | 4 | 0 | 否 | 否 | — | PI-RADS分类使用标志 |
| 54 | `bi_rads_used_flag` | numeric | — | 4 | 0 | 否 | 否 | — | BI-RADS分类使用标志 |
| 55 | `body_site_prostate_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 前列腺检查标志 |
| 56 | `body_site_breast_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 乳腺检查标志 |
| 57 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院soid |
| 58 | `nm_exam_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 核医学报告业务标志 |
| 59 | `fdg_petct_exam_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 18F-FDG PET/CT检查类型标志 |
| 60 | `petct_exam_flag` | numeric | — | 4 | 0 | 否 | 否 | — | PET/CT检查类型标志 |
| 61 | `spect_exam_flag` | numeric | — | 4 | 0 | 否 | 否 | — | SPECT检查类型标志 |
| 62 | `inp_visit_type_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 住院就诊类型标志 |
| 63 | `lymphoma_dx_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 淋巴瘤诊断标志 |
| 64 | `deauville_score_done_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 多维尔评分完成标志 |
| 65 | `petct_rpt_element_complete_flag` | numeric | — | 4 | 0 | 否 | 否 | — | PET/CT报告要素完整标志 |
| 66 | `hosp_first_same_exam_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 本院首次同类检查标志 |
| 67 | `path_result_for_exam_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 有病理结果标志 |
| 68 | `exam_rpt_path_concord_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 检查报告与病理符合标志 |
| 69 | `spect_img_qc_qualified_flag` | numeric | — | 4 | 0 | 否 | 否 | — | SPECT图像质量合格标志 |
| 70 | `petct_img_qc_qualified_flag` | numeric | — | 4 | 0 | 否 | 否 | — | PET/CT图像质量合格标志 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；70 列，主键 ris_report_id, sys_soid, hosp_scope_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
