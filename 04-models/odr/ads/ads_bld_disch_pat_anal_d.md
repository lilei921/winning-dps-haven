# ads_bld_disch_pat_anal_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_bld_disch_pat_anal_d` |
| 对象类型 | TABLE |
| 表注释 | ads_临床用血(bld)_出院患者用血分析 |
| 字段数 | 37 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 2 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 |
| 3 | `gender_key` | numeric | — | 19 | 0 | 否 | 否 | — | 性别代理健 |
| 4 | `addr_province_key` | numeric | — | 19 | 0 | 否 | 否 | — | 地址-省(自治区、直辖市)代理键 |
| 5 | `addr_city_key` | numeric | — | 19 | 0 | 否 | 否 | — | 地址-市(地区、州)代理键 |
| 6 | `addr_county_key` | numeric | — | 19 | 0 | 否 | 否 | — | 地址-县(区)代理键 |
| 7 | `age` | numeric | — | 4 | 0 | 否 | 否 | — | 就诊时年龄 |
| 8 | `age_unit` | character varying | 16 | — | — | 否 | 否 | — | 就诊时年龄单位 |
| 9 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键 |
| 10 | `current_medical_group_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗组代理键 |
| 11 | `doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医生代理键 |
| 12 | `ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 病区代理键 |
| 13 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间代理键 |
| 14 | `discharge_outcome_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院情况代理键 |
| 15 | `outp_diag_key` | numeric | — | 19 | 0 | 否 | 否 | — | 门诊诊断代理键 |
| 16 | `admitted_diag_key` | numeric | — | 19 | 0 | 否 | 否 | — | 入院诊断代理键 |
| 17 | `discharge_diag_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院诊断代理键 |
| 18 | `clinical_pathway_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 临床路径标志 |
| 19 | `armymen_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 军人标志 |
| 20 | `oper_pat_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术患者标志 |
| 21 | `baby_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 婴儿标志0-非婴儿1-婴儿 |
| 22 | `discharge_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 出院人次 |
| 23 | `inp_day_count` | numeric | — | 19 | 1 | 否 | 否 | — | 住院天数 |
| 24 | `volume_ml` | numeric | — | 19 | 0 | 否 | 否 | — | 输血量_毫升 |
| 25 | `volume_units` | numeric | — | 19 | 0 | 否 | 否 | — | 输血量_单位数 |
| 26 | `autologous_volume_ml` | numeric | — | 19 | 0 | 否 | 否 | — | 自体血输血量_毫升 |
| 27 | `autologous_volume_units` | numeric | — | 19 | 0 | 否 | 否 | — | 自体血输血量_单位数 |
| 28 | `allogeneic_volume_ml` | numeric | — | 19 | 0 | 否 | 否 | — | 异体血输血量_毫升 |
| 29 | `allogeneic_volume_units` | numeric | — | 19 | 0 | 否 | 否 | — | 异体血输血量_单位数 |
| 30 | `hosp_scope_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院机构soid |
| 31 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 32 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统SOID |
| 33 | `is_del` | integer | — | 32 | 0 | 否 | 否 | — | 逻辑删除0:否1:是 |
| 34 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 35 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改日期时间 |
| 36 | `disch_whole_rbc_units_qty` | numeric | — | 19 | 0 | 否 | 否 | 0 | 按出院日期及既有出院维度归集的全血加红细胞输血单位数 |
| 37 | `blood_product_category_rule_ver` | character varying | 32 | — | — | 否 | 否 | — | 血品分类成分码映射规则版本 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；37 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
