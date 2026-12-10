# dws_bld_sample_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_bld_sample_d` |
| 对象类型 | TABLE |
| 表注释 | dws_输血(bld)_临床用血标本 |
| 字段数 | 94 |
| 主键 | `hosp_scope_soid`, `bld_qctag_sample_id`, `sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `bld_qctag_sample_id` | character varying | 64 | — | — | 是 | 是 | — | 标本管理质控标识，主键1 |
| 2 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 3 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构 |
| 4 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 5 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统来源，主键3 |
| 6 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院机构soid，主键2 |
| 7 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 抽取时间 |
| 8 | `is_del` | integer | — | 32 | 0 | 否 | 否 | — | 逻辑删除 |
| 9 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 10 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 修改时间 |
| 11 | `his_req_no` | character varying | 64 | — | — | 否 | 否 | — | HIS申请单号 |
| 12 | `medtech_rpt_id` | character varying | 64 | — | — | 否 | 否 | — | 医技报告标识 |
| 13 | `publish_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 发布时间 |
| 14 | `source_barcode` | character varying | 64 | — | — | 否 | 否 | — | 条码拆解源条码 |
| 15 | `barcode` | character varying | 64 | — | — | 否 | 否 | — | 条形码 |
| 16 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 |
| 17 | `encounter_id` | character varying | 64 | — | — | 否 | 否 | — | 就诊登记流水号 |
| 18 | `mrn` | character varying | 64 | — | — | 否 | 否 | — | 门诊/住院病历号 |
| 19 | `full_name` | character varying | 64 | — | — | 否 | 否 | — | 姓名 |
| 20 | `birth_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 出生日期 |
| 21 | `age` | numeric | — | 4 | 0 | 否 | 否 | — | 年龄 |
| 22 | `age_unit` | character varying | 16 | — | — | 否 | 否 | — | 年龄单位 |
| 23 | `gender_key` | numeric | — | 19 | 0 | 否 | 否 | — | 性别代理键 |
| 24 | `gender_code` | character varying | 16 | — | — | 否 | 否 | — | 性别代码 |
| 25 | `gender_no` | character varying | 64 | — | — | 否 | 否 | — | 性别编码 |
| 26 | `gender_name` | character varying | 64 | — | — | 否 | 否 | — | 性别名称 |
| 27 | `idcard_type_code` | character varying | 64 | — | — | 否 | 否 | — | 就诊证件类别代码 |
| 28 | `idcard_type_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊证件类别编码 |
| 29 | `idcard_type_name` | character varying | 64 | — | — | 否 | 否 | — | 就诊证件类别名称 |
| 30 | `idcard_no` | character varying | 64 | — | — | 否 | 否 | — | 证件号 |
| 31 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 |
| 32 | `encounter_type_code` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型代码 |
| 33 | `encounter_type_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型编码 |
| 34 | `encounter_type_name` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型名称 |
| 35 | `req_ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 申请病区代理键 |
| 36 | `req_ward_id` | character varying | 64 | — | — | 否 | 否 | — | 申请病区标识 |
| 37 | `req_ward_no` | character varying | 64 | — | — | 否 | 否 | — | 申请病区编码 |
| 38 | `req_ward_name` | character varying | 128 | — | — | 否 | 否 | — | 申请病区名称 |
| 39 | `bed_no` | character varying | 64 | — | — | 否 | 否 | — | 床位号 |
| 40 | `newborn_no` | character varying | 64 | — | — | 否 | 否 | — | 婴儿序号 |
| 41 | `req_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 申请科室代理键 |
| 42 | `req_dept_id` | character varying | 64 | — | — | 否 | 否 | — | 申请科室标识 |
| 43 | `req_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 申请科室编码 |
| 44 | `req_dept_name` | character varying | 128 | — | — | 否 | 否 | — | 申请科室名称 |
| 45 | `req_doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 申请医生代理键 |
| 46 | `req_doctor_by` | character varying | 64 | — | — | 否 | 否 | — | 申请医生标识 |
| 47 | `req_doctor_by_no` | character varying | 64 | — | — | 否 | 否 | — | 申请医生编码 |
| 48 | `req_doctor_by_name` | character varying | 128 | — | — | 否 | 否 | — | 申请医生名称 |
| 49 | `specimen_key` | numeric | — | 19 | 0 | 否 | 否 | — | 标本种类代理键 |
| 50 | `specimen_id` | character varying | 64 | — | — | 否 | 否 | — | 标本种类标识 |
| 51 | `specimen_no` | character varying | 64 | — | — | 否 | 否 | — | 标本种类编码 |
| 52 | `specimen_name` | character varying | 128 | — | — | 否 | 否 | — | 标本种类名称 |
| 53 | `specimen_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 标本大类代理键 |
| 54 | `specimen_type_id` | character varying | 64 | — | — | 否 | 否 | — | 标本大类标识 |
| 55 | `specimen_type_no` | character varying | 64 | — | — | 否 | 否 | — | 标本大类编码 |
| 56 | `specimen_type_name` | character varying | 128 | — | — | 否 | 否 | — | 标本大类名称 |
| 57 | `sampled_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 采样时间 |
| 58 | `sampled_by_no` | character varying | 64 | — | — | 否 | 否 | — | 采样人编码 |
| 59 | `sampled_by_name` | character varying | 128 | — | — | 否 | 否 | — | 采样人名称 |
| 60 | `bind_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 绑定时间 |
| 61 | `bind_by_no` | character varying | 64 | — | — | 否 | 否 | — | 绑定人编码 |
| 62 | `bind_by_name` | character varying | 64 | — | — | 否 | 否 | — | 绑定人姓名 |
| 63 | `nurse_confirm_batch_no` | character varying | 64 | — | — | 否 | 否 | — | 护士派发批号 |
| 64 | `nurse_confirm_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 护士派发日期 |
| 65 | `nurse_confirm_no` | character varying | 64 | — | — | 否 | 否 | — | 护士派发编码 |
| 66 | `nurse_confirm_name` | character varying | 64 | — | — | 否 | 否 | — | 护士派发姓名 |
| 67 | `attendant_plate` | character varying | 256 | — | — | 否 | 否 | — | 护工工号牌扫描 |
| 68 | `attendant_batch_no` | character varying | 64 | — | — | 否 | 否 | — | 护工签收批号 |
| 69 | `attendant_sign_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 护工签收时间 |
| 70 | `attendant_sign_by_no` | character varying | 64 | — | — | 否 | 否 | — | 护工签收编码 |
| 71 | `attendant_sign_by_name` | character varying | 64 | — | — | 否 | 否 | — | 护工签收姓名 |
| 72 | `attendant_plate_2` | character varying | 256 | — | — | 否 | 否 | — | 护工工号牌扫描 |
| 73 | `attendant_confirm_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 护工确认时间 |
| 74 | `attendant_confirm_by_no` | character varying | 64 | — | — | 否 | 否 | — | 护工确认员工编码 |
| 75 | `attendant_confirm_by_name` | character varying | 64 | — | — | 否 | 否 | — | 护工确认员工姓名 |
| 76 | `sign_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 签收时间 |
| 77 | `sign_by_no` | character varying | 64 | — | — | 否 | 否 | — | 签收人编码 |
| 78 | `sign_by_name` | character varying | 64 | — | — | 否 | 否 | — | 签收人姓名 |
| 79 | `exec_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 执行科室代理键 |
| 80 | `exec_dept_id` | character varying | 64 | — | — | 否 | 否 | — | 执行科室标识 |
| 81 | `exec_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 执行科室编码 |
| 82 | `exec_dept_name` | character varying | 128 | — | — | 否 | 否 | — | 执行科室名称 |
| 83 | `qt_operate_type` | character varying | 64 | — | — | 否 | 否 | — | 操作类型 |
| 84 | `operated_by_no` | character varying | 64 | — | — | 否 | 否 | — | 操作人员编码 |
| 85 | `operated_by_name` | character varying | 128 | — | — | 否 | 否 | — | 操作人员名称 |
| 86 | `barcode_status` | character varying | 12 | — | — | 否 | 否 | — | 条码状态 |
| 87 | `operated_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 操作时间 |
| 88 | `urgent_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 加急标志 |
| 89 | `infect_disease_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 传染病标志 |
| 90 | `recheck_abo_rhd_flag` | numeric | — | 4 | 0 | 否 | 否 | — | ABO+RhD复查标志 |
| 91 | `recheck_abo_rhd_ok_flag` | numeric | — | 4 | 0 | 否 | 否 | — | ABO+RhD复查合格标志 |
| 92 | `recip_spec_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 受血者血液标本标志 |
| 93 | `cm_sample_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 交叉配血标本标志；1:是,0:否；DICT物化：DICT_TEST_TYPE.检验类型 = 交叉配血 |
| 94 | `outsrc_sample_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 标本外送标志；1:是,0:否；TAG物化：输血相容性检测标本外送至外部机构检测 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；94 列，主键 hosp_scope_soid, bld_qctag_sample_id, sys_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
