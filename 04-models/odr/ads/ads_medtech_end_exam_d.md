# ads_medtech_end_exam_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_medtech_end_exam_d` |
| 对象类型 | TABLE |
| 表注释 | ads_医技(medtech)_消化内镜检查执行 |
| 字段数 | 43 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 2 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间维度键(检查时间) |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 4 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 执行科室代理键 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 6 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统SOID |
| 7 | `req_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 开单科室维度键 |
| 8 | `exam_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 检查类型维度键 |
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
| 20 | `exam_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 内镜检查人次数 |
| 21 | `colo_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 结肠镜检查例次数 |
| 22 | `ugi_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 上消化道内镜检查例次数 |
| 23 | `eus_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | EUS检查例次数 |
| 24 | `mcce_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 磁控胶囊胃镜检查例次数 |
| 25 | `ugi_complete_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 上消化道内镜检查完整例次数 |
| 26 | `bowel_good_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 肠道准备优良例次数 |
| 27 | `cecum_reached_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 到达盲肠例次数 |
| 28 | `wd_6min_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 退镜时间>=6分钟例次数 |
| 29 | `eus_complete_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | EUS检查完整例次数 |
| 30 | `mcce_complete_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 磁控胶囊胃镜检查完整例次数 |
| 31 | `sev_comp_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 严重并发症例次数 |
| 32 | `ugi_early_ec_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 早期食管癌患者数 |
| 33 | `ugi_ec_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 食管癌患者总数 |
| 34 | `ugi_early_gc_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 早期胃癌患者数 |
| 35 | `ugi_gc_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 胃癌患者总数 |
| 36 | `colo_adenoma_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 结直肠腺瘤患者数 |
| 37 | `colo_early_crc_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 早期结直肠癌患者数 |
| 38 | `colo_crc_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 结直肠癌患者总数 |
| 39 | `endo_l3_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 三级消化内镜诊疗技术例次数 |
| 40 | `endo_l4_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 四级消化内镜诊疗技术例次数 |
| 41 | `endotech_level_key` | numeric | — | 4 | 0 | 否 | 否 | — | 内镜技术等级代理键 关联维度：DIM_ENDO_TECH_LEVEL |
| 42 | `gie_exam_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 胃肠镜检查例数 |
| 43 | `gie_painless_anes_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 无痛胃肠镜检查例数 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；43 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
