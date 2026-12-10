# dws_outp_ioc_enc_caliber_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_outp_ioc_enc_caliber_d` |
| 对象类型 | TABLE |
| 表注释 | 互联网线上就诊口径前置业务表 |
| 字段数 | 57 |
| 主键 | `sys_soid`, `hosp_scope_soid`, `encounter_id` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构SOID；主键组成部分 |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID；主键组成部分 |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键；关联dim_hospital |
| 4 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 6 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 7 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 8 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志；0:否,1:是 |
| 9 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 10 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |
| 11 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 12 | `encounter_id` | character varying | 64 | — | — | 是 | 是 | — | 线上就诊标识；业务主键，参考HDW IOC_OUTP_QCTAG_ENC.ENCOUNTER_ID |
| 13 | `encounter_type_code` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型代码；参考HDW IOC_OUTP_QCTAG_ENC.ENCOUNTER_TYPE_CODE |
| 14 | `encounter_type_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型编码；参考HDW IOC_OUTP_QCTAG_ENC.ENCOUNTER_TYPE_NO |
| 15 | `encounter_type_name` | character varying | 128 | — | — | 否 | 否 | — | 就诊类型名称；参考HDW IOC_OUTP_QCTAG_ENC.ENCOUNTER_TYPE_NAME |
| 16 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识；患者源系统标识 |
| 17 | `full_name` | character varying | 128 | — | — | 否 | 否 | — | 患者姓名；参考HDW IOC_OUTP_QCTAG_ENC.FULL_NAME |
| 18 | `birth_date` | date | — | — | — | 否 | 否 | — | 出生日期；参考HDW IOC_OUTP_QCTAG_ENC.BIRTH_DATE |
| 19 | `gender_code` | character varying | 64 | — | — | 否 | 否 | — | 性别代码；参考HDW IOC_OUTP_QCTAG_ENC.GENDER_CODE |
| 20 | `gender_no` | character varying | 64 | — | — | 否 | 否 | — | 性别编码；参考HDW IOC_OUTP_QCTAG_ENC.GENDER_NO |
| 21 | `gender_name` | character varying | 128 | — | — | 否 | 否 | — | 性别名称；参考HDW IOC_OUTP_QCTAG_ENC.GENDER_NAME |
| 22 | `record_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 建档时间；参考HDW IOC_OUTP_QCTAG_ENC.RECORD_AT |
| 23 | `online_visit_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 在线问诊时间；指标统计时间：在线问诊时间；与清单事件时间字段 online_visit_time 对应；参考HDW VISIT_AT；无需单独STAT_DATE |
| 24 | `visit_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 在线问诊科室代理键；关联dim_dept |
| 25 | `visit_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 在线问诊科室编码；参考HDW DEPT_NO |
| 26 | `visit_dept_name` | character varying | 128 | — | — | 否 | 否 | — | 在线问诊科室名称；参考HDW DEPT_NAME |
| 27 | `visit_doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 在线医生代理键；关联dim_doctor |
| 28 | `visit_doctor_no` | character varying | 64 | — | — | 否 | 否 | — | 在线医生编码；参考HDW DOCTOR_NO |
| 29 | `visit_doctor_name` | character varying | 128 | — | — | 否 | 否 | — | 在线医生姓名；参考HDW DOCTOR_NAME |
| 30 | `primary_diag_no` | character varying | 64 | — | — | 否 | 否 | — | 主要诊断编码；参考HDW IOC_OUTP_QCTAG_ENC.PRIMARY_DIAG_NO |
| 31 | `primary_diag_name` | character varying | 128 | — | — | 否 | 否 | — | 主要诊断名称；参考HDW IOC_OUTP_QCTAG_ENC.PRIMARY_DIAG_NAME |
| 32 | `register_id` | character varying | 64 | — | — | 否 | 否 | — | 线上挂号标识；参考HDW IOC_OUTP_QCTAG_ENC.REGISTER_ID |
| 33 | `online_register_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 线上挂号时间；指标统计时间：线上挂号时间；与清单事件时间字段 online_register_time 对应；参考HDW REGISTER_AT；无需单独STAT_DATE |
| 34 | `register_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 挂号科室代理键；关联dim_dept |
| 35 | `register_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 挂号科室编码；参考HDW REG_DEPT_NO |
| 36 | `register_dept_name` | character varying | 128 | — | — | 否 | 否 | — | 挂号科室名称；参考HDW REG_DEPT_NAME |
| 37 | `register_doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 挂号医生代理键；关联dim_doctor |
| 38 | `register_doctor_no` | character varying | 64 | — | — | 否 | 否 | — | 挂号医生编码；参考HDW REG_DOCTOR_NO |
| 39 | `register_doctor_name` | character varying | 128 | — | — | 否 | 否 | — | 挂号医生姓名；参考HDW REG_DOCTOR_NAME |
| 40 | `register_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 挂号人次；每次线上挂号计1；参考HDW IOC_REG_QTY |
| 41 | `register_amount` | numeric | — | 19 | 2 | 否 | 否 | — | 挂号金额；参考HDW IOC_REG_AMT |
| 42 | `visit_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 问诊人次；每次在线问诊计1；参考HDW VISIT_QTY |
| 43 | `online_payment_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 在线支付时间；指标统计时间：在线支付时间；与清单事件时间字段 online_payment_time 对应；参考HDW ONLINE_PAY_AT；无需单独STAT_DATE |
| 44 | `chg_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 收费科室代理键；关联dim_dept |
| 45 | `chg_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 收费科室编码；参考HDW CHG_DEPT_NO |
| 46 | `chg_dept_name` | character varying | 128 | — | — | 否 | 否 | — | 收费科室名称；参考HDW CHG_DEPT_NAME |
| 47 | `payment_amount` | numeric | — | 19 | 2 | 否 | 否 | — | 支付金额；互联网诊疗在线支付费用金额；参考HDW PAY_AMOUNT |
| 48 | `ioc_reg_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 互联网挂号标志；1:是,0:否; 参考HDW IOC_REG_FLAG |
| 49 | `current_status` | character varying | 64 | — | — | 否 | 否 | — | 当前状态；参考HDW IOC_OUTP_QCTAG_ENC.CURRENT_STATUS |
| 50 | `complaint_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 患者投诉标志；1:是(患者投诉标志),0:否; TAG物化:患者投诉标志 |
| 51 | `drug_delivery_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 药品配送标志；1:是(药品配送标志),0:否; TAG物化:药品配送标志 |
| 52 | `drug_prescription_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 开具药品处方标志；1:是(开具药品处方标志),0:否; TAG物化:开具药品处方标志 |
| 53 | `emr_completed_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 电子病历完成标志；1:是(电子病历完成标志),0:否; TAG物化:电子病历完成标志 |
| 54 | `off_hour_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 非工作时间标志；1:是(非工作时间标志),0:否; TAG物化:非工作时间标志 |
| 55 | `satisfaction_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 患者满意标志；1:是(患者满意标志),0:否; TAG物化:患者满意标志 |
| 56 | `senior_doctor_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 专家医师接诊标志；1:是(专家医师接诊标志),0:否; TAG物化:专家医师接诊标志（副高级及以上职称） |
| 57 | `timeout_no_response_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 超时未接诊标志；1:是(超时未接诊标志),0:否; TAG物化:超时未接诊标志 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；57 列，主键 sys_soid, hosp_scope_soid, encounter_id。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
