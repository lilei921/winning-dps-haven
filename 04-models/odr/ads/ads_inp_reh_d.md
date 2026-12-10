# ads_inp_reh_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_inp_reh_d` |
| 对象类型 | TABLE |
| 表注释 | ADS_康复医学(reh)_住院出院质量指标汇总 |
| 字段数 | 43 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院维度键 |
| 2 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间代理键（出院时间） |
| 3 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室维度键 |
| 4 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院范围标识 |
| 6 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统标识 |
| 7 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 |
| 8 | `gender_key` | numeric | — | 19 | 0 | 否 | 否 | — | 性别代理键 |
| 9 | `addr_province_key` | numeric | — | 19 | 0 | 否 | 否 | — | 地址-省代理键 |
| 10 | `addr_city_key` | numeric | — | 19 | 0 | 否 | 否 | — | 地址-市代理键 |
| 11 | `addr_county_key` | numeric | — | 19 | 0 | 否 | 否 | — | 地址-县代理键 |
| 12 | `medinsur_category_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医保类别代理键 |
| 13 | `current_medical_group_key` | numeric | — | 19 | 0 | 否 | 否 | — | 当前医疗组代理键 |
| 14 | `doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 当前床位医生代理键 |
| 15 | `ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 当前病区代理键 |
| 16 | `discharge_outcome_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院情况代理键 |
| 17 | `discharge_diag_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院诊断代理键 |
| 18 | `stroke_erh_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 接受早期康复介入的住院脑卒中出院人次 |
| 19 | `stroke_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 住院脑卒中出院人次 |
| 20 | `sci_erh_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 接受早期康复介入的住院脊髓损伤出院人次 |
| 21 | `sci_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 住院脊髓损伤出院人次 |
| 22 | `tka_erh_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 接受早期康复介入的住院髋膝关节置换术后出院人次 |
| 23 | `tka_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 住院髋膝关节置换术后出院人次 |
| 24 | `rhb_adl_improve_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | ADL改善的康复医学科出院人次 |
| 25 | `rhb_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 康复医学科出院人次 |
| 26 | `rhb_sci_adl_improve_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | ADL改善的康复医学科脊髓损伤出院人次 |
| 27 | `rhb_sci_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 康复医学科脊髓损伤出院人次 |
| 28 | `rhb_stroke_adl_improve_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | ADL改善的康复医学科脑卒中出院人次 |
| 29 | `rhb_stroke_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 康复医学科脑卒中出院人次 |
| 30 | `rhb_stroke_motor_assess_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 进行运动功能评定的康复医学科脑卒中出院人次 |
| 31 | `rhb_stroke_speech_assess_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 进行言语功能评定的康复医学科脑卒中出院人次 |
| 32 | `rhb_stroke_swallow_assess_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 进行吞咽功能评定的康复医学科脑卒中出院人次 |
| 33 | `rhb_sci_neuro_assess_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 进行神经功能评定的康复医学科脊髓损伤出院人次 |
| 34 | `rhb_tka_fn_assess_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 进行术后功能评定的康复医学科髋膝关节置换术后出院人次 |
| 35 | `rhb_tka_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 康复医学科髋膝关节置换术后出院人次 |
| 36 | `rhb_iv_infusion_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 接受静脉输液治疗的康复医学科出院人次 |
| 37 | `rhb_stroke_shoulder_pain_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 住院期间发生肩痛的康复医学科脑卒中出院人次 |
| 38 | `rhb_stroke_shoulder_prev_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 进行肩痛预防的康复医学科脑卒中出院人次 |
| 39 | `rhb_sci_uti_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 住院期间发生泌尿系感染的康复医学科脊髓损伤出院人次 |
| 40 | `rhb_sci_ngb_ic_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 进行间歇性导尿的康复医学科脊髓损伤神经源性膀胱出院人次 |
| 41 | `rhb_sci_ngb_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 康复医学科脊髓损伤神经源性膀胱出院人次 |
| 42 | `rhb_vte_occur_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 住院期间发生VTE的康复医学科出院人次 |
| 43 | `rhb_vte_proph_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 进行VTE规范预防的康复医学科出院人次 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；43 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
