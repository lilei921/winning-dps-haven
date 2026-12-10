# dws_inp_derm_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_inp_derm_d` |
| 对象类型 | TABLE |
| 表注释 | 皮肤科住院出院业务表 |
| 字段数 | 31 |
| 主键 | `sys_soid`, `encounter_id`, `hosp_scope_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构SOID (主键组成部分) |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID (主键组成部分) |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 (关联dim_hospital) |
| 4 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 5 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 6 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 7 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |
| 8 | `encounter_id` | character varying | 64 | — | — | 是 | 是 | — | 住院号 (业务主键) |
| 9 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 (患者唯一标识) |
| 10 | `full_name` | character varying | 128 | — | — | 否 | 否 | — | 患者姓名 (v3.0规范必备) |
| 11 | `mrn` | character varying | 64 | — | — | 否 | 否 | — | 病历号 (v3.0规范必备) |
| 12 | `admit_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 入院时间 (入院时间) |
| 13 | `discharge_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 出院时间 (主要统计时间) |
| 14 | `length_of_stay` | numeric | — | 10 | 0 | 否 | 否 | — | 住院天数 (住院天数) |
| 15 | `exec_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院科室代理键 (关联dim_dept) |
| 16 | `exec_dept_name` | character varying | 128 | — | — | 否 | 否 | — | 出院科室名称 |
| 17 | `derm_sle_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 系统性红斑狼疮标志 (1:是,0:否; 主要诊断∈{M32}) |
| 18 | `derm_le_isa2_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 两种及以上免疫抑制剂使用标志 (1:是,0:否; 免疫抑制剂品种≥2) |
| 19 | `derm_le_bio_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 生物制剂/小分子靶向药使用标志 (1:是,0:否; 目标生物制剂/靶向药处方存在) |
| 20 | `derm_dle_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 盘状红斑狼疮标志 (1:是,0:否; 主要诊断∈{L93.0}) |
| 21 | `derm_dle_bio_flag` | numeric | — | 4 | 0 | 否 | 否 | — | DLE生物制剂/小分子靶向药使用标志 (1:是,0:否; 目标生物制剂/靶向药处方存在) |
| 22 | `derm_psor_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 银屑病标志 (1:是,0:否; 主要诊断为银屑病) |
| 23 | `derm_psor_bio_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 银屑病生物制剂/靶向药使用标志 (1:是,0:否; 目标生物制剂/靶向药处方存在) |
| 24 | `derm_psor_trad_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 银屑病传统药物系统治疗标志 (1:是,0:否; 传统系统治疗药物处方存在) |
| 25 | `derm_psor_uv_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 银屑病紫外线治疗标志 (1:是,0:否; NB-UVB/PUVA/308nm光治疗存在) |
| 26 | `derm_syph_l_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 隐性梅毒标志 (1:是,0:否; 诊断∈{A53.0}) |
| 27 | `derm_syph_l_bpg_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 隐性梅毒苄星青霉素使用标志 (1:是,0:否; DERM_SYPH_L_FLAG=1 AND 苄星青霉素处方存在) |
| 28 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 29 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 30 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志 |
| 31 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；31 列，主键 sys_soid, encounter_id, hosp_scope_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
