# ads_inp_car_hf_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_inp_car_hf_d` |
| 对象类型 | TABLE |
| 表注释 | ADS_car(car)_心血管-心力衰竭汇总表（关联住院就诊模型） |
| 字段数 | 26 |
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
| 13 | `car_hf_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 心力衰竭出院患者人数（hf_flag=1 且有效出院，按 person_id 去重） |
| 14 | `car_hf_visit_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 心力衰竭出院人次（hf_flag=1 的住院就诊例次） |
| 15 | `car_hf_np24h_visit_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 入院24小时内进行利钠肽检测的心力衰竭出院人次（np_24h_flag=1） |
| 16 | `car_hf_ucg48h_visit_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 入院48小时内进行超声心动图检查的心力衰竭出院人次（ucg_48h_flag=1） |
| 17 | `car_hf_vol_overload_visit_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 心力衰竭伴容量超负荷出院人次（vol_overload_flag=1） |
| 18 | `car_hf_vol_overload_diuretic_visit_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 住院期间接受利尿剂治疗的心力衰竭伴容量超负荷出院人次（vol_overload_flag=1 且 diuretic_flag=1） |
| 19 | `car_hf_dis_acei_arb_arni_visit_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 出院使用ACEI或ARB或ARNI的心力衰竭出院人次（dis_acei_arb_arni_flag=1 或分项出院药标志组合） |
| 20 | `car_hf_dis_bb_visit_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 出院使用β受体阻滞剂的心力衰竭出院人次（dis_bb_hf_flag=1） |
| 21 | `car_hf_dis_mra_visit_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 出院使用醛固酮受体拮抗剂的心力衰竭出院人次（dis_mra_flag=1） |
| 22 | `car_hf_inp_crt_visit_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 住院期间给予CRT治疗的心力衰竭出院人次（inp_crt_flag=1） |
| 23 | `car_hf_inhosp_death_visit_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 住院期间死亡的心力衰竭出院人次（hf_death_flag=1 或 hf_disch_death_flag=1） |
| 24 | `car_hf_fu30d_visit_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 出院30天随访的心力衰竭出院人次（fu_30d_flag=1） |
| 25 | `car_hf_readmit30d_hf_visit_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 出院后30天内因心力衰竭再入院的心力衰竭出院人次（hf_readmit_30d_flag=1） |
| 26 | `car_hf_dth30d_after_dc_visit_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 出院后30天内死亡的心力衰竭出院人次（dth_30d_dis_hf_flag=1） |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；26 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
