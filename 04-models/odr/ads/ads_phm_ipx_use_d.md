# ads_phm_ipx_use_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_phm_ipx_use_d` |
| 对象类型 | TABLE |
| 表注释 | ads_药事管理(phm)_住院用药就诊汇总表 |
| 字段数 | 43 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 2 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间代理键（出院时间，无住院出院时间则取末次发药日） |
| 3 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键（门诊优先就诊科室/挂号科室，其次住院科室） |
| 4 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 6 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统SOID |
| 7 | `encounter_id` | character varying | 64 | — | — | 否 | 否 | — | 就诊标识（一行一次就诊，人均品种数分子的求和粒度） |
| 8 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 |
| 9 | `gender_key` | numeric | — | 19 | 0 | 否 | 否 | — | 性别代理键 |
| 10 | `addr_province_key` | numeric | — | 19 | 0 | 否 | 否 | — | 地址-省代理键 |
| 11 | `addr_city_key` | numeric | — | 19 | 0 | 否 | 否 | — | 地址-市代理键 |
| 12 | `addr_county_key` | numeric | — | 19 | 0 | 否 | 否 | — | 地址-县代理键 |
| 13 | `medinsur_category_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医保类别代理键 |
| 14 | `current_medical_group_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗组代理键（门诊无则0） |
| 15 | `doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 主治/就诊医生代理键（住院优先床位医生） |
| 16 | `ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 病区代理键（门诊无则0） |
| 17 | `discharge_outcome_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院结局代理键（门诊无则0） |
| 18 | `discharge_diag_key` | numeric | — | 19 | 0 | 否 | 否 | — | 诊断代理键（优先出院诊断） |
| 19 | `drug_medicine_variety_enc_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 单次就诊用药品种数（使用的全部药品按medicine_id去重） |
| 20 | `iv_drug_medicine_dcnc_enc_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 单次就诊静脉途径用药品种数（按medicine_id去重） |
| 21 | `ivf_volume_ml_enc_sum` | numeric | — | 19 | 4 | 否 | 否 | — | 单次就诊静脉输液体积合计(mL，ivf_flag=1) |
| 22 | `inp_ab_ddd_enc_sum` | numeric | — | 19 | 4 | 否 | 否 | — | 单次就诊抗菌药物DDD消耗合计(ab_flag=1) |
| 23 | `inp_ab_sp_ddd_enc_sum` | numeric | — | 19 | 4 | 否 | 否 | — | 单次就诊特殊使用级抗菌药物DDD消耗合计(ab_special_flag=1) |
| 24 | `ivf_qty_enc_sum` | numeric | — | 19 | 4 | 否 | 否 | — | 单次就诊静脉输液数量合计（ivf_flag=1，SUM(qty)） |
| 25 | `tcminj_use_enc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 单次就诊中药注射剂静脉输液标志（MAX(tcminj_flag)） |
| 26 | `abinj_use_enc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 单次就诊抗菌药物注射剂静脉输液标志（MAX(abinj_flag)） |
| 27 | `ppi_use_enc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 单次就诊质子泵抑制剂注射剂静脉使用标志（MAX(ppi_flag)） |
| 28 | `pn_use_enc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 单次就诊肠外营养使用标志（MAX(pn_flag)） |
| 29 | `pn_svp_use_enc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 单次就诊单瓶输注肠外营养标志（MAX(pn_svp_flag)） |
| 30 | `antiem_use_enc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 单次就诊止吐药注射剂静脉输液标志（MAX(antiem_flag)） |
| 31 | `gluco_use_enc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 单次就诊糖皮质激素静脉输液标志（MAX(gluco_flag)） |
| 32 | `erta_ddd_enc_sum` | numeric | — | 19 | 4 | 否 | 否 | — | 单次就诊厄他培南DDD合计（SUM(ddd_count) WHERE erta_flag=1） |
| 33 | `imip_ddd_enc_sum` | numeric | — | 19 | 4 | 否 | 否 | — | 单次就诊亚胺培南DDD合计（SUM(ddd_count) WHERE imip_flag=1） |
| 34 | `mero_ddd_enc_sum` | numeric | — | 19 | 4 | 否 | 否 | — | 单次就诊美罗培南DDD合计（SUM(ddd_count) WHERE mero_flag=1） |
| 35 | `biap_ddd_enc_sum` | numeric | — | 19 | 4 | 否 | 否 | — | 单次就诊比阿培南DDD合计（SUM(ddd_count) WHERE biap_flag=1） |
| 36 | `tige_ddd_enc_sum` | numeric | — | 19 | 4 | 否 | 否 | — | 单次就诊替加环素DDD合计（SUM(ddd_count) WHERE tige_flag=1） |
| 37 | `pn_svp_use_enc_qty` | numeric | — | 19 | 0 | 否 | 否 | — | HSI03035519 单瓶输注肠外营养出院人次 |
| 38 | `antiem_use_enc_qty` | numeric | — | 19 | 0 | 否 | 否 | — | HSI03035520 使用止吐药注射剂静脉输液出院人次 |
| 39 | `pn_use_enc_qty` | numeric | — | 19 | 0 | 否 | 否 | — | HSI03035518 使用肠外营养出院人次 |
| 40 | `tcminj_use_enc_qty` | numeric | — | 19 | 0 | 否 | 否 | — | HSI03035515 使用中药注射剂静脉输液出院人次 |
| 41 | `abinj_use_enc_qty` | numeric | — | 19 | 0 | 否 | 否 | — | HSI03035516 使用抗菌药物注射剂静脉输液出院人次 |
| 42 | `ppi_use_enc_qty` | numeric | — | 19 | 0 | 否 | 否 | — | HSI03035517 静脉使用质子泵抑制剂注射剂出院人次 |
| 43 | `em_gluco_use_enc_qty` | numeric | — | 19 | 0 | 否 | 否 | — | HSI03035521 急诊静脉用糖皮质激素人次 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；43 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
