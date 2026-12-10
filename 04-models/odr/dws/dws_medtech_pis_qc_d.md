# dws_medtech_pis_qc_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_medtech_pis_qc_d` |
| 对象类型 | TABLE |
| 表注释 | dws_医技(medtech)_病理质控质评明细 |
| 字段数 | 44 |
| 主键 | `sys_soid`, `hosp_scope_soid`, `qc_id` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构范围SOID |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 4 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 6 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 7 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 8 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志 0:否,1:是 |
| 9 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 10 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |
| 11 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 12 | `qc_id` | character varying | 64 | — | — | 是 | 是 | — | 病理质控/质评标识 |
| 13 | `pis_specimen_id` | character varying | 64 | — | — | 否 | 否 | — | 病理标本标识 |
| 14 | `pis_slide_id` | character varying | 64 | — | — | 否 | 否 | — | 病理切片标识 |
| 15 | `medtech_ris_pathol_exam_id` | character varying | 64 | — | — | 否 | 否 | — | 病理检查标识 |
| 16 | `encounter_id` | character varying | 64 | — | — | 否 | 否 | — | 就诊标识 |
| 17 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 |
| 18 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键 |
| 19 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 科室标识 |
| 20 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 科室编码 |
| 21 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 科室名称 |
| 22 | `qc_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 质控类型代理键 |
| 23 | `qc_type_code` | character varying | 64 | — | — | 否 | 否 | — | 质控类型代码 |
| 24 | `qc_type_no` | character varying | 64 | — | — | 否 | 否 | — | 质控类型编码 |
| 25 | `qc_type_name` | character varying | 128 | — | — | 否 | 否 | — | 质控类型名称 |
| 26 | `pathol_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 病理类型代理键 |
| 27 | `pathol_type_code` | character varying | 64 | — | — | 否 | 否 | — | 病理类型代码 |
| 28 | `pathol_type_no` | character varying | 64 | — | — | 否 | 否 | — | 病理类型编码 |
| 29 | `pathol_type_name` | character varying | 128 | — | — | 否 | 否 | — | 病理类型名称 |
| 30 | `stain_method_key` | numeric | — | 19 | 0 | 否 | 否 | — | 染色方式代理键 |
| 31 | `stain_method_code` | character varying | 64 | — | — | 否 | 否 | — | 染色方式代码 |
| 32 | `stain_method_no` | character varying | 64 | — | — | 否 | 否 | — | 染色方式编码 |
| 33 | `stain_method_name` | character varying | 128 | — | — | 否 | 否 | — | 染色方式名称 |
| 34 | `complete_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 质评/质控完成时间 |
| 35 | `qc_result_code` | character varying | 64 | — | — | 否 | 否 | — | 质控结果代码 |
| 36 | `qc_result_no` | character varying | 64 | — | — | 否 | 否 | — | 质控结果编码 |
| 37 | `qc_result_name` | character varying | 128 | — | — | 否 | 否 | — | 质控结果名称 |
| 38 | `eqa_type_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 室间质评类型标志 1:是,0:否 |
| 39 | `spot_check_type_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 抽查复核类型标志 1:是,0:否 |
| 40 | `ihc_stain_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 免疫组化染色标志 1:是,0:否 |
| 41 | `mol_type_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 分子病理类型标志 1:是,0:否 |
| 42 | `cyto_type_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 细胞病理类型标志 1:是,0:否 |
| 43 | `eqa_pass_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 室间质评合格标志 1:是,0:否 |
| 44 | `qc_concordant_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 质控诊断符合标志 1:是,0:否 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；44 列，主键 sys_soid, hosp_scope_soid, qc_id。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
