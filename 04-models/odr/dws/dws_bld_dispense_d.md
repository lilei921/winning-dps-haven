# dws_bld_dispense_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_bld_dispense_d` |
| 对象类型 | TABLE |
| 表注释 | dws_输血(bld)_发血信息 |
| 字段数 | 53 |
| 主键 | `hosp_scope_soid`, `bld_dispense_id`, `sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键 |
| 2 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 3 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 4 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 5 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 6 | `enc_reg_seq_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊登记流水号 |
| 7 | `bld_dispense_id` | character varying | 64 | — | — | 是 | 是 | — | 发血标识，主键1 |
| 8 | `encounter_id` | character varying | 128 | — | — | 否 | 否 | — | 就诊标识 |
| 9 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 |
| 10 | `encounter_type_code` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型代码-97746 |
| 11 | `encounter_type_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型编码 |
| 12 | `encounter_type_name` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型名称 |
| 13 | `inp_med_record_no` | character varying | 64 | — | — | 否 | 否 | — | 住院号码 |
| 14 | `outp_med_record_no` | character varying | 64 | — | — | 否 | 否 | — | 门诊号码 |
| 15 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 |
| 16 | `bld_group_exam_rpt_no` | character varying | 64 | — | — | 否 | 否 | — | 报告单号 |
| 17 | `abo_bld_type_code` | character varying | 64 | — | — | 否 | 否 | — | ABO 血型 |
| 18 | `abo_bld_type_no` | character varying | 16 | — | — | 否 | 否 | — | ABO 血型编码 |
| 19 | `abo_bld_type_name` | character varying | 32 | — | — | 否 | 否 | — | ABO 血型名称 |
| 20 | `rhd_bld_type_code` | character varying | 64 | — | — | 否 | 否 | — | RH(D)血型 |
| 21 | `rhd_bld_type_no` | character varying | 32 | — | — | 否 | 否 | — | RH(D)血型编码 |
| 22 | `rhd_bld_type_name` | character varying | 64 | — | — | 否 | 否 | — | RH(D)血型名称 |
| 23 | `bld_donation_no` | character varying | 64 | — | — | 否 | 否 | — | 献血码 |
| 24 | `bld_component_no` | character varying | 64 | — | — | 否 | 否 | — | 成分码编码 |
| 25 | `bld_component_name` | character varying | 64 | — | — | 否 | 否 | — | 成分码名称（血类型名称） |
| 26 | `abo_recheck_code` | character varying | 32 | — | — | 否 | 否 | — | 血型复检代码 |
| 27 | `rhd_recheck_code` | character varying | 32 | — | — | 否 | 否 | — | RHD 复检代码 |
| 28 | `bld_crossmatching_test_desc` | character varying | 256 | — | — | 否 | 否 | — | 交叉配血实验结果 |
| 29 | `bld_crossmatching_test_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 交叉配血试验时间 |
| 30 | `test_by` | character varying | 64 | — | — | 否 | 否 | — | 实验人标识 |
| 31 | `test_by_no` | character varying | 64 | — | — | 否 | 否 | — | 实验人编码 |
| 32 | `test_by_name` | character varying | 128 | — | — | 否 | 否 | — | 实验人名称 |
| 33 | `bld_disp_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 发血时间 |
| 34 | `bld_disp_by_key` | numeric | — | 19 | 0 | 否 | 否 | — | 发血人代理键 |
| 35 | `bld_disp_by` | character varying | 64 | — | — | 否 | 否 | — | 发血人标识 |
| 36 | `bld_disp_by_no` | character varying | 64 | — | — | 否 | 否 | — | 发血人编码 |
| 37 | `bld_disp_by_name` | character varying | 128 | — | — | 否 | 否 | — | 发血人名称 |
| 38 | `bld_receive_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 领血时间 |
| 39 | `bld_receive_by` | character varying | 64 | — | — | 否 | 否 | — | 领血人标识 |
| 40 | `bld_receive_by_no` | character varying | 64 | — | — | 否 | 否 | — | 领血人编码 |
| 41 | `bld_receive_by_name` | character varying | 128 | — | — | 否 | 否 | — | 领血人名称 |
| 42 | `bld_dispense_vol` | numeric | — | 19 | 0 | 否 | 否 | — | 发血量_毫升 |
| 43 | `bld_dispense_vol_unit` | character varying | 64 | — | — | 否 | 否 | — | 发血量单位 |
| 44 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 45 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID，主键3 |
| 46 | `is_del` | integer | — | 32 | 0 | 否 | 否 | — | 逻辑删除 |
| 47 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建日期时间 |
| 48 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改日期时间 |
| 49 | `statistic_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 统计标志 |
| 50 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院机构SOID，主键2 |
| 51 | `bld_dispense_unit_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 发血单位量 |
| 52 | `blood_product_category` | character varying | 16 | — | — | 否 | 否 | — | 血品分类：全血、红细胞、血浆、其他；按 HDW 成分码映射 |
| 53 | `blood_product_category_rule_ver` | character varying | 32 | — | — | 否 | 否 | — | 血品分类成分码映射规则版本 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；53 列，主键 hosp_scope_soid, bld_dispense_id, sys_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
