# ads_oper_plst_surg_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_oper_plst_surg_d` |
| 对象类型 | TABLE |
| 表注释 | ads_手术(oper)_整形美容专业手术业务汇总 |
| 字段数 | 35 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院维度键 |
| 2 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间代理键（手术日期） |
| 3 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键 |
| 4 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院范围标识 |
| 6 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统标识 |
| 7 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 |
| 8 | `gender_key` | numeric | — | 19 | 0 | 否 | 否 | — | 性别代理键 |
| 9 | `addr_province_key` | numeric | — | 19 | 0 | 否 | 否 | — | 地址-省(自治区、直辖市)代理键 |
| 10 | `addr_city_key` | numeric | — | 19 | 0 | 否 | 否 | — | 地址-市(地区、州)代理键 |
| 11 | `addr_county_key` | numeric | — | 19 | 0 | 否 | 否 | — | 地址-县(区)代理键 |
| 12 | `medinsur_category_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医保类别代理键 |
| 13 | `current_medical_group_key` | numeric | — | 19 | 0 | 否 | 否 | — | 当前医疗组代理键 |
| 14 | `doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医生代理键 |
| 15 | `ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 当前病区代理键 |
| 16 | `discharge_outcome_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院情况代理键 |
| 17 | `discharge_diag_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院诊断代理键 |
| 18 | `surgeon_key` | numeric | — | 19 | 0 | 否 | 否 | — | 手术医师代理键 |
| 19 | `oper_key` | numeric | — | 19 | 0 | 否 | 否 | — | 手术代理键 |
| 20 | `oper_grade_key` | numeric | — | 19 | 0 | 否 | 否 | — | 手术级别代理键 |
| 21 | `ic1_abx_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 整形美容I类切口围手术期预防性抗生素使用例数 |
| 22 | `ic1_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 整形美容I类切口手术例数 |
| 23 | `ps_gra_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 整形美容手术切口甲级愈合例数 |
| 24 | `ps_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 整形美容手术例数 |
| 25 | `impl_ssi_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 假体植入术后30天内手术部位感染例数 |
| 26 | `impl_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 假体植入手术例数 |
| 27 | `hair_foll_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 毛发移植术后早期毛囊炎例数 |
| 28 | `hair_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 毛发移植术例次 |
| 29 | `blph_reop_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 重睑术后二次手术例数 |
| 30 | `blph_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 重睑术例数 |
| 31 | `vagt_rinj_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 阴道紧缩术后直肠损伤例数 |
| 32 | `vagt_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 阴道紧缩术例数 |
| 33 | `flap_vcrs_vcid_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 皮瓣移植术后48小时内识别血管危象例数 |
| 34 | `flap_vcrs_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 皮瓣移植术后血管危象例数 |
| 35 | `flap_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 皮瓣移植术例数 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；35 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
