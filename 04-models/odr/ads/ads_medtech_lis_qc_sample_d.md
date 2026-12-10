# ads_medtech_lis_qc_sample_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_medtech_lis_qc_sample_d` |
| 对象类型 | TABLE |
| 表注释 | ads_医技(medtech)_检验标本质量报告 |
| 字段数 | 65 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间代理键 |
| 2 | `sample_qc_id` | character varying | 256 | — | — | 否 | 否 | — | 检验标本质量标识 |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 4 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构 |
| 5 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 6 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统来源 |
| 7 | `hosp_scope_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院机构soid |
| 8 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 抽取时间 |
| 9 | `is_del` | integer | — | 32 | 0 | 否 | 否 | — | 逻辑删除0:否1:是 |
| 10 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 11 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 修改时间 |
| 12 | `medtech_rpt_id` | character varying | 64 | — | — | 否 | 否 | — | 医技报告标识 |
| 13 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 |
| 14 | `encounter_id` | character varying | 128 | — | — | 否 | 否 | — | 就诊标识 |
| 15 | `gender_key` | numeric | — | 19 | 0 | 否 | 否 | — | 性别代理健 |
| 16 | `age` | numeric | — | 4 | 0 | 否 | 否 | — | 年龄 |
| 17 | `age_unit` | character varying | 12 | — | — | 否 | 否 | — | 年龄单位，如：天、月、岁 |
| 18 | `mrn` | character varying | 64 | — | — | 否 | 否 | — | 门诊/住院病历号 |
| 19 | `baby_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 婴儿标志0-非婴儿1-婴儿 |
| 20 | `barcode` | character varying | 64 | — | — | 否 | 否 | — | 条形码 |
| 21 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 |
| 22 | `req_ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 申请病区代理键 |
| 23 | `req_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 申请科室代理键 |
| 24 | `req_doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 申请医生代理键 |
| 25 | `bind_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 绑定时间 |
| 26 | `sampled_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 采样时间 |
| 27 | `nurse_confirm_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 护士派发日期 |
| 28 | `attendant_sign_date` | timestamp without time zone | — | — | — | 否 | 否 | — | 护工签收日期 |
| 29 | `attendant_confirm_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 护工确认时间 |
| 30 | `sign_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 签收时间 |
| 31 | `split_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 条码拆解时间 |
| 32 | `group_barcode_count` | numeric | — | 19 | 0 | 否 | 否 | — | 一组条码中条码数量 |
| 33 | `urgent_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 加急标志 |
| 34 | `ref_inst_code` | character varying | 64 | — | — | 否 | 否 | — | 送检机构代码 |
| 35 | `test_inst_code` | character varying | 64 | — | — | 否 | 否 | — | 检验机构代码 |
| 36 | `barcode_group_key` | numeric | — | 19 | 0 | 否 | 否 | — | 条码分组代理键 |
| 37 | `infect_disease_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 传染病标志 |
| 38 | `multi_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 混采总条码标志 |
| 39 | `exec_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 执行时间 |
| 40 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 执行科室代理键 |
| 41 | `inst_group_key` | numeric | — | 19 | 0 | 否 | 否 | — | 仪器工作组代理键 |
| 42 | `qt_work_group_id` | character varying | 64 | — | — | 否 | 否 | — | 质量指标专业组标识 |
| 43 | `qt_work_group_no` | character varying | 64 | — | — | 否 | 否 | — | 质量指标专业组编码 |
| 44 | `qt_work_group_name` | character varying | 128 | — | — | 否 | 否 | — | 质量指标专业组名称 |
| 45 | `qt_pat_type_no` | character varying | 64 | — | — | 否 | 否 | — | 质量指标病人类型编码 |
| 46 | `qt_pat_type_name` | character varying | 128 | — | — | 否 | 否 | — | 质量指标病人类型名称 |
| 47 | `qt_sample_status` | character varying | 16 | — | — | 否 | 否 | — | 状态 |
| 48 | `unqual_spc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 不合格标本标志 |
| 49 | `operated_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 操作时间 |
| 50 | `unqual_spc_group_key` | numeric | — | 19 | 0 | 否 | 否 | — | 不合格标本工作组代理键 |
| 51 | `speci_type_error_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 标本类型错误标志 |
| 52 | `container_error_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 采集容器错误标志 |
| 53 | `volumn_error_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 采集量错误标志 |
| 54 | `hemoculture_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 血培养标志 |
| 55 | `hemoculture_fail_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 血培养污染标志 |
| 56 | `anticoagulant_fail_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 抗凝标本凝集标志 |
| 57 | `anticoagulant_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 需抗凝标本标志 |
| 58 | `unbind_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 取消绑定标志 |
| 59 | `lab_dept_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 检验科标志 |
| 60 | `lis_qctag_sample_id` | character varying | 64 | — | — | 否 | 否 | — | 检验报告标本管理标签ID |
| 61 | `specimen_error_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 采血相关差错标志 |
| 62 | `iv_collection_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 静脉采血标志 |
| 63 | `encounter_type_code` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型代码 |
| 65 | `reject_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 标本拒收标志 |
| 66 | `pre_tat_min` | numeric | — | 19 | 4 | 否 | 否 | — | 检验前周转时长分钟数；由 SIGN_AT - SAMPLED_AT 计算 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；65 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
