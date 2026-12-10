# ads_inp_bed_service_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_inp_bed_service_d` |
| 对象类型 | TABLE |
| 表注释 | ads_住院(inp)床位服务_床位快照 |
| 字段数 | 49 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键 |
| 2 | `hospital_no` | character varying | 32 | — | — | 否 | 否 | — | 医院代码 |
| 3 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 4 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载日期 |
| 5 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间代理键--快照时间 |
| 6 | `bed_key` | numeric | — | 19 | 0 | 否 | 否 | — | 床位代理健 |
| 7 | `bed_no` | character varying | 128 | — | — | 否 | 否 | — | 床位编号 |
| 8 | `encounter_id` | character varying | 64 | — | — | 否 | 否 | — | 就诊标识(当前床位占床患者) |
| 9 | `ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 床位所属病区代理键 |
| 10 | `bed_ward_no` | character varying | 128 | — | — | 否 | 否 | — | 床位所属病区代码 |
| 11 | `bed_ward_name` | character varying | 64 | — | — | 否 | 否 | — | 床位所属病区名称 |
| 12 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 床位所属科室代理键 |
| 13 | `bed_dept_no` | character varying | 32 | — | — | 否 | 否 | — | 床位所属科室代码 |
| 14 | `bed_dept_name` | character varying | 64 | — | — | 否 | 否 | — | 床位所属科室名称 |
| 15 | `bed_special_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 特需床位标志（0普通，1特需） |
| 16 | `bed_borrow_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 借床标志（0普通，1借床） |
| 17 | `bed_appointment_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 预约标志（0未被预约，1已预约） |
| 18 | `bed_extra_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 加床标志 |
| 19 | `bed_preparation_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 编制床位标志 |
| 20 | `enabled_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 启用标志（0使用，1停用） |
| 21 | `tcm_bed_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 中医科床位标志 |
| 22 | `rehabilitation_bed_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 康复医学科床位标志 |
| 23 | `convert_infect_disease_bed_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 可转换感染性疾病床位标志 |
| 24 | `intensive_medicine_bed_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 重症医学科床位标志 |
| 25 | `infectious_diseases_bed_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 感染性疾病科床位标志 |
| 26 | `hospital_soid` | character varying | 32 | — | — | 否 | 否 | — | 医院SOID |
| 27 | `occupancy_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 占用床位数量 |
| 28 | `bed_service_id` | character varying | 64 | — | — | 否 | 否 | — | 床位服务标识 |
| 29 | `no_occupy_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 空床标志 |
| 30 | `sys_soid` | character varying | 32 | — | — | 否 | 否 | — | 系统id |
| 31 | `negative_pressure_bed_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 负压病房床位标志 |
| 32 | `verify_bed_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 核定床位标志 |
| 33 | `bed_preparation_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 编制床位数 |
| 34 | `bed_open_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 实际开放床位数 |
| 35 | `bed_virtual_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 虚拟床位标识 |
| 36 | `bed_virtual_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 虚拟床位数 |
| 37 | `ped_bed_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 儿科床位标识 |
| 38 | `open_bed_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 实际开放床位标志 |
| 39 | `pai_dept_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 疼痛科标志 |
| 40 | `main_campus_bed_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 主院区床位标志 |
| 41 | `rhb_dept_bed_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 康复医学科标志 |
| 42 | `dent_chair_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 口腔综合治疗椅位标志 |
| 43 | `neonate_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 新生儿标志 1:是,0:否（出生日龄≤28天的住院新生儿，用于住院新生儿实际占用床日数） |
| 44 | `burn_dept_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 烧伤科床位标志；对应指标 IP_WDI_ADM_BED_S_DCNT_BURN |
| 45 | `gyn_dept_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 妇科标志 |
| 46 | `gyn_onco_dept_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 妇科肿瘤标志 |
| 47 | `endo_dept_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 内分泌科标志 |
| 48 | `verify_bed_day_qty` | numeric | — | 19 | 0 | 否 | 否 | — | HSI03034359 核定床位总床日数 |
| 49 | `neonate_occ_bed_day_qty` | numeric | — | 19 | 0 | 否 | 否 | — | HSI03035291 住院新生儿实际占用床日数 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；49 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
