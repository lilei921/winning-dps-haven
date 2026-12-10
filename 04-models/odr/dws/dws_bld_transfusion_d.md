# dws_bld_transfusion_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_bld_transfusion_d` |
| 对象类型 | TABLE |
| 表注释 | dws_临床用血(bld)_输血执行 |
| 字段数 | 75 |
| 主键 | `sys_soid`, `bld_tranfusion_id`, `hosp_scope_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 2 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 3 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 4 | `encounter_type_id` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型标识 |
| 5 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 6 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构 |
| 7 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 8 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统来源，主键2 |
| 9 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院机构soid，主键2 |
| 10 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 抽取时间 |
| 11 | `is_del` | integer | — | 32 | 0 | 否 | 否 | — | 逻辑删除 |
| 12 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 13 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 修改时间 |
| 14 | `encounter_id` | character varying | 64 | — | — | 否 | 否 | — | 就诊标识 |
| 15 | `inp_med_record_no` | character varying | 64 | — | — | 否 | 否 | — | 住院号码 |
| 16 | `outp_med_record_no` | character varying | 64 | — | — | 否 | 否 | — | 门诊号码 |
| 17 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 |
| 18 | `surg_exec_id` | character varying | 64 | — | — | 否 | 否 | — | 手术执行记录标识 |
| 19 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 |
| 20 | `encounter_type_code` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型代码 |
| 21 | `encounter_type_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型编码 |
| 22 | `encounter_type_name` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型名称 |
| 23 | `exec_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 执行科室代理键 |
| 24 | `exec_dept_id` | character varying | 64 | — | — | 否 | 否 | — | 执行科室标识 |
| 25 | `exec_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 执行科室编码 |
| 26 | `exec_dept_name` | character varying | 128 | — | — | 否 | 否 | — | 执行科室名称 |
| 27 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 患者所在科室代理键 |
| 28 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 患者所在科室标识 |
| 29 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 患者所在科室编码 |
| 30 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 患者所在科室名称 |
| 31 | `ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 患者所在病区代理键 |
| 32 | `ward_id` | character varying | 64 | — | — | 否 | 否 | — | 患者所在病区标识 |
| 33 | `ward_no` | character varying | 64 | — | — | 否 | 否 | — | 患者所在病区编码 |
| 34 | `ward_name` | character varying | 128 | — | — | 否 | 否 | — | 患者所在病区名称 |
| 35 | `bld_tranfusion_by_key` | numeric | — | 19 | 0 | 否 | 否 | — | 输血人代理键 |
| 36 | `bld_tranfusion_by` | character varying | 64 | — | — | 否 | 否 | — | 输血人标识 |
| 37 | `bld_tranfusion_by_no` | character varying | 64 | — | — | 否 | 否 | — | 输血人编码 |
| 38 | `bld_tranfusion_by_name` | character varying | 128 | — | — | 否 | 否 | — | 输血人名称 |
| 39 | `bld_tranfusion_check_by` | character varying | 64 | — | — | 否 | 否 | — | 输血核对人代码 |
| 40 | `bld_tranfusion_check_by_no` | character varying | 64 | — | — | 否 | 否 | — | 输血核对人编码 |
| 41 | `bld_tranfusion_check_by_name` | character varying | 128 | — | — | 否 | 否 | — | 输血核对人名称 |
| 42 | `bld_tranfusion_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 输血开始时间 |
| 43 | `bld_tranfusion_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 输血结束时间 |
| 44 | `bld_tranfusion_status` | character varying | 32 | — | — | 否 | 否 | — | 输血状态 |
| 45 | `bld_tranfusion_status_no` | character varying | 32 | — | — | 否 | 否 | — | 输血状态编码 |
| 46 | `bld_bags_barcode_no` | character varying | 64 | — | — | 否 | 否 | — | 血袋编码 |
| 47 | `bld_tran_react_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 输血反应发生时间 |
| 48 | `bld_tran_react_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 输血反应标志 |
| 49 | `bld_tran_rept_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 输血反应上报标志 |
| 50 | `abo_bld_type_code` | character varying | 64 | — | — | 否 | 否 | — | ABO血型 |
| 51 | `abo_bld_type_no` | character varying | 64 | — | — | 否 | 否 | — | ABO血型编码 |
| 52 | `abo_bld_type_name` | character varying | 128 | — | — | 否 | 否 | — | ABO血型名称 |
| 53 | `rhd_bld_type_code` | character varying | 64 | — | — | 否 | 否 | — | RH(D)血型 |
| 54 | `rhd_bld_type_no` | character varying | 64 | — | — | 否 | 否 | — | RH(D)血型编码 |
| 55 | `rhd_bld_type_name` | character varying | 128 | — | — | 否 | 否 | — | RH(D)血型名称 |
| 56 | `bld_donation_no` | character varying | 64 | — | — | 否 | 否 | — | 献血码 |
| 57 | `bld_component_no` | character varying | 64 | — | — | 否 | 否 | — | 成分码 |
| 58 | `bld_component_name` | character varying | 64 | — | — | 否 | 否 | — | 成分码名称（血类型名称） |
| 59 | `volume_ml` | numeric | — | 19 | 0 | 否 | 否 | — | 输血量_毫升 |
| 60 | `volume_units` | numeric | — | 19 | 0 | 否 | 否 | — | 输血量_单位数 |
| 61 | `oper_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 手术开始时间 |
| 62 | `oper_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 手术结束时间 |
| 63 | `oper_pat_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术患者标志 |
| 64 | `oper_lvl1_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 一级手术标志 |
| 65 | `oper_lvl2_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 二级手术标志 |
| 66 | `oper_lvl3_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 三级手术标志 |
| 67 | `oper_lvl4_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 四级手术标志 |
| 68 | `autologous_bld_trans_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 自体输血标志 |
| 69 | `trans_scene_no` | character varying | 64 | — | — | 否 | 否 | — | 输血场景分类编码 术语或枚举：1:术中输血,2:病区用血,3:ICU 用血,4:急诊用血,5:门诊用血,6:产房/新生儿用血,7:介入手术室用血 |
| 70 | `trans_scene_name` | character varying | 128 | — | — | 否 | 否 | — | 输血场景分类名称 |
| 71 | `bld_tranfusion_id` | character varying | 64 | — | — | 是 | 是 | — | 输血标识 |
| 72 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间代理键 |
| 73 | `blood_product_category` | character varying | 16 | — | — | 否 | 否 | — | 血品分类：全血、红细胞、血浆、其他；按 HDW 成分码映射 |
| 74 | `rbc_component_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 红细胞类成分标志；1:是,0:否；DICT物化：DICT_BLOOD_PRODUCT.血品分类 ∈ {红细胞} |
| 75 | `abscr_done_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 输血前抗体筛检完成标志；1:是,0:否；TAG物化：受血者在输血前已完成不规则抗体筛检 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；75 列，主键 sys_soid, bld_tranfusion_id, hosp_scope_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
