# dws_inp_bed_service_new_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_inp_bed_service_new_d` |
| 对象类型 | TABLE |
| 表注释 | 床位服务快照(跨域复用) |
| 字段数 | 85 |
| 主键 | `hosp_scope_soid`, `snapshot_at`, `bed_service_id` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `snapshot_at` | timestamp without time zone | — | — | — | 是 | 是 | — | 数据快照时间（每天12点的床位信息的快照数据）；指标统计时间：快照日期（与清单事件时间字段 snapshot_date 对应）；ADS按月对本字段取日即可 |
| 2 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键 |
| 3 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 4 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 5 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 本地时间戳 |
| 6 | `bed_service_id` | character varying | 64 | — | — | 是 | 是 | — | 床位服务标识 |
| 7 | `bed_service_no` | character varying | 32 | — | — | 否 | 否 | — | 床位服务编码 |
| 8 | `bed_key` | numeric | — | 19 | 0 | 否 | 否 | — | 床位代理健 |
| 9 | `bed_no` | character varying | 128 | — | — | 否 | 否 | — | 床位编号 |
| 10 | `adm_room_key` | numeric | — | 19 | 0 | 否 | 否 | — | 住院病房代理键 |
| 11 | `adm_room_no` | character varying | 32 | — | — | 否 | 否 | — | 住院病房编码 |
| 12 | `adm_room_name` | character varying | 64 | — | — | 否 | 否 | — | 住院病房名称 |
| 13 | `bed_type_id` | character varying | 64 | — | — | 否 | 否 | — | 床位类型代码 |
| 14 | `bed_type_no` | character varying | 32 | — | — | 否 | 否 | — | 床位类型编码 |
| 15 | `bed_type_name` | character varying | 64 | — | — | 否 | 否 | — | 床位类型名称 |
| 16 | `encounter_id` | character varying | 128 | — | — | 否 | 否 | — | 就诊标识 |
| 17 | `bed_occupancy_id` | character varying | 64 | — | — | 否 | 否 | — | 床位占用方式代码 |
| 18 | `bed_occupancy_no` | character varying | 64 | — | — | 否 | 否 | — | 床位占用方式编码 |
| 19 | `bed_occupancy_name` | character varying | 32 | — | — | 否 | 否 | — | 床位占用方式名称 |
| 20 | `bed_ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 床位所属病区代理键 |
| 21 | `bed_ward_no` | character varying | 128 | — | — | 否 | 否 | — | 床位所属病区代码 |
| 22 | `bed_ward_name` | character varying | 64 | — | — | 否 | 否 | — | 床位所属病区名称 |
| 23 | `bed_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 床位所属科室代理键 |
| 24 | `bed_dept_no` | character varying | 128 | — | — | 否 | 否 | — | 床位所属科室代码 |
| 25 | `bed_dept_name` | character varying | 64 | — | — | 否 | 否 | — | 床位所属科室名称 |
| 26 | `charging_item_no` | character varying | 64 | — | — | 否 | 否 | — | 收费项目编码 |
| 27 | `charging_item_name` | character varying | 64 | — | — | 否 | 否 | — | 收费项目名称 |
| 28 | `bed_special_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 特需床位标志（0普通，1特需） |
| 29 | `bed_borrow_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 借床标志（0普通，1借床） |
| 30 | `bed_appointment_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 预约标志（0未被预约，1已预约） |
| 31 | `bed_extra_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 加床标志 |
| 32 | `bed_preparation_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 编制床位标志 |
| 33 | `enabled_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 启用标志（1使用，0停用） |
| 34 | `tcm_bed_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 中医科床位标志 |
| 35 | `rehabilitation_bed_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 康复医学科床位标志 |
| 36 | `convert_infect_disease_bed_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 可转换感染性疾病床位标志 |
| 37 | `intensive_medicine_bed_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 重症医学科床位标志 |
| 38 | `infectious_diseases_bed_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 感染性疾病科床位标志 |
| 39 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 40 | `occupancy_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 占用床位数量 |
| 41 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统SOID |
| 42 | `is_del` | smallint | — | 16 | 0 | 否 | 否 | — | 逻辑删除 |
| 43 | `bed_service_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 床位服务数量 |
| 44 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 45 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改日期时间 |
| 46 | `ward_self` | character varying | 64 | — | — | 否 | 否 | — | 公共病区标识 |
| 47 | `test_patient_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 测试病人标志 |
| 48 | `charge_item_name` | character varying | 64 | — | — | 否 | 否 | — | 收费项目名称 |
| 49 | `charging_item_id` | character varying | 64 | — | — | 否 | 否 | — | 收费项目标识 |
| 50 | `charge_item_no` | character varying | 64 | — | — | 否 | 否 | — | 收费项目编码 |
| 51 | `bed_occupancy_dept_no` | character varying | 128 | — | — | 否 | 否 | — | 床位占用科室 |
| 52 | `statistic_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 统计标志 |
| 53 | `branch_id` | character varying | 64 | — | — | 否 | 否 | — | 所属院区id |
| 54 | `branch_no` | character varying | 64 | — | — | 否 | 否 | — | 所属院区编码 |
| 55 | `branch_name` | character varying | 128 | — | — | 否 | 否 | — | 所属院区名称 |
| 56 | `bed_status_code` | character varying | 64 | — | — | 否 | 否 | — | 床位状态代码 |
| 57 | `bed_status_no` | character varying | 64 | — | — | 否 | 否 | — | 床位状态编码 |
| 58 | `bed_status_name` | character varying | 128 | — | — | 否 | 否 | — | 床位状态名称 |
| 59 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院机构SOID |
| 60 | `negative_pressure_bed_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 负压病房床位标志 |
| 61 | `verify_bed_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 核定床位标志 |
| 62 | `bed_id` | character varying | 64 | — | — | 否 | 否 | — | 床位标识 |
| 63 | `icu_bed_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 重症医学科床位标志(标准化) |
| 64 | `pediatric_bed_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 儿科床位标志 |
| 65 | `open_bed_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 实际开放床位标志 |
| 66 | `bed_dept_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 床位归属科室类型字典键 |
| 67 | `ped_bed_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 儿科床位标识 |
| 68 | `main_campus_bed_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 主院区床位标志 |
| 69 | `ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 病区代理键 关联维度：dim_ward 对应bed_ward_key |
| 70 | `ward_no` | character varying | 64 | — | — | 否 | 否 | — | 病区编码 对应bed_ward_no |
| 71 | `ward_name` | character varying | 128 | — | — | 否 | 否 | — | 病区名称 对应bed_ward_name |
| 72 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键 关联维度：dim_dept 对应bed_dept_key |
| 73 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 科室编码 对应bed_dept_no |
| 74 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 科室名称 对应bed_dept_name |
| 75 | `pai_dept_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 疼痛科科室标志 1:科室为疼痛科 0:否（物化硬编码bed_dept_name='疼痛科'） |
| 76 | `rhb_dept_bed_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 康复医学科标志 |
| 78 | `dent_chair_flag` | numeric | — | 4 | 0 | 否 | 否 | — | DENT_CHAIR_FLAG；1:是(口腔综合治疗椅位标志),0:否; DICT物化:DICT_BED_TYPE.床位类型 = 口腔综合治疗椅位 |
| 79 | `neonate_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 新生儿标志；1:是,0:否；TAG 物化，用于新生儿床日/患儿床日 |
| 80 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 81 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 82 | `burn_dept_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 烧伤科标志；1:是(床位所属科室为烧伤科),0:否; DICT物化:DICT_DEPT.科室 = 烧伤科 |
| 83 | `endo_dept_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 内分泌科标志 |
| 84 | `gyn_dept_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 妇科标志 |
| 85 | `gyn_onco_dept_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 妇科肿瘤标志 |
| 86 | `oph_dept_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 眼科科室标志 1:是,0:否; DICT物化:DICT_DEPT.科室 IN (眼科) |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；85 列，主键 hosp_scope_soid, snapshot_at, bed_service_id。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
