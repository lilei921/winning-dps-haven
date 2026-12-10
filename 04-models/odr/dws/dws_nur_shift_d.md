# dws_nur_shift_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_nur_shift_d` |
| 对象类型 | TABLE |
| 表注释 | 护理排班值班明细 |
| 字段数 | 38 |
| 主键 | `hosp_scope_soid`, `sys_soid`, `nurs_schedule_id` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构SOID-主键组成部分 |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID-主键组成部分 |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键-关联dim_hospital |
| 4 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 6 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 7 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 8 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | 0 | 逻辑删除标志-0:否,1:是 |
| 9 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 10 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |
| 11 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 12 | `nurs_schedule_id` | character varying | 64 | — | — | 是 | 是 | — | 护士值班记录ID-业务主键 |
| 13 | `shift_date` | timestamp without time zone | — | — | — | 否 | 否 | — | 值班日期 |
| 14 | `shift_type_code` | character varying | 64 | — | — | 否 | 否 | — | 班次类型代码-399549209白班,399549210小夜班,399549211夜班 |
| 15 | `shift_type_no` | character varying | 64 | — | — | 否 | 否 | — | 班次类型编码-1白班,2小夜班,3夜班 |
| 16 | `shift_type_name` | character varying | 128 | — | — | 否 | 否 | — | 班次类型名称 |
| 17 | `employee_key` | numeric | — | 19 | 0 | 否 | 否 | — | 值班护士代理键-关联dim_doctor |
| 18 | `employee_id` | character varying | 64 | — | — | 否 | 否 | — | 值班护士ID-关联字典员工DICT_EMPLOYEE |
| 19 | `employee_no` | character varying | 64 | — | — | 否 | 否 | — | 值班护士编码 |
| 20 | `employee_name` | character varying | 128 | — | — | 否 | 否 | — | 值班护士姓名 |
| 21 | `ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 病区代理键-关联dim_ward |
| 22 | `ward_id` | character varying | 64 | — | — | 否 | 否 | — | 病区标识-关联字典病区代码 |
| 23 | `ward_no` | character varying | 64 | — | — | 否 | 否 | — | 病区编码 |
| 24 | `ward_name` | character varying | 128 | — | — | 否 | 否 | — | 病区名称 |
| 25 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键-关联dim_dept |
| 26 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 科室标识-关联字典科室DICT_DEPT |
| 27 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 科室编码 |
| 28 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 科室名称 |
| 30 | `shift_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 值班开始时间 |
| 31 | `shift_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 值班结束时间 |
| 32 | `day_shift_hours` | numeric | — | 19 | 2 | 否 | 否 | — | 白班值班小时数 |
| 33 | `night_shift_hours` | numeric | — | 19 | 2 | 否 | 否 | — | 夜班值班小时数 |
| 34 | `charge_nurse_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 责任护士标识-1:是,0:否 |
| 35 | `patient_count` | numeric | — | 19 | 2 | 否 | 否 | — | 分管患者数-每位护士当班分管患者数,护患比计算用 |
| 36 | `current_status` | character varying | 64 | — | — | 否 | 否 | — | 当前记录状态-1:启用,2:停用 |
| 37 | `responsible_nurse_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 责任护士标志；1:是(直接护理患者的执业护士),0:否; TAG:责任护士标志=是；排除治疗/办公/配药护士和护士长 |
| 38 | `nurse_license_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 护士执业标志；1:是(取得护士执业资格并在本院注册),0:否; TAG:护士执业标志=是 |
| 39 | `ward_post_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 病区岗位标志；1:是(在有实际住院床位的病区工作),0:否; TAG:病区岗位标志=是 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；38 列，主键 hosp_scope_soid, sys_soid, nurs_schedule_id。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
