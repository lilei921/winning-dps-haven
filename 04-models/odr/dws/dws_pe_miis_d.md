# dws_pe_miis_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_pe_miis_d` |
| 对象类型 | TABLE |
| 表注释 | dws_体检(pe)_体检检查 |
| 字段数 | 27 |
| 主键 | `sys_soid`, `hosp_scope_soid`, `pe_exam_id` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构SOID，主键组成部分 (★在原有模型基础上扩充) |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID，主键组成部分 |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键，关联dim_hospital |
| 4 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 5 | `hospital_name` | character varying | 128 | — | — | 否 | 否 | — | 医院名称，★在原有模型基础上扩充 |
| 6 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳，★在原有模型基础上扩充 |
| 7 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源，★在原有模型基础上扩充 |
| 8 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志，0:否,1:是 |
| 9 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间，★在原有模型基础上扩充 |
| 10 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间，★在原有模型基础上扩充 |
| 11 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 12 | `pe_exam_id` | character varying | 64 | — | — | 是 | 是 | — | 体检检查ID，业务主键 (★在原有模型基础上扩充) |
| 13 | `pe_encounter_id` | character varying | 64 | — | — | 否 | 否 | — | 体检就诊ID，关联 DWS_PE_ENCOUNTER_D (★在原有模型基础上扩充) |
| 14 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识，★在原有模型基础上扩充 |
| 15 | `exam_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 检查科室代理键，关联dim_dept (★在原有模型基础上扩充) |
| 16 | `exam_dept_id` | character varying | 64 | — | — | 否 | 否 | — | 检查科室标识，★在原有模型基础上扩充 |
| 17 | `exam_dept_name` | character varying | 128 | — | — | 否 | 否 | — | 检查科室名称，★在原有模型基础上扩充 |
| 18 | `exam_completed_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 检查完成时间，主要统计时间 (★在原有模型基础上扩充) |
| 19 | `exam_item_id` | character varying | 64 | — | — | 否 | 否 | — | 检查项目标识，★在原有模型基础上扩充 |
| 20 | `exam_item_name` | character varying | 128 | — | — | 否 | 否 | — | 检查项目名称，★在原有模型基础上扩充 |
| 21 | `exam_category_code` | character varying | 32 | — | — | 否 | 否 | — | 检查类别代码，如：超声、放射等 (★在原有模型基础上扩充) |
| 22 | `exam_site_code` | character varying | 32 | — | — | 否 | 否 | — | 检查部位代码，★在原有模型基础上扩充 |
| 23 | `exam_site_name` | character varying | 128 | — | — | 否 | 否 | — | 检查部位名称，★在原有模型基础上扩充 |
| 24 | `ultrasound_exam_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 超声检查标志，1:是,0:否 (★在原有模型基础上扩充) |
| 25 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院soid |
| 26 | `exam_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 检查科室代码 |
| 27 | `exam_item_no` | character varying | 64 | — | — | 否 | 否 | — | 检查项目编码 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；27 列，主键 sys_soid, hosp_scope_soid, pe_exam_id。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
