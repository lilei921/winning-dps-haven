# ads_inp_car_chd_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_inp_car_chd_d` |
| 对象类型 | TABLE |
| 表注释 | ADS_car(car)_心血管-先心病经导管介入治疗出院质控指标汇总表（关联住院就诊模型） |
| 字段数 | 22 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 2 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院维度键 |
| 3 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间代理键（出院日） |
| 4 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室维度键（分析维度-出院科室） |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院范围标识 |
| 6 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统标识 |
| 7 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 |
| 8 | `doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医生代理键 |
| 9 | `ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 病区代理键 |
| 10 | `current_medical_group_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗组代理键 |
| 11 | `discharge_outcome_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院情况代理键 |
| 12 | `discharge_diag_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院诊断代理键 |
| 13 | `car_chd_interv_succ_visit_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 先心病介入治疗成功出院人次（chd_flag=1 且 chd_success_flag=1） |
| 14 | `car_chd_interv_visit_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 行先心病介入治疗出院人次（chd_flag=1） |
| 15 | `car_chd_asd_vsd_post_sev_avb_visit_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | ASD/VSD介入后严重房室传导阻滞出院人次（chd_flag=1 且 asd_vsd_interv_flag=1 且 asd_vsd_post_severe_avb_flag=1） |
| 16 | `car_chd_asd_vsd_interv_visit_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 行ASD/VSD介入治疗出院人次（chd_flag=1 且 asd_vsd_interv_flag=1） |
| 17 | `car_chd_occluder_shift_embol_visit_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 先心病介入后封堵器移位或脱落出院人次（chd_flag=1 且 devi_flag=1） |
| 18 | `car_chd_hemolysis_visit_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 先心病介入后溶血出院人次（chd_flag=1 且 hemolysis_flag=1） |
| 19 | `car_chd_tamponade_visit_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 先心病介入后心脏压塞出院人次（chd_flag=1 且 chd_post_tamponade_flag=1） |
| 20 | `car_chd_transfusion_visit_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 先心病介入后输血出院人次（chd_flag=1 且 chd_post_transfusion_flag=1） |
| 21 | `car_chd_unplanned_reop_visit_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 先心病介入后非计划二次手术出院人次（chd_flag=1 且 chd_post_unplanned_reop_flag=1） |
| 22 | `car_chd_inp_death_visit_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 先心病介入后住院死亡出院人次（chd_flag=1 且 chd_inp_death_flag=1） |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；22 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
