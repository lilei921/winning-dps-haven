# dws_outp_ioc_hrc_caliber_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_outp_ioc_hrc_caliber_d` |
| 对象类型 | TABLE |
| 表注释 | 互联网人员配置口径前置表 |
| 字段数 | 38 |
| 主键 | `report_detail_id`, `sys_soid`, `hosp_scope_soid`, `stat_date_at` |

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
| 12 | `report_detail_id` | character varying | 64 | — | — | 是 | 是 | — | 人员配置统计明细标识；业务主键，参考HDW IOC_QCTAG_HRC.REPORT_DETAIL_ID |
| 13 | `stat_date_at` | timestamp without time zone | — | — | — | 是 | 是 | — | 统计日期；指标统计时间：统计期末时点；与清单事件时间字段 snapshot_date 对应；参考HDW IOC_QCTAG_HRC.STAT_DATE_AT，ETL转TIMESTAMP |
| 14 | `stat_type_no` | character varying | 64 | — | — | 否 | 否 | — | 统计类型编码；参考HDW IOC_QCTAG_HRC.STAT_TYPE_NO |
| 15 | `stat_type_name` | character varying | 64 | — | — | 否 | 否 | — | 统计类型名称；参考HDW IOC_QCTAG_HRC.STAT_TYPE_NAME |
| 16 | `stat_source_no` | character varying | 64 | — | — | 否 | 否 | — | 统计来源编码；参考HDW IOC_QCTAG_HRC.STAT_SOURCE_NO |
| 17 | `stat_source_name` | character varying | 64 | — | — | 否 | 否 | — | 统计来源名称；参考HDW IOC_QCTAG_HRC.STAT_SOURCE_NAME |
| 18 | `stat_dat_ver` | timestamp without time zone | — | — | — | 否 | 否 | — | 统计数据版本时间；参考HDW IOC_QCTAG_HRC.STAT_DAT_VER |
| 19 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键；关联dim_dept |
| 20 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 科室编码；参考HDW IOC_QCTAG_HRC.DEPT_NO |
| 21 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 科室名称；参考HDW IOC_QCTAG_HRC.DEPT_NAME |
| 22 | `employee_id` | character varying | 64 | — | — | 否 | 否 | — | 人员标识；参考HDW IOC_QCTAG_HRC.EMPLOYEE_ID |
| 23 | `employee_no` | character varying | 64 | — | — | 否 | 否 | — | 人员编码；参考HDW IOC_QCTAG_HRC.EMPLOYEE_NO |
| 24 | `employee_name` | character varying | 128 | — | — | 否 | 否 | — | 人员姓名；参考HDW IOC_QCTAG_HRC.EMPLOYEE_NAME |
| 25 | `empl_type_code` | character varying | 64 | — | — | 否 | 否 | — | 人员类型代码；参考HDW IOC_QCTAG_HRC.EMPL_TYPE_CODE |
| 26 | `empl_type_no` | character varying | 64 | — | — | 否 | 否 | — | 人员类型编码；参考HDW IOC_QCTAG_HRC.EMPL_TYPE_NO |
| 27 | `empl_type_name` | character varying | 128 | — | — | 否 | 否 | — | 人员类型名称；参考HDW IOC_QCTAG_HRC.EMPL_TYPE_NAME |
| 28 | `ioc_nurse_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 互联网诊疗护士标志；1:是,0:否; 参考HDW IOC_QCTAG_HRC.IOC_NURSE_FLAG |
| 29 | `cert_valid_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 证照有效标志；1:有效,0:无效; 参考HDW IOC_QCTAG_HRC.CERT_VALID_FLAG |
| 30 | `clinic_days` | numeric | — | 19 | 2 | 否 | 否 | — | 出诊天数；参考HDW IOC_QCTAG_HRC.CLINIC_DAYS |
| 31 | `on_duty_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 在岗标志；1:是,0:否; 参考HDW IOC_QCTAG_HRC.ON_DUTY_FLAG |
| 32 | `fixed_duty_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 固定排班标志；1:是,0:否; 参考HDW IOC_QCTAG_HRC.FIXED_DUTY_FLAG |
| 33 | `current_status` | character varying | 64 | — | — | 否 | 否 | — | 当前状态；参考HDW IOC_QCTAG_HRC.CURRENT_STATUS |
| 34 | `hospital_area_id` | character varying | 64 | — | — | 否 | 否 | — | 院区标识；参考HDW IOC_QCTAG_HRC.HOSPITAL_AREA_ID |
| 35 | `hospital_area_no` | character varying | 64 | — | — | 否 | 否 | — | 院区编码；参考HDW IOC_QCTAG_HRC.HOSPITAL_AREA_NO |
| 36 | `ioc_consult_doc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 互联网诊疗接诊医师标志；1:是(互联网诊疗接诊医师标志),0:否; TAG物化:互联网诊疗接诊医师标志 |
| 37 | `ioc_eligible_doc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 符合互联网诊疗注册要求医师标志；1:是(符合互联网诊疗注册要求医师标志),0:否; TAG物化:符合互联网诊疗注册要求医师标志 |
| 38 | `ioc_reg_doc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 互联网诊疗注册医师标志；1:是(互联网诊疗注册医师标志),0:否; TAG物化:互联网诊疗注册医师标志 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；38 列，主键 report_detail_id, sys_soid, hosp_scope_soid, stat_date_at。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
