# ads_nur_hai_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_nur_hai_d` |
| 对象类型 | TABLE |
| 表注释 | ADS_护理(nur)_护理相关院感汇总表 |
| 字段数 | 27 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 2 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间代理键（感染确认时间） |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 4 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 当前科室代理键 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 6 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统SOID |
| 7 | `ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 当前病区代理键 |
| 8 | `hai_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 院感报告数-当日院感报告总条目数 |
| 9 | `reported_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 已上报院感数-当日已上报的院感报告数 |
| 10 | `cauti_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 导尿管相关尿路感染数-当日CAUTI报告数(已上报) |
| 11 | `clabsi_cvc_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | CVC相关血流感染数-当日CLABSI-CVC报告数(已上报) |
| 12 | `clabsi_picc_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | PICC相关血流感染数-当日CLABSI-PICC报告数(已上报) |
| 13 | `vap_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 呼吸机相关肺炎数-当日VAP报告数(已上报) |
| 14 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 是 | — | 就诊类型代理键 |
| 15 | `gender_key` | numeric | — | 19 | 0 | 否 | 是 | — | 性别代理键 |
| 16 | `addr_province_key` | numeric | — | 19 | 0 | 否 | 是 | — | 地址-省(自治区、直辖市)代理键 |
| 17 | `addr_city_key` | numeric | — | 19 | 0 | 否 | 是 | — | 地址-市(地区、州)代理键 |
| 18 | `addr_county_key` | numeric | — | 19 | 0 | 否 | 是 | — | 地址-县(区)代理键 |
| 19 | `medinsur_category_key` | numeric | — | 19 | 0 | 否 | 是 | — | 医保类别代理键 |
| 20 | `current_medical_group_key` | numeric | — | 19 | 0 | 否 | 是 | — | 当前医疗组代理键 |
| 21 | `doctor_key` | numeric | — | 19 | 0 | 否 | 是 | — | 当前床位医生代理键 |
| 22 | `discharge_outcome_key` | numeric | — | 19 | 0 | 否 | 是 | — | 出院情况代理键 |
| 23 | `discharge_diag_key` | numeric | — | 19 | 0 | 否 | 是 | — | 出院诊断代理键 |
| 24 | `cauti_case_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 导尿管相关尿路感染例次数 |
| 25 | `clabsi_cvc_case_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | CVC相关血流感染例次数 |
| 26 | `clabsi_picc_case_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | PICC相关血流感染例次数 |
| 27 | `vap_case_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 呼吸机相关肺炎例次数 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；27 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
