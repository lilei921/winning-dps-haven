# ads_nur_inp_order_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_nur_inp_order_d` |
| 对象类型 | TABLE |
| 表注释 | ADS_护理(nur)_护理住院医嘱执行汇总表 |
| 字段数 | 41 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 2 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间代理键（医嘱执行日期） |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 4 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 当前科室代理键 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 6 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统SOID |
| 7 | `ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 当前病区代理键 |
| 8 | `order_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 医嘱执行数量-当日护理医嘱执行总数量(QUANTITY求和) |
| 9 | `order_case_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 医嘱覆盖患者数-当日有医嘱执行的患者去重数 |
| 10 | `special_care_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 特级护理床日数-当日特级护理患者占用床日数(FLAG=1时QUANTITY求和) |
| 11 | `level1_care_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 一级护理床日数-当日一级护理患者占用床日数(FLAG=1时QUANTITY求和) |
| 12 | `level2_care_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 二级护理床日数-当日二级护理患者占用床日数(FLAG=1时QUANTITY求和) |
| 13 | `level3_care_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 三级护理床日数-当日三级护理患者占用床日数(FLAG=1时QUANTITY求和) |
| 14 | `physical_restraint_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 身体约束医嘱执行数量-当日身体约束相关医嘱执行日数 |
| 15 | `cvc_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | CVC置管医嘱执行数量-当日CVC相关医嘱执行日数 |
| 16 | `picc_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | PICC置管医嘱执行数量-当日PICC相关医嘱执行日数 |
| 17 | `catheter_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 导尿管置管医嘱执行数量-当日导尿管相关医嘱执行日数 |
| 18 | `ventilator_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 呼吸机相关医嘱执行数量-当日呼吸机相关医嘱执行日数 |
| 19 | `tracheal_tube_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 气管插管医嘱执行数量-当日气管插管相关医嘱执行日数 |
| 20 | `gi_tube_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 胃肠减压医嘱执行数量-当日胃肠减压相关医嘱执行日数 |
| 21 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 是 | — | 就诊类型代理键 |
| 22 | `gender_key` | numeric | — | 19 | 0 | 否 | 是 | — | 性别代理键 |
| 23 | `addr_province_key` | numeric | — | 19 | 0 | 否 | 是 | — | 地址-省(自治区、直辖市)代理键 |
| 24 | `addr_city_key` | numeric | — | 19 | 0 | 否 | 是 | — | 地址-市(地区、州)代理键 |
| 25 | `addr_county_key` | numeric | — | 19 | 0 | 否 | 是 | — | 地址-县(区)代理键 |
| 26 | `medinsur_category_key` | numeric | — | 19 | 0 | 否 | 是 | — | 医保类别代理键 |
| 27 | `current_medical_group_key` | numeric | — | 19 | 0 | 否 | 是 | — | 当前医疗组代理键 |
| 28 | `doctor_key` | numeric | — | 19 | 0 | 否 | 是 | — | 当前床位医生代理键 |
| 29 | `discharge_outcome_key` | numeric | — | 19 | 0 | 否 | 是 | — | 出院情况代理键 |
| 30 | `discharge_diag_key` | numeric | — | 19 | 0 | 否 | 是 | — | 出院诊断代理键 |
| 31 | `tracheal_tube_day_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 气管导管留置总日数 |
| 32 | `gastro_catheter_day_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 胃肠导管留置总日数 |
| 33 | `urinary_catheter_day_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 导尿管累计使用天数 |
| 34 | `cvc_day_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | CVC留置总日数 |
| 35 | `picc_day_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | PICC留置总日数 |
| 36 | `ventilator_day_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 有创呼吸机累计使用天数 |
| 37 | `restraint_day_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 住院患者身体约束日数 |
| 38 | `special_care_day_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 特级护理患者占用床日数 |
| 39 | `level1_care_day_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 一级护理患者占用床日数 |
| 40 | `level2_care_day_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 二级护理患者占用床日数 |
| 41 | `level3_care_day_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 三级护理患者占用床日数 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；41 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
