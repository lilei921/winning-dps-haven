# ads_mahp_mra_fp_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_mahp_mra_fp_d` |
| 对象类型 | TABLE |
| 表注释 | ADS_住院(inp)_病案首页口径前置汇总表 |
| 字段数 | 27 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 是 | — | 医院维度键 |
| 2 | `time_key` | timestamp without time zone | — | — | — | 否 | 是 | — | 时间代理键（出院） |
| 3 | `dept_key` | numeric | — | 19 | 0 | 否 | 是 | — | 科室代理键（住院当前科室） |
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
| 14 | `doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 当前床位医生代理键 |
| 15 | `ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 当前病区代理键 |
| 16 | `discharge_outcome_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院情况代理键 |
| 17 | `discharge_diag_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院诊断代理键 |
| 18 | `mra_archived_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 归档病案数 |
| 19 | `fp_fill_comp_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 首页必填项目完整填报的病历份数 |
| 20 | `fp_excellent_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 病案首页数据质量优秀的病历数 |
| 22 | `fp_upload_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 上传首页数据的病历数 |
| 23 | `odx_corr_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 其他诊断填写完整正确的病历数 |
| 24 | `odxcd_corr_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 其他诊断编码正确的病历数 |
| 25 | `surgop_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 有手术及操作记录的病历数 |
| 26 | `surgop_cd_corr_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 手术及操作编码正确的病历数 |
| 27 | `fp_required_total_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 首页必填项目总数 |
| 28 | `fp_required_filled_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 病案首页已填报的必填项目数 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；27 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
