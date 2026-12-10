# dws_nur_pat_sts_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_nur_pat_sts_d` |
| 对象类型 | TABLE |
| 表注释 | dws_护理(NUR)_在院患者每班次台账记录 |
| 字段数 | 52 |
| 主键 | `pat_sts_id`, `sys_soid`, `hosp_scope_soid` |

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
| 12 | `pat_sts_id` | character varying | 64 | — | — | 是 | 是 | — | 患者在院台账记录ID-业务主键 |
| 13 | `shift_date` | timestamp without time zone | — | — | — | 否 | 否 | — | 登记日期-患者在该班次的登记日期 |
| 14 | `shift_type_code` | character varying | 64 | — | — | 否 | 否 | — | 班次类型代码-399549209白班,399549211夜班 |
| 15 | `shift_type_no` | character varying | 64 | — | — | 否 | 否 | — | 班次类型编码-1白班,2夜班 |
| 16 | `shift_type_name` | character varying | 64 | — | — | 否 | 否 | — | 班次类型名称 |
| 17 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 个人信息标识-关联PERSON表 |
| 18 | `encounter_id` | character varying | 64 | — | — | 否 | 否 | — | 就诊标识-关联INP_ENCOUNTER表 |
| 19 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键-关联dim_encounter_type |
| 20 | `encounter_type_code` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型代码-97746:138138门诊,138139急诊,145235住院 |
| 21 | `encounter_type_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型编码-1门诊,2急诊,4住院 |
| 22 | `encounter_type_name` | character varying | 128 | — | — | 否 | 否 | — | 就诊类型名称 |
| 23 | `admitted_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 登记当日当班入院标志-1:是,0:否 |
| 24 | `admitted_to_ward_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 登记当日当班入区标志-1:是,0:否 |
| 25 | `discharge_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 登记当日当班出院标志-1:是,0:否 |
| 26 | `ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 病区代理键-关联dim_ward |
| 27 | `ward_id` | character varying | 64 | — | — | 否 | 否 | — | 病区标识-关联字典病区代码 |
| 28 | `ward_no` | character varying | 64 | — | — | 否 | 否 | — | 病区编码 |
| 29 | `ward_name` | character varying | 128 | — | — | 否 | 否 | — | 病区名称 |
| 30 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键-关联dim_dept |
| 31 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 科室标识-关联字典科室DICT_DEPT |
| 32 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 科室编码 |
| 33 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 科室名称 |
| 34 | `bed_id` | character varying | 64 | — | — | 否 | 否 | — | 床号标识-关联字典床位 |
| 35 | `bed_no` | character varying | 64 | — | — | 否 | 否 | — | 床号编码 |
| 36 | `nurs_level_key` | numeric | — | 19 | 0 | 否 | 否 | — | 护理等级代理键-关联dim_nursing_level |
| 37 | `nurs_level_code` | character varying | 64 | — | — | 否 | 否 | — | 护理等级代码-64952特级护理,136886一级护理 |
| 38 | `nurs_level_no` | character varying | 64 | — | — | 否 | 否 | — | 护理等级编码-1特级护理,2一级护理,3二级护理,4三级护理 |
| 39 | `nurs_level_name` | character varying | 128 | — | — | 否 | 否 | — | 护理等级名称 |
| 40 | `nurse_key` | numeric | — | 19 | 0 | 否 | 否 | — | 责任护士代理键-关联dim_doctor |
| 41 | `nurse_id` | character varying | 64 | — | — | 否 | 否 | — | 责任护士ID-关联字典员工DICT_EMPLOYEE |
| 42 | `nurse_no` | character varying | 64 | — | — | 否 | 否 | — | 责任护士编码 |
| 43 | `nurse_name` | character varying | 128 | — | — | 否 | 否 | — | 责任护士姓名 |
| 44 | `cvc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | CVC置管标识(台账时点)-1:是,0:否 |
| 45 | `picc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | PICC置管标识(台账时点)-1:是,0:否 |
| 46 | `catheter_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 导尿管置管标识(台账时点)-1:是,0:否 |
| 47 | `ventilator_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 呼吸机使用标识(台账时点)-1:是,0:否 |
| 48 | `tracheal_tube_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 气管插管标识(台账时点)-1:是,0:否 |
| 49 | `gastro_catheter_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 经口/经鼻胃肠导管标识(台账时点)-1:是,0:否 |
| 50 | `gi_tube_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 胃肠减压标识(台账时点)-1:是,0:否 |
| 51 | `physical_restraint_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 身体约束标识(台账时点)-1:是,0:否 |
| 52 | `current_status` | character varying | 64 | — | — | 否 | 否 | — | 当前记录状态-1:启用,2:停用 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；52 列，主键 pat_sts_id, sys_soid, hosp_scope_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
