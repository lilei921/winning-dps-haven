# dws_inp_car_hf_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_inp_car_hf_d` |
| 对象类型 | TABLE |
| 表注释 | dws_住院诊疗(inp)_心力衰竭日粒度业务表 |
| 字段数 | 53 |
| 主键 | `encounter_id`, `sys_soid`, `hosp_scope_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构SOID |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 4 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 6 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 7 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 8 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志 |
| 9 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 10 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |
| 11 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 12 | `encounter_id` | character varying | 64 | — | — | 是 | 是 | — | 就诊标识 |
| 13 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 |
| 14 | `pat_age` | numeric | — | 4 | 0 | 否 | 否 | — | 患者年龄 |
| 15 | `pat_gender` | character varying | 16 | — | — | 否 | 否 | — | 患者性别 |
| 16 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 |
| 17 | `encounter_type_code` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型代码 |
| 18 | `encounter_type_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型编码 |
| 19 | `encounter_type_name` | character varying | 128 | — | — | 否 | 否 | — | 就诊类型名称 |
| 20 | `admit_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 入院科室代理键 |
| 21 | `admit_dept_id` | character varying | 64 | — | — | 否 | 否 | — | 入院科室标识 |
| 22 | `admit_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 入院科室编码 |
| 23 | `admit_dept_name` | character varying | 128 | — | — | 否 | 否 | — | 入院科室名称 |
| 24 | `disch_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院科室代理键 |
| 25 | `disch_dept_id` | character varying | 64 | — | — | 否 | 否 | — | 出院科室标识 |
| 26 | `disch_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 出院科室编码 |
| 27 | `disch_dept_name` | character varying | 128 | — | — | 否 | 否 | — | 出院科室名称 |
| 28 | `attending_doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 主治医生代理键 |
| 29 | `attending_doctor_id` | character varying | 64 | — | — | 否 | 否 | — | 主治医生标识 |
| 30 | `attending_doctor_no` | character varying | 64 | — | — | 否 | 否 | — | 主治医生工号 |
| 31 | `attending_doctor_name` | character varying | 128 | — | — | 否 | 否 | — | 主治医生姓名 |
| 32 | `primary_diag_key` | numeric | — | 19 | 0 | 否 | 否 | — | 主诊断代理键 |
| 33 | `primary_diag_code` | character varying | 64 | — | — | 否 | 否 | — | 主诊断代码 |
| 34 | `primary_diag_name` | character varying | 256 | — | — | 否 | 否 | — | 主诊断名称 |
| 35 | `admit_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 入院时间 |
| 36 | `discharge_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 出院时间 |
| 37 | `death_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 死亡时间 |
| 38 | `hf_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 心力衰竭标志 |
| 39 | `np_24h_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 入院24小时内利钠肽检测完成标志 |
| 40 | `ucg_48h_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 入院48小时内超声心动图检查完成标志 |
| 41 | `vol_overload_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 容量超负荷标志 |
| 42 | `diuretic_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 住院期间利尿剂治疗标志 |
| 43 | `dis_bb_hf_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 出院β受体阻滞剂使用标志（HF） |
| 44 | `dis_mra_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 出院醛固酮受体拮抗剂使用标志 |
| 45 | `fu_30d_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 出院30天随访完成标志 |
| 46 | `hf_readmit_30d_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 出院30天内因心力衰竭再入院标志 |
| 47 | `dth_30d_dis_hf_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 出院后30天内死亡标志 |
| 48 | `hf_acei_dc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 出院acei使用标志 |
| 49 | `hf_arb_dc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 出院arb使用标志 |
| 50 | `hf_death_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 住院死亡标志 |
| 51 | `hf_disch_death_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 出院方式为死亡标志 |
| 52 | `hf_arni_dc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 出院ARNI使用标志（1是/0否） |
| 53 | `inp_crt_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 住院期间实施CRT（心脏再同步化治疗）标志（1是/0否） |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；53 列，主键 encounter_id, sys_soid, hosp_scope_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
