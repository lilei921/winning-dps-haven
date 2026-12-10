# ads_nur_bed_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_nur_bed_d` |
| 对象类型 | TABLE |
| 表注释 | ADS_护理(nur)_护理床位服务快照表（快照类） |
| 字段数 | 81 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 2 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键 |
| 3 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间代理键（快照日期） |
| 4 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键 |
| 5 | `hospital_soid` | character varying | 32 | — | — | 否 | 否 | — | 医院SOID |
| 6 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统SOID |
| 7 | `hospital_no` | character varying | 32 | — | — | 否 | 否 | — | 医院代码 |
| 8 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 9 | `bed_service_id` | character varying | 64 | — | — | 否 | 是 | — | 床位服务标识 |
| 10 | `bed_service_no` | character varying | 32 | — | — | 否 | 否 | — | 床位服务编码 |
| 11 | `bed_key` | numeric | — | 19 | 0 | 否 | 否 | — | 床位代理健 |
| 12 | `bed_no` | character varying | 128 | — | — | 否 | 否 | — | 床位编号 |
| 13 | `adm_room_key` | numeric | — | 19 | 0 | 否 | 否 | — | 住院病房代理键 |
| 14 | `adm_room_no` | character varying | 32 | — | — | 否 | 否 | — | 住院病房编码 |
| 15 | `adm_room_name` | character varying | 64 | — | — | 否 | 否 | — | 住院病房名称 |
| 16 | `bed_type_id` | character varying | 64 | — | — | 否 | 否 | — | 床位类型代码 |
| 17 | `bed_type_no` | character varying | 32 | — | — | 否 | 否 | — | 床位类型编码 |
| 18 | `bed_type_name` | character varying | 64 | — | — | 否 | 否 | — | 床位类型名称 |
| 19 | `encounter_id` | character varying | 128 | — | — | 否 | 否 | — | 就诊标识 |
| 20 | `bed_occupancy_id` | character varying | 64 | — | — | 否 | 否 | — | 床位占用方式代码 |
| 21 | `bed_occupancy_no` | character varying | 64 | — | — | 否 | 否 | — | 床位占用方式编码 |
| 22 | `bed_occupancy_name` | character varying | 32 | — | — | 否 | 否 | — | 床位占用方式名称 |
| 23 | `bed_ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 床位所属病区代理键 |
| 24 | `bed_ward_no` | character varying | 128 | — | — | 否 | 否 | — | 床位所属病区代码 |
| 25 | `bed_ward_name` | character varying | 64 | — | — | 否 | 否 | — | 床位所属病区名称 |
| 26 | `bed_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 床位所属科室代理键 |
| 27 | `bed_dept_no` | character varying | 128 | — | — | 否 | 否 | — | 床位所属科室代码 |
| 28 | `bed_dept_name` | character varying | 64 | — | — | 否 | 否 | — | 床位所属科室名称 |
| 29 | `charging_item_no` | character varying | 64 | — | — | 否 | 否 | — | 收费项目编码 |
| 30 | `charging_item_name` | character varying | 64 | — | — | 否 | 否 | — | 收费项目名称 |
| 31 | `bed_special_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 特需床位标志（0普通,1特需） |
| 32 | `bed_borrow_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 借床标志（0普通,1借床） |
| 33 | `bed_appointment_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 预约标志（0未被预约,1已预约） |
| 34 | `bed_extra_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 加床标志 |
| 35 | `bed_preparation_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 编制床位标志 |
| 36 | `enabled_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 启用标志（1使用,0停用） |
| 37 | `tcm_bed_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 中医科床位标志 |
| 38 | `rehabilitation_bed_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 康复医学科床位标志 |
| 39 | `convert_infect_disease_bed_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 可转换感染性疾病床位标志 |
| 40 | `intensive_medicine_bed_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 重症医学科床位标志 |
| 41 | `infectious_diseases_bed_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 感染性疾病科床位标志 |
| 42 | `occupancy_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 占用床位数量（在院占用床日数求和用） |
| 43 | `is_del` | smallint | — | 16 | 0 | 否 | 否 | — | 逻辑删除 |
| 44 | `bed_service_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 床位服务数量 |
| 45 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 46 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改日期时间 |
| 47 | `ward_self` | character varying | 64 | — | — | 否 | 否 | — | 公共病区标识 |
| 48 | `test_patient_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 测试病人标志 |
| 49 | `charge_item_name` | character varying | 64 | — | — | 否 | 否 | — | 收费项目名称 |
| 50 | `charging_item_id` | character varying | 64 | — | — | 否 | 否 | — | 收费项目标识 |
| 51 | `charge_item_no` | character varying | 64 | — | — | 否 | 否 | — | 收费项目编码 |
| 52 | `bed_occupancy_dept_no` | character varying | 128 | — | — | 否 | 否 | — | 床位占用科室 |
| 53 | `statistic_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 统计标志 |
| 54 | `branch_id` | character varying | 64 | — | — | 否 | 否 | — | 所属院区id |
| 55 | `branch_no` | character varying | 64 | — | — | 否 | 否 | — | 所属院区编码 |
| 56 | `branch_name` | character varying | 128 | — | — | 否 | 否 | — | 所属院区名称 |
| 57 | `bed_status_code` | character varying | 64 | — | — | 否 | 否 | — | 床位状态代码 |
| 58 | `bed_status_no` | character varying | 64 | — | — | 否 | 否 | — | 床位状态编码 |
| 59 | `bed_status_name` | character varying | 128 | — | — | 否 | 否 | — | 床位状态名称 |
| 60 | `hosp_scope_soid` | character varying | 64 | — | — | 否 | 是 | — | 医院机构SOID |
| 61 | `negative_pressure_bed_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 负压病房床位标志 |
| 62 | `verify_bed_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 核定床位标志 |
| 63 | `bed_id` | character varying | 64 | — | — | 否 | 否 | — | 床位标识（去重业务主键） |
| 64 | `icu_bed_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 重症医学科床位标志(标准化) |
| 65 | `pediatric_bed_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 儿科床位标志 |
| 66 | `open_bed_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 实际开放床位标志 |
| 67 | `bed_dept_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 床位归属科室类型字典键 |
| 68 | `ped_bed_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 儿科床位标识 |
| 69 | `ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 病区代理键 |
| 70 | `ward_no` | character varying | 64 | — | — | 否 | 否 | — | 病区编码 |
| 71 | `ward_name` | character varying | 128 | — | — | 否 | 否 | — | 病区名称 |
| 72 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 科室编码 |
| 73 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 科室名称 |
| 74 | `pai_dept_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 疼痛科科室标志 |
| 75 | `main_campus_bed_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 主院区床位标志 |
| 76 | `rhb_dept_bed_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 康复医学科标志 |
| 77 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 78 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 79 | `dent_chair_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 口腔综合治疗椅位标志 |
| 80 | `neonate_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 新生儿标志 |
| 81 | `burn_dept_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 烧伤科标志 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；81 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
