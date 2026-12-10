# dim_dept

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DIM |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dim_dept` |
| 对象类型 | TABLE |
| 表注释 | dim_科室(dept)_科室信息 |
| 字段数 | 67 |
| 主键 | `sys_soid`, `hosp_scope_soid`, `dept_no` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 是 | — | 医院代理键 |
| 2 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 3 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 4 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载日期 |
| 5 | `dept_key` | numeric | — | 19 | 0 | 否 | 是 | — | 科室代理键 |
| 6 | `dept_no` | character varying | 64 | — | — | 是 | 是 | — | 科室代码 |
| 7 | `dept_name` | character varying | 64 | — | — | 否 | 否 | — | 科室名称 |
| 8 | `stat_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 统计科室编码 |
| 9 | `stat_dept_name` | character varying | 64 | — | — | 否 | 否 | — | 统计科室名称 |
| 10 | `dept_lvl1_key` | numeric | — | 19 | 0 | 否 | 否 | — | 一级科室代理键 |
| 11 | `dept_lvl1_no` | character varying | 64 | — | — | 否 | 否 | — | 一级科室编码 |
| 12 | `dept_lvl1_name` | character varying | 64 | — | — | 否 | 否 | — | 一级科室名称 |
| 13 | `dept_lvl2_key` | numeric | — | 19 | 0 | 否 | 否 | — | 二级科室代理键 |
| 14 | `dept_lvl2_no` | character varying | 64 | — | — | 否 | 否 | — | 二级科室编码 |
| 15 | `dept_lvl2_name` | character varying | 64 | — | — | 否 | 否 | — | 二级科室名称 |
| 16 | `dept_lvl3_key` | numeric | — | 19 | 0 | 否 | 否 | — | 三级级科室代理键 |
| 17 | `dept_lvl3_no` | character varying | 64 | — | — | 否 | 否 | — | 三级科室编码 |
| 18 | `dept_lvl3_name` | character varying | 64 | — | — | 否 | 否 | — | 三级科室名称 |
| 19 | `dept_lvl4_key` | numeric | — | 19 | 0 | 否 | 否 | — | 四级级科室代理键 |
| 20 | `dept_lvl4_no` | character varying | 64 | — | — | 否 | 否 | — | 四级科室编码 |
| 21 | `dept_lvl4_name` | character varying | 64 | — | — | 否 | 否 | — | 四级科室名称 |
| 22 | `dept_lvl5_key` | numeric | — | 19 | 0 | 否 | 否 | — | 五级级科室代理键 |
| 23 | `dept_lvl5_no` | character varying | 64 | — | — | 否 | 否 | — | 五级科室编码 |
| 24 | `dept_lvl5_name` | character varying | 64 | — | — | 否 | 否 | — | 五级科室名称 |
| 25 | `dept_lvl6_key` | numeric | — | 19 | 0 | 否 | 否 | — | 六级级科室代理键 |
| 26 | `dept_lvl6_no` | character varying | 64 | — | — | 否 | 否 | — | 六级科室编码 |
| 27 | `dept_lvl6_name` | character varying | 64 | — | — | 否 | 否 | — | 六级科室名称 |
| 28 | `dept_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室类别代理键 |
| 29 | `dept_type_no` | character varying | 64 | — | — | 否 | 否 | — | 科室类别编码 |
| 30 | `dept_type_name` | character varying | 64 | — | — | 否 | 否 | — | 科室类别名称 |
| 31 | `hospital_name` | character varying | 64 | — | — | 否 | 否 | — | 医院名称 |
| 32 | `dept_level` | numeric | — | 19 | 0 | 否 | 否 | — | 科室层级 |
| 33 | `is_current` | numeric | — | 19 | 0 | 否 | 否 | — | 是否有效 |
| 34 | `outp_emergency_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 门急诊标志 |
| 35 | `outp_inp_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 门诊住院标志 |
| 36 | `oper_asmc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 日间手术开展标志 |
| 37 | `pre_diag_assay_dept_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 诊前化验科室标志 |
| 38 | `health_care_dept_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 保健科室标志 |
| 39 | `sys_id` | numeric | — | 19 | 0 | 否 | 否 | — | 所属系统ID |
| 40 | `dept_internal_surgical_key` | numeric | — | 19 | 0 | 否 | 否 | — | 内外科代理键 |
| 41 | `current_beds_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 开放床位数 |
| 42 | `outp_dept_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 门诊科室标志（1门诊科室 0非门诊科室） |
| 43 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 科室id |
| 44 | `abbname` | character varying | 64 | — | — | 否 | 否 | — | 科室别名 |
| 45 | `apnt_count_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 预约挂号日报科室统计标志 |
| 46 | `apnt_count_dept_name` | character varying | 64 | — | — | 否 | 否 | — | 预约挂号日报科室显示名称 |
| 47 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | ''::character varying | 系统SOID |
| 48 | `stat_standard_no` | character varying | 64 | — | — | 否 | 否 | — | 标准编码 |
| 49 | `stat_standard_name` | character varying | 128 | — | — | 否 | 否 | — | 标准名称 |
| 50 | `stat_standard_key` | numeric | — | 19 | 0 | 否 | 否 | — | 标准科室代理健 |
| 51 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院机构SOID |
| 52 | `source_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 原科室代码 |
| 53 | `bill_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 核算科室编码 |
| 54 | `bill_dept_name` | character varying | 128 | — | — | 否 | 否 | — | 核算科室名称 |
| 55 | `insur_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 医保科室编码 |
| 56 | `insur_dept_name` | character varying | 128 | — | — | 否 | 否 | — | 医保科室名称 |
| 57 | `group_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 集团标准科室编码(0级科室) |
| 58 | `group_dept_name` | character varying | 128 | — | — | 否 | 否 | — | 集团标准科室名称(0级科室) |
| 59 | `dept_enc_type_code` | character varying | 64 | — | — | 否 | 否 | — | 门诊就诊住院代码 |
| 60 | `dept_enc_type_no` | character varying | 64 | — | — | 否 | 否 | — | 门诊就诊住院编码 |
| 61 | `dept_enc_type_name` | character varying | 128 | — | — | 否 | 否 | — | 门诊就诊住院名称 |
| 62 | `paediatric_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 儿科标志 |
| 63 | `specialty_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 专科标志 |
| 64 | `specialty_disease_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 专病标志 |
| 65 | `tcm_dept_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 中医科室标志 |
| 66 | `dept_abbr` | character varying | 64 | — | — | 否 | 否 | — | 科室名称缩写 |
| 67 | `seq_no` | numeric | — | 64 | 0 | 否 | 否 | — | 排序号 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；67 列，主键 sys_soid, hosp_scope_soid, dept_no。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
