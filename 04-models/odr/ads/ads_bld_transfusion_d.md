# ads_bld_transfusion_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_bld_transfusion_d` |
| 对象类型 | TABLE |
| 表注释 | ads_临床用血(bld)_输血执行 |
| 字段数 | 36 |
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
| 8 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 |
| 9 | `exec_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 执行科室代理键 |
| 10 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 患者所在科室代理键 |
| 11 | `ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 患者所在病区代理键 |
| 12 | `bld_tran_react_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 输血反应标志 |
| 13 | `bld_tran_rept_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 输血反应上报标志 |
| 14 | `volume_ml` | numeric | — | 19 | 0 | 否 | 否 | — | 输血量_毫升 |
| 15 | `volume_units` | numeric | — | 19 | 0 | 否 | 否 | — | 输血量_单位数 |
| 16 | `oper_pat_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术患者标志 |
| 17 | `oper_lvl1_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 一级手术标志 |
| 18 | `oper_lvl2_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 二级手术标志 |
| 19 | `oper_lvl3_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 三级手术标志 |
| 20 | `oper_lvl4_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 四级手术标志 |
| 21 | `autologous_bld_trans_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 自体输血标志 |
| 22 | `trans_scene_no` | character varying | 64 | — | — | 否 | 否 | — | 输血场景分类编码 术语或枚举：1:术中输血,2:病区用血,3:ICU 用血,4:急诊用血,5:门诊用血,6:产房/新生儿用血,7:介入手术室用血.. |
| 23 | `trans_scene_name` | character varying | 128 | — | — | 否 | 否 | — | 输血场景分类名称 |
| 24 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间代理键 |
| 25 | `bld_tran_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 输血人次 |
| 26 | `rbc_abscr_done_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 完成抗体筛检的红细胞类受血者人次 |
| 27 | `rbc_component_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 输注红细胞类成分受血者人次 |
| 28 | `whole_blood_units_qty` | numeric | — | 19 | 0 | 否 | 否 | 0 | 全血输血单位数 |
| 29 | `rbc_units_qty` | numeric | — | 19 | 0 | 否 | 否 | 0 | 红细胞输血单位数 |
| 30 | `whole_rbc_units_qty` | numeric | — | 19 | 0 | 否 | 否 | 0 | 全血加红细胞输血单位数 |
| 31 | `surg_pat_bld_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术患者用血标志，1=是，0=否 |
| 32 | `surg_pat_bld_units_qty` | numeric | — | 19 | 0 | 否 | 否 | 0 | 手术患者全血加红细胞输血单位数 |
| 33 | `surg12_bld_units_qty` | numeric | — | 19 | 0 | 否 | 否 | 0 | 一二级手术患者全血加红细胞输血单位数 |
| 34 | `surg34_bld_units_qty` | numeric | — | 19 | 0 | 否 | 否 | 0 | 三四级手术患者全血加红细胞输血单位数 |
| 35 | `surg_auto_bld_units_qty` | numeric | — | 19 | 0 | 否 | 否 | 0 | 手术患者自体输血全血加红细胞单位数 |
| 36 | `bld_adverse_report_qty` | numeric | — | 19 | 0 | 否 | 否 | 0 | 发生输血不良反应上报的输血记录数，按输血标识去重 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；36 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
