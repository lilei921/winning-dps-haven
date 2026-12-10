# ads_bld_sample_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_bld_sample_d` |
| 对象类型 | TABLE |
| 表注释 | ads_输血(bld)_临床用血标本 |
| 字段数 | 26 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 2 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构 |
| 3 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 4 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统来源 |
| 5 | `hosp_scope_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院机构soid |
| 6 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 抽取时间 |
| 7 | `is_del` | integer | — | 32 | 0 | 否 | 否 | — | 逻辑删除 |
| 8 | `ref_inst_code` | character varying | 64 | — | — | 否 | 否 | — | 送检机构代码 |
| 9 | `test_inst_code` | character varying | 64 | — | — | 否 | 否 | — | 检验机构代码 |
| 10 | `gender_key` | numeric | — | 19 | 0 | 否 | 否 | — | 性别代理键 |
| 11 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 |
| 12 | `req_ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 申请病区代理键 |
| 13 | `req_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 申请科室代理键 |
| 14 | `req_doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 申请医生代理键 |
| 15 | `specimen_key` | numeric | — | 19 | 0 | 否 | 否 | — | 标本种类代理键 |
| 16 | `specimen_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 标本大类代理键 |
| 17 | `exec_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 执行科室代理键 |
| 18 | `recheck_abo_rhd_flag` | numeric | — | 4 | 0 | 否 | 否 | — | ABO+RhD复查标志 |
| 19 | `recheck_abo_rhd_ok_flag` | numeric | — | 4 | 0 | 否 | 否 | — | ABO+RhD复查合格标志 |
| 20 | `recip_spec_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 受血者血液标本标志 |
| 21 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间代理键 |
| 22 | `cm_outsrc_spec_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 外送交叉配血标本数 |
| 23 | `cm_spec_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 交叉配血接收标本数 |
| 24 | `specimen_collect_qty` | numeric | — | 19 | 0 | 否 | 否 | — | HSI08080639 血样采集数 |
| 25 | `recheck_abo_rhd_spec_qty` | numeric | — | 19 | 0 | 否 | 否 | — | HSI08080638 受血者标本血型复查数 |
| 26 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；26 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
