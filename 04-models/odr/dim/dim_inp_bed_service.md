# dim_inp_bed_service

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DIM |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dim_inp_bed_service` |
| 对象类型 | TABLE |
| 表注释 | ads_住院(inp)床位服务_床位服务 |
| 字段数 | 39 |
| 主键 | `bed_service_id` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `bed_service_id` | character varying | 64 | — | — | 是 | 是 | — | 床位服务标识 |
| 2 | `bed_service_no` | character varying | 32 | — | — | 否 | 否 | — | 床位服务编码 |
| 3 | `bed_key` | numeric | — | 19 | 0 | 否 | 否 | — | 床位代理健 |
| 4 | `bed_no` | character varying | 32 | — | — | 否 | 否 | — | 床位编号 |
| 5 | `adm_room_id` | character varying | 64 | — | — | 否 | 否 | — | 住院病房标识 |
| 6 | `adm_room_no` | character varying | 32 | — | — | 否 | 否 | — | 住院病房编码 |
| 7 | `adm_room_name` | character varying | 64 | — | — | 否 | 否 | — | 住院病房名称 |
| 8 | `bed_type_id` | character varying | 64 | — | — | 否 | 否 | — | 床位类型代码（在编、加床、家床） |
| 9 | `bed_type_no` | character varying | 32 | — | — | 否 | 否 | — | 床位类型编码 |
| 10 | `bed_type_name` | character varying | 64 | — | — | 否 | 否 | — | 床位类型名称 |
| 11 | `bed_ward_id` | character varying | 64 | — | — | 否 | 否 | — | 床位所属病区标识 |
| 12 | `bed_ward_no` | character varying | 32 | — | — | 否 | 否 | — | 床位所属病区代码 |
| 13 | `bed_ward_name` | character varying | 64 | — | — | 否 | 否 | — | 床位所属病区名称 |
| 14 | `bed_dept_id` | character varying | 64 | — | — | 否 | 否 | — | 床位所属科室标识 |
| 15 | `bed_dept_no` | character varying | 32 | — | — | 否 | 否 | — | 床位所属科室代码 |
| 16 | `bed_dept_name` | character varying | 64 | — | — | 否 | 否 | — | 床位所属科室名称 |
| 17 | `charging_item_id` | character varying | 64 | — | — | 否 | 否 | — | 收费项目标识 |
| 18 | `charging_item_no` | character varying | 64 | — | — | 否 | 否 | — | 收费项目编码 |
| 19 | `charging_item_name` | character varying | 64 | — | — | 否 | 否 | — | 收费项目名称 |
| 20 | `medical_team_id` | character varying | 32 | — | — | 否 | 否 | — | 治疗组标识 |
| 21 | `bed_doctor_id` | character varying | 64 | — | — | 否 | 否 | — | 床位责任医生标识 |
| 22 | `bed_doctor_no` | character varying | 32 | — | — | 否 | 否 | — | 床位责任医生编码 |
| 23 | `bed_doctor_name` | character varying | 64 | — | — | 否 | 否 | — | 床位责任医生名称 |
| 24 | `nurse_team_id` | character varying | 32 | — | — | 否 | 否 | — | 护理组标识 |
| 25 | `bed_nurse_id` | character varying | 64 | — | — | 否 | 否 | — | 床位责任护士标识 |
| 26 | `bed_nurse_no` | character varying | 32 | — | — | 否 | 否 | — | 床位责任护士编码 |
| 27 | `bed_nurse_name` | character varying | 64 | — | — | 否 | 否 | — | 床位责任护士名称 |
| 28 | `bed_special_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 特需床位标志（0普通，1特需） |
| 29 | `bed_borrow_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 借床标志（0普通，1借床） |
| 30 | `bed_appointment_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 预约标志（0未被预约，1已预约） |
| 31 | `enabled_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 启用标志（0使用，1停用） |
| 32 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 33 | `created_at` | date | — | — | — | 否 | 否 | — | 创建时间 |
| 34 | `modified_at` | date | — | — | — | 否 | 否 | — | 最后修改日期时间 |
| 35 | `unit_price` | numeric | — | 10 | 2 | 否 | 否 | — | 收费项目价格 |
| 36 | `sys_soid` | character varying | 32 | — | — | 否 | 否 | — | 系统ID |
| 37 | `is_current` | numeric | — | 4 | 0 | 否 | 否 | 1 | 是否有效 |
| 38 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载日期 |
| 39 | `convert_infect_disease_bed_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 可转换感染性疾病床标志 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；39 列，主键 bed_service_id。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
