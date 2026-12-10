# ads_medtech_lis_qc_report_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_medtech_lis_qc_report_d` |
| 对象类型 | TABLE |
| 表注释 | ads_医技(medtech)_检验报告质量 |
| 字段数 | 83 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间代理键 |
| 2 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 3 | `rpt_qc_id` | character varying | 256 | — | — | 否 | 否 | — | 检验报告质量标识 |
| 4 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 5 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 6 | `medtech_rpt_id` | character varying | 64 | — | — | 否 | 否 | — | 医技报告标识 |
| 7 | `medtech_rpt_title` | character varying | 128 | — | — | 否 | 否 | — | 医技报告标题 |
| 8 | `medtech_rpt_type_key` | numeric | — | 4 | 0 | 否 | 否 | — | 医技报告类别代理健 |
| 9 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 |
| 10 | `encounter_id` | character varying | 128 | — | — | 否 | 否 | — | 就诊标识 |
| 11 | `encounter_type_key` | numeric | — | 4 | 0 | 否 | 否 | — | 就诊类型代理健 |
| 12 | `enc_reg_seq_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊登记流水号 |
| 13 | `gender_key` | numeric | — | 4 | 0 | 否 | 否 | — | 性别代理健 |
| 14 | `age` | numeric | — | 4 | 0 | 否 | 否 | — | 年龄 |
| 15 | `age_unit` | character varying | 12 | — | — | 否 | 否 | — | 年龄单位，如：天、月、岁 |
| 16 | `mrn` | character varying | 64 | — | — | 否 | 否 | — | 门诊/住院病历号 |
| 17 | `baby_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 婴儿标志0-非婴儿1-婴儿 |
| 18 | `req_ward_key` | numeric | — | 4 | 0 | 否 | 否 | — | 申请病区代理键 |
| 19 | `req_dept_key` | numeric | — | 4 | 0 | 否 | 否 | — | 申请科室代理键 |
| 20 | `req_doctor_key` | numeric | — | 4 | 0 | 否 | 否 | — | 申请医生代理键 |
| 21 | `req_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 申请时间 |
| 22 | `specimen_key` | numeric | — | 4 | 0 | 否 | 否 | — | 标本类别代理键 |
| 23 | `specimen_type_key` | numeric | — | 4 | 0 | 否 | 否 | — | 标本大类代理键 |
| 24 | `sampled_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 采样时间 |
| 25 | `submitted_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 送检时间 |
| 26 | `sign_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 签收时间 |
| 27 | `attendant_sign_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 护工签收时间格式：yyyy-MM-ddHH:mm:ss |
| 28 | `group_sign_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 小组签收格式：yyyy-MM-ddHH:mm:ss |
| 29 | `group_sec_sign_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 小组二级签收时间格式：yyyy-MM-ddHH:mm:ss |
| 30 | `reg_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 登记时间/检验开始时间 |
| 31 | `inst_key` | numeric | — | 4 | 0 | 否 | 否 | — | 仪器代理健 |
| 32 | `inspection_by_key` | numeric | — | 4 | 0 | 否 | 否 | — | 检验/检查医生代理键 |
| 33 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 执行科室代理键 |
| 34 | `inspection_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 检验/检查时间 |
| 35 | `check_operator_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 核对日期时间 |
| 36 | `evaluation_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 评价时间 |
| 37 | `in_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 入库时间 |
| 38 | `pre_verify_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 初审时间格式：yyyy-MM-ddHH:mm:ss |
| 39 | `verify_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 终审时间格式：yyyy-MM-ddHH:mm:ss一般与报告时间一致，存在多次审核可能不更新报告时间，但审核时间需记录 |
| 40 | `first_pub_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 首次发布时间 |
| 41 | `publish_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 发布时间 |
| 42 | `recovery_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 回收时间 |
| 43 | `report_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 报告时间 |
| 44 | `charge_amount` | numeric | — | 9 | 2 | 否 | 否 | — | 收费金额费用操作时需更新 |
| 45 | `inst_group_key` | numeric | — | 4 | 0 | 否 | 否 | — | 仪器工作组代理键 |
| 46 | `test_cat_key` | numeric | — | 4 | 0 | 否 | 否 | — | 检验分类代理键 |
| 47 | `auto_verify_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 当前报告是否时自动审核通过0-当前报告非自动审核通过报告1-当前报告为自动审核通过报告 |
| 48 | `abnormal_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 异常标志 |
| 49 | `critical_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 危急标志 |
| 50 | `incorrect_rpt_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 报告不正确标志 |
| 51 | `correct_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 报告正确标志 |
| 52 | `critical_need_circulate_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 危急值需要通报标志 |
| 53 | `critical_circulate_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 危急值通报标志 |
| 54 | `cv_report_ontime_item_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 危急值通报及时标志 |
| 55 | `cbc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 血常规检验标志 |
| 56 | `abg_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 动脉血气分析标志 |
| 57 | `e_exam_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 病原学送检标志 |
| 58 | `submi_t_rpt_45m_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 45分钟内报告发布标志(送检-报告) |
| 59 | `recovery_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 回收标志 |
| 60 | `blood_culture_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 血培养标志 |
| 61 | `urgent_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 加急标志 |
| 62 | `biohazard_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 传染病标志0-正常1-传染病报告 |
| 63 | `lab_dept_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 检验科标志 |
| 64 | `statistic_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 统计标志 |
| 65 | `qt_pat_type_no` | character varying | 64 | — | — | 否 | 否 | — | 质量指标病人类型编码 |
| 66 | `qt_pat_type_name` | character varying | 128 | — | — | 否 | 否 | — | 质量指标病人类型名称 |
| 67 | `sys_data_source` | character varying | 32 | — | — | 否 | 否 | — | 多机构-系统来源 |
| 68 | `hosp_scope_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院机构soid |
| 69 | `test_inst_code` | character varying | 64 | — | — | 否 | 否 | — | 检验机构代码 |
| 70 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 71 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建日期时间 |
| 72 | `is_del` | integer | — | 32 | 0 | 否 | 否 | — | 逻辑删除0:否1:是 |
| 73 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改日期时间 |
| 74 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间戳 |
| 75 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统SOID |
| 76 | `lis_qctag_rpt_id` | character varying | 64 | — | — | 否 | 否 | — | 检验报告质量管理标签ID |
| 77 | `pre_tat_min` | numeric | — | 19 | 4 | 否 | 否 | — | — |
| 78 | `inlab_tat_min` | numeric | — | 19 | 4 | 否 | 否 | — | — |
| 79 | `critical_circulate_ontime_qty` | numeric | — | 19 | 0 | 否 | 否 | — | HSI08080054 通报时间符合规定的检验危急值数（报告去重） |
| 80 | `critical_circulate_qty` | numeric | — | 19 | 0 | 否 | 否 | — | HSI08080052 已通报的检验危急值数（报告去重） |
| 81 | `incorrect_rpt_qty` | numeric | — | 19 | 0 | 否 | 否 | — | HSI08080051 不正确的检验报告数（报告去重） |
| 82 | `medtech_rpt_qty` | numeric | — | 19 | 0 | 否 | 否 | — | HSI03031576 检验报告数（报告去重） |
| 83 | `critical_rpt_qty` | numeric | — | 19 | 0 | 否 | 否 | — | HSI08080053 检验危急值上报数（报告去重） |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；83 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
