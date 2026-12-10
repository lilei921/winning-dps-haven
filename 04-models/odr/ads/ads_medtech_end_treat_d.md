# ads_medtech_end_treat_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_medtech_end_treat_d` |
| 对象类型 | TABLE |
| 表注释 | ads_医技(medtech)_消化内镜治疗 |
| 字段数 | 29 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 2 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间维度键(操作时间) |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 4 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 执行科室代理键 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 6 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统SOID |
| 7 | `surgeon_key` | numeric | — | 19 | 0 | 否 | 否 | — | 手术医生维度键 |
| 8 | `procedure_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 操作类型维度键 |
| 9 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型维度键 |
| 10 | `gender_key` | numeric | — | 19 | 0 | 否 | 否 | — | 性别维度键 |
| 11 | `addr_province_key` | numeric | — | 19 | 0 | 否 | 否 | — | 省份地址维度键 |
| 12 | `addr_city_key` | numeric | — | 19 | 0 | 否 | 否 | — | 城市地址维度键 |
| 13 | `addr_county_key` | numeric | — | 19 | 0 | 否 | 否 | — | 区县地址维度键 |
| 14 | `current_medical_group_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗组维度键 |
| 15 | `doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医生维度键(就诊主治医生) |
| 16 | `ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 病区维度键 |
| 17 | `discharge_outcome_key` | numeric | — | 19 | 0 | 否 | 否 | — | 离院方式维度键 |
| 18 | `discharge_diag_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院诊断维度键 |
| 19 | `medinsur_category_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医保类别维度键 |
| 20 | `treat_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 内镜治疗例次数 |
| 21 | `ercp_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | ERCP总例次数 |
| 22 | `ercp_deep_can_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | ERCP选择性深插管成功例次数 |
| 23 | `ercp_stone_clr_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | ERCP胆总管结石清除总例次数 |
| 24 | `ercp_stone_ok_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | ERCP胆总管结石清除成功例次数 |
| 25 | `esd_early_ca_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 消化道早癌ESD总例次数 |
| 26 | `esd_r0_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | ESD完整切除例次数 |
| 27 | `eusfna_panc_mal_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 胰腺恶性肿瘤EUS-FNA例次数 |
| 28 | `eusfna_path_pos_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | EUS-FNA病理阳性例次数 |
| 29 | `endotech_level_key` | numeric | — | 4 | 0 | 否 | 否 | — | 内镜技术等级代理键 关联维度：DIM_ENDO_TECH_LEVEL |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；29 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
