# ads_phm_pdm_rev_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_phm_pdm_rev_d` |
| 对象类型 | TABLE |
| 表注释 | ads_药事管理(phm)_门急诊处方点评汇总表 |
| 字段数 | 22 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 2 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间代理键（点评时间） |
| 3 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊科室代理键 |
| 4 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 6 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统SOID |
| 7 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 |
| 8 | `gender_key` | numeric | — | 19 | 0 | 否 | 否 | — | 性别代理键 |
| 9 | `addr_province_key` | numeric | — | 19 | 0 | 否 | 否 | — | 地址-省代理键 |
| 10 | `addr_city_key` | numeric | — | 19 | 0 | 否 | 否 | — | 地址-市代理键 |
| 11 | `addr_county_key` | numeric | — | 19 | 0 | 否 | 否 | — | 地址-县代理键 |
| 12 | `medinsur_category_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医保类别代理键 |
| 13 | `doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊医生代理键 |
| 14 | `reviewer_doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 点评药师代理键 |
| 15 | `op_disp_rx_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 门诊发药处方张数 |
| 16 | `op_rev_rx_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 门诊处方点评数 |
| 17 | `op_rev_ok_rx_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 门诊合理处方点评数 |
| 18 | `emg_disp_rx_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 急诊发药处方张数 |
| 19 | `emg_rev_rx_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 急诊处方点评数 |
| 20 | `emg_rev_ok_rx_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 急诊合理处方点评数 |
| 21 | `op_rev_qual_rx_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 门诊合格处方点评数（天津口径合格率，qualified_flag=1） |
| 22 | `emg_rev_qual_rx_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 急诊合格处方点评数（天津口径合格率，qualified_flag=1） |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；22 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
