# dws_medtech_end_treat_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_medtech_end_treat_d` |
| 对象类型 | TABLE |
| 表注释 | dws_医技(medtech)_消化内镜治疗 |
| 字段数 | 57 |
| 主键 | `sys_soid`, `procedure_id`, `hosp_scope_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构SOID 主键组成部分 |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID 主键组成部分 |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 关联维度：dim_hospital |
| 4 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院soid |
| 6 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 7 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 8 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志 1:是,0:否 |
| 9 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 10 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |
| 11 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 12 | `procedure_id` | character varying | 64 | — | — | 是 | 是 | — | 内镜治疗操作标识 业务主键 |
| 13 | `encounter_id` | character varying | 64 | — | — | 否 | 否 | — | 就诊标识 关联DWS_INP_ENCOUNTER_D |
| 14 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 |
| 15 | `full_name` | character varying | 128 | — | — | 否 | 否 | — | 患者姓名 |
| 16 | `mrn` | character varying | 64 | — | — | 否 | 否 | — | 病历号 |
| 17 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 关联维度：dim_encounter_type |
| 18 | `encounter_type_code` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型代码 |
| 19 | `encounter_type_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型编码 |
| 20 | `encounter_type_name` | character varying | 128 | — | — | 否 | 否 | — | 就诊类型名称 |
| 21 | `procedure_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 操作类型代理键 关联维度：dim_procedure_type |
| 22 | `procedure_type_id` | character varying | 64 | — | — | 否 | 否 | — | 操作类型标识 |
| 23 | `procedure_type_no` | character varying | 64 | — | — | 否 | 否 | — | 操作类型编码 |
| 24 | `procedure_type_name` | character varying | 128 | — | — | 否 | 否 | — | 操作类型名称 |
| 25 | `exec_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 执行科室代理键 关联维度：dim_dept |
| 26 | `exec_dept_id` | character varying | 64 | — | — | 否 | 否 | — | 执行科室标识 |
| 27 | `exec_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 执行科室编码 |
| 28 | `exec_dept_name` | character varying | 128 | — | — | 否 | 否 | — | 执行科室名称 |
| 29 | `req_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 开单科室代理键 关联维度：dim_dept |
| 30 | `req_dept_id` | character varying | 64 | — | — | 否 | 否 | — | 开单科室标识 |
| 31 | `req_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 开单科室编码 |
| 32 | `req_dept_name` | character varying | 128 | — | — | 否 | 否 | — | 开单科室名称 |
| 33 | `oper_doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 操作医生代理键 关联维度：dim_doctor |
| 34 | `oper_doctor_id` | character varying | 64 | — | — | 否 | 否 | — | 操作医生标识 |
| 35 | `oper_doctor_no` | character varying | 64 | — | — | 否 | 否 | — | 操作医生编码 |
| 36 | `oper_doctor_name` | character varying | 128 | — | — | 否 | 否 | — | 操作医生名称 |
| 37 | `procedure_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 操作时间 主要统计时间 |
| 38 | `diagnosis_code` | character varying | 64 | — | — | 否 | 否 | — | 诊断代码 ICD编码 |
| 39 | `diagnosis_no` | character varying | 64 | — | — | 否 | 否 | — | 诊断编号 |
| 40 | `diagnosis_name` | character varying | 128 | — | — | 否 | 否 | — | 诊断名称 |
| 41 | `endotech_level_key` | numeric | — | 19 | 0 | 否 | 否 | — | 内镜技术等级代理键 关联维度：dim_endo_tech_level |
| 42 | `endotech_level_no` | character varying | 64 | — | — | 否 | 否 | — | 内镜技术等级编码 |
| 43 | `endotech_level_name` | character varying | 128 | — | — | 否 | 否 | — | 内镜技术等级名称 |
| 44 | `ercp_procedure_flag` | numeric | — | 4 | 0 | 否 | 否 | — | ERCP操作标志 1:是,0:否 |
| 45 | `esd_procedure_flag` | numeric | — | 4 | 0 | 否 | 否 | — | ESD操作标志 1:是,0:否 |
| 46 | `eusfna_procedure_flag` | numeric | — | 4 | 0 | 否 | 否 | — | EUS-FNA操作标志 1:是,0:否 |
| 47 | `endo_center_dept_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 消化内镜中心科室标志 1:是,0:否 |
| 48 | `endo_tech_l4_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 四级内镜技术标志 1:是,0:否 |
| 49 | `endo_tech_l3_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 三级内镜技术标志 1:是,0:否 |
| 50 | `pancreatic_ca_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 发现胰腺癌标志 1:是,0:否 |
| 51 | `ercp_deep_cannulation_flag` | numeric | — | 4 | 0 | 否 | 否 | — | ERCP选择性深插管成功标志 1:是,0:否 |
| 52 | `early_digestive_ca_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 消化道早癌标志 1:是,0:否 |
| 53 | `esd_r0_resection_flag` | numeric | — | 4 | 0 | 否 | 否 | — | ESD完整切除标志 1:是,0:否 |
| 54 | `cbd_stone_extraction_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 胆总管结石取石操作标志 1:是,0:否 |
| 55 | `cbd_stone_clear_success_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 胆总管结石清除成功标志 1:是,0:否 |
| 56 | `eusfna_path_positive_flag` | numeric | — | 4 | 0 | 否 | 否 | — | EUS-FNA标本病理阳性标志 1:是,0:否 |
| 57 | `severe_complication_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 消化内镜相关严重并发症标志 1:是,0:否 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；57 列，主键 sys_soid, procedure_id, hosp_scope_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
