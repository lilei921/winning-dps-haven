# ads_nur_pat_sts_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_nur_pat_sts_d` |
| 对象类型 | TABLE |
| 表注释 | ADS_护理(nur)_护理患者在院台账快照表（快照类） |
| 字段数 | 66 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 2 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间代理键（交接班时间） |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 4 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 6 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统SOID |
| 7 | `ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 病区代理键-关联dim_ward |
| 8 | `nurs_level_key` | numeric | — | 19 | 0 | 否 | 否 | — | 护理等级代理键-关联dim_nursing_level |
| 9 | `admitted_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 入院人数-当日当班入院患者数 |
| 10 | `admitted_to_ward_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 入区人数-当日当班入区患者数 |
| 11 | `discharge_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 出院人数-当日当班出院患者数 |
| 12 | `cvc_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | CVC置管人数-班次时点有CVC的患者数 |
| 13 | `picc_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | PICC置管人数-班次时点有PICC的患者数 |
| 14 | `catheter_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 导尿管置管人数-班次时点有导尿管患者数 |
| 15 | `ventilator_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 呼吸机使用人数-班次时点使用呼吸机患者数 |
| 16 | `tracheal_tube_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 气管插管人数-班次时点有气管插管患者数 |
| 17 | `gastro_catheter_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 胃肠导管人数-班次时点有经口/经鼻胃肠导管患者数 |
| 18 | `gi_tube_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 胃肠减压人数-班次时点有胃肠减压患者数 |
| 19 | `physical_restraint_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 身体约束人数-班次时点有身体约束患者数 |
| 20 | `day_shift_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 白班标志 |
| 21 | `night_shift_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 夜班标志 |
| 22 | `in_hosp_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 在院人数 |
| 23 | `hosp_scope_soid` | character varying | 64 | — | — | 否 | 是 | — | 医疗机构SOID-主键组成部分 |
| 24 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 25 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 26 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 27 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志-0:否,1:是 |
| 28 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 29 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |
| 30 | `pat_sts_id` | character varying | 64 | — | — | 否 | 是 | — | 患者在院台账记录ID-业务主键 |
| 31 | `shift_type_code` | character varying | 64 | — | — | 否 | 否 | — | 班次类型代码-399549209白班,399549211夜班 |
| 32 | `shift_type_no` | character varying | 64 | — | — | 否 | 否 | — | 班次类型编码-1白班,2夜班 |
| 33 | `shift_type_name` | character varying | 64 | — | — | 否 | 否 | — | 班次类型名称 |
| 34 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 个人信息标识-关联PERSON表 |
| 35 | `encounter_id` | character varying | 64 | — | — | 否 | 是 | — | 就诊标识-关联INP_ENCOUNTER表（去重业务主键） |
| 36 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键-关联dim_encounter_type |
| 37 | `encounter_type_code` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型代码-97746:138138门诊,138139急诊,145235住院 |
| 38 | `encounter_type_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型编码-1门诊,2急诊,4住院 |
| 39 | `encounter_type_name` | character varying | 128 | — | — | 否 | 否 | — | 就诊类型名称 |
| 40 | `admitted_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 登记当日当班入院标志-1:是,0:否 |
| 41 | `admitted_to_ward_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 登记当日当班入区标志-1:是,0:否 |
| 42 | `discharge_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 登记当日当班出院标志-1:是,0:否 |
| 43 | `ward_id` | character varying | 64 | — | — | 否 | 否 | — | 病区标识-关联字典病区代码 |
| 44 | `ward_no` | character varying | 64 | — | — | 否 | 否 | — | 病区编码 |
| 45 | `ward_name` | character varying | 128 | — | — | 否 | 否 | — | 病区名称 |
| 46 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 科室标识-关联字典科室DICT_DEPT |
| 47 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 科室编码 |
| 48 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 科室名称 |
| 49 | `bed_id` | character varying | 64 | — | — | 否 | 否 | — | 床号标识-关联字典床位 |
| 50 | `bed_no` | character varying | 64 | — | — | 否 | 否 | — | 床号编码 |
| 51 | `nurs_level_code` | character varying | 64 | — | — | 否 | 否 | — | 护理等级代码-64952特级护理,136886一级护理 |
| 52 | `nurs_level_no` | character varying | 64 | — | — | 否 | 否 | — | 护理等级编码-1特级护理,2一级护理,3二级护理,4三级护理 |
| 53 | `nurs_level_name` | character varying | 128 | — | — | 否 | 否 | — | 护理等级名称 |
| 54 | `nurse_key` | numeric | — | 19 | 0 | 否 | 否 | — | 责任护士代理键-关联dim_doctor |
| 55 | `nurse_id` | character varying | 64 | — | — | 否 | 否 | — | 责任护士ID-关联字典员工DICT_EMPLOYEE |
| 56 | `nurse_no` | character varying | 64 | — | — | 否 | 否 | — | 责任护士编码 |
| 57 | `nurse_name` | character varying | 128 | — | — | 否 | 否 | — | 责任护士姓名 |
| 58 | `cvc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | CVC置管标识(台账时点)-1:是,0:否 |
| 59 | `picc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | PICC置管标识(台账时点)-1:是,0:否 |
| 60 | `catheter_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 导尿管置管标识(台账时点)-1:是,0:否 |
| 61 | `ventilator_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 呼吸机使用标识(台账时点)-1:是,0:否 |
| 62 | `tracheal_tube_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 气管插管标识(台账时点)-1:是,0:否 |
| 63 | `gastro_catheter_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 经口/经鼻胃肠导管标识(台账时点)-1:是,0:否 |
| 64 | `gi_tube_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 胃肠减压标识(台账时点)-1:是,0:否 |
| 65 | `physical_restraint_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 身体约束标识(台账时点)-1:是,0:否 |
| 66 | `current_status` | character varying | 64 | — | — | 否 | 否 | — | 当前记录状态-1:启用,2:停用 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；66 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
