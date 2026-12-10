# dws_medtech_pis_slide_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_medtech_pis_slide_d` |
| 对象类型 | TABLE |
| 表注释 | dws_医技(medtech)_病理切片 |
| 字段数 | 46 |
| 主键 | `pis_slide_id`, `pis_specimen_id`, `hosp_scope_soid`, `sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院机构soid 业务主键3 |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID 业务主键4 |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 4 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 6 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 7 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 8 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除0:否1:是 0:有效,1:删除 |
| 9 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建日期时间 |
| 10 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改日期时间 |
| 11 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 12 | `encounter_id` | character varying | 64 | — | — | 否 | 否 | — | 就诊标识 |
| 13 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 |
| 14 | `full_name` | character varying | 128 | — | — | 否 | 否 | — | 患者姓名 |
| 15 | `mrn` | character varying | 64 | — | — | 否 | 否 | — | 门诊/住院病历号 |
| 16 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键 关联维度表dim_dept |
| 17 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 科室标识 |
| 18 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 科室编码 |
| 19 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 科室名称 |
| 20 | `operator_key` | numeric | — | 19 | 0 | 否 | 否 | — | 操作者代理键 关联维度表dim_operator |
| 21 | `operator_id` | character varying | 64 | — | — | 否 | 否 | — | 操作者标识 |
| 22 | `operator_no` | character varying | 64 | — | — | 否 | 否 | — | 操作者编码 |
| 23 | `operator_name` | character varying | 128 | — | — | 否 | 否 | — | 操作者名称 |
| 24 | `pis_slide_id` | character varying | 64 | — | — | 是 | 是 | — | 病理切片标识 业务主键1 |
| 25 | `pis_specimen_id` | character varying | 64 | — | — | 是 | 是 | — | 病理标本标识 业务主键2 |
| 26 | `slide_no` | character varying | 64 | — | — | 否 | 否 | — | 切片编号 |
| 27 | `slide_type_code` | character varying | 64 | — | — | 否 | 否 | — | 切片类型代码 |
| 28 | `slide_type_no` | character varying | 64 | — | — | 否 | 否 | — | 切片类型编码 |
| 29 | `slide_type_name` | character varying | 128 | — | — | 否 | 否 | — | 切片类型名称 |
| 30 | `stain_type_code` | character varying | 64 | — | — | 否 | 否 | — | 染色类型代码 |
| 31 | `stain_type_no` | character varying | 64 | — | — | 否 | 否 | — | 染色类型编码 |
| 32 | `stain_type_name` | character varying | 128 | — | — | 否 | 否 | — | 染色类型名称 |
| 33 | `slide_status_code` | character varying | 64 | — | — | 否 | 否 | — | 切片状态代码 |
| 34 | `slide_status_no` | character varying | 64 | — | — | 否 | 否 | — | 切片状态编码 |
| 35 | `slide_status_name` | character varying | 128 | — | — | 否 | 否 | — | 切片状态名称 |
| 36 | `embed_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 包埋时间 |
| 37 | `sliced_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 切片时间 |
| 38 | `stain_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 染色时间 |
| 39 | `embed_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 包埋标志 1:已包埋,0:未包埋 |
| 40 | `sliced_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 切片标志 1:已切片,0:未切片 |
| 41 | `slice_qualified_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 切片质量合格标志 |
| 42 | `slice_excellent_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 切片质量优良标志 |
| 43 | `stain_ihc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 免疫组化染色标志 |
| 44 | `stain_he_flag` | numeric | — | 4 | 0 | 否 | 否 | — | he染色标志 |
| 45 | `stain_qualified_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 染色质量合格标志 |
| 46 | `stain_excellent_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 染色质量优良标志 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；46 列，主键 pis_slide_id, pis_specimen_id, hosp_scope_soid, sys_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
