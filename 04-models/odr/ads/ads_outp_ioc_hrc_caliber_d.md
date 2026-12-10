# ads_outp_ioc_hrc_caliber_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_outp_ioc_hrc_caliber_d` |
| 对象类型 | TABLE |
| 表注释 | ADS_门诊(outp)_互联网诊疗人员配置快照 |
| 字段数 | 38 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 2 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院维度键 |
| 3 | `time_key` | timestamp without time zone | — | — | — | 否 | 是 | — | 时间代理键（统计期末时点） |
| 4 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室维度键 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院范围标识 |
| 6 | `sys_soid` | character varying | 64 | — | — | 否 | 是 | — | 系统标识 |
| 7 | `hosp_scope_soid` | character varying | 64 | — | — | 否 | 是 | — | 医疗机构SOID |
| 8 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 9 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 10 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 11 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志 |
| 12 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 13 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |
| 14 | `report_detail_id` | character varying | 64 | — | — | 否 | 是 | — | 人员配置统计明细标识 |
| 15 | `stat_type_no` | character varying | 64 | — | — | 否 | 否 | — | 统计类型编码 |
| 16 | `stat_type_name` | character varying | 64 | — | — | 否 | 否 | — | 统计类型名称 |
| 17 | `stat_source_no` | character varying | 64 | — | — | 否 | 否 | — | 统计来源编码 |
| 18 | `stat_source_name` | character varying | 64 | — | — | 否 | 否 | — | 统计来源名称 |
| 19 | `stat_dat_ver` | timestamp without time zone | — | — | — | 否 | 否 | — | 统计数据版本时间 |
| 20 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 科室编码 |
| 21 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 科室名称 |
| 22 | `employee_id` | character varying | 64 | — | — | 否 | 否 | — | 人员标识（业务主键，COUNT DISTINCT去重对象） |
| 23 | `employee_no` | character varying | 64 | — | — | 否 | 否 | — | 人员编码 |
| 24 | `employee_name` | character varying | 128 | — | — | 否 | 否 | — | 人员姓名 |
| 25 | `empl_type_code` | character varying | 64 | — | — | 否 | 否 | — | 人员类型代码 |
| 26 | `empl_type_no` | character varying | 64 | — | — | 否 | 否 | — | 人员类型编码 |
| 27 | `empl_type_name` | character varying | 128 | — | — | 否 | 否 | — | 人员类型名称 |
| 28 | `ioc_nurse_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 互联网诊疗护士标志 |
| 29 | `cert_valid_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 证照有效标志 |
| 30 | `clinic_days` | numeric | — | 19 | 2 | 否 | 否 | — | 出诊天数 |
| 31 | `on_duty_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 在岗标志 |
| 32 | `fixed_duty_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 固定排班标志 |
| 33 | `current_status` | character varying | 64 | — | — | 否 | 否 | — | 当前状态 |
| 34 | `hospital_area_id` | character varying | 64 | — | — | 否 | 否 | — | 院区标识 |
| 35 | `hospital_area_no` | character varying | 64 | — | — | 否 | 否 | — | 院区编码 |
| 36 | `ioc_consult_doc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 互联网诊疗接诊医师标志 |
| 37 | `ioc_eligible_doc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 符合互联网诊疗注册要求医师标志 |
| 38 | `ioc_reg_doc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 互联网诊疗注册医师标志 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；38 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
