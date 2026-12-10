# dws_medtech_nm_exam_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_medtech_nm_exam_d` |
| 对象类型 | TABLE |
| 表注释 | 核医学检查执行明细 |
| 字段数 | 41 |
| 主键 | `sys_soid`, `hosp_scope_soid`, `ris_exam_id` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构SOID |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 4 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 5 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键 |
| 6 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 科室标识 |
| 7 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 科室编号 |
| 8 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 科室名称 |
| 9 | `ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 病区代理键 |
| 10 | `ward_id` | character varying | 64 | — | — | 否 | 否 | — | 病区标识 |
| 11 | `ward_no` | character varying | 64 | — | — | 否 | 否 | — | 病区编号 |
| 12 | `ward_name` | character varying | 64 | — | — | 否 | 否 | — | 病区名称 |
| 13 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 14 | `is_current` | numeric | — | 4 | 0 | 否 | 否 | — | 当前有效标志 |
| 15 | `is_del` | numeric | — | 19 | 0 | 否 | 否 | — | 删除标志 |
| 16 | `src_sys` | character varying | 64 | — | — | 否 | 否 | — | 来源系统 |
| 17 | `encounter_id` | character varying | 64 | — | — | 否 | 否 | — | 就诊标识 |
| 18 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 |
| 19 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 |
| 20 | `encounter_type_code` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型代码 |
| 21 | `encounter_type_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型编码 |
| 22 | `encounter_type_name` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型名称 |
| 23 | `ris_exam_id` | character varying | 64 | — | — | 是 | 是 | — | 检查记录标识 |
| 24 | `exam_completed_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 检查完成时间 |
| 25 | `exam_started_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 检查开始时间 |
| 26 | `exam_category_key` | numeric | — | 19 | 0 | 否 | 否 | — | 检查类别代理键 |
| 27 | `exam_category_code` | character varying | 64 | — | — | 否 | 否 | — | 检查类别代码 |
| 28 | `exam_category_no` | character varying | 64 | — | — | 否 | 否 | — | 检查类别编码 |
| 29 | `exam_category_name` | character varying | 64 | — | — | 否 | 否 | — | 检查类别名称 |
| 30 | `gender_key` | numeric | — | 19 | 0 | 否 | 否 | — | 性别代理键 |
| 31 | `gender_code` | character varying | 64 | — | — | 否 | 否 | — | 性别代码 |
| 32 | `gender_no` | character varying | 64 | — | — | 否 | 否 | — | 性别编码 |
| 33 | `gender_name` | character varying | 64 | — | — | 否 | 否 | — | 性别名称 |
| 34 | `exam_name` | character varying | 64 | — | — | 否 | 否 | — | 检查名称 |
| 35 | `ct_flag` | numeric | — | 4 | 0 | 否 | 否 | — | CT检查标志 |
| 36 | `enhanced_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 增强检查标志 |
| 37 | `contrast_extravasation_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 对比剂外渗标志 |
| 38 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院soid |
| 39 | `nm_exam_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 核医学检查业务标志 |
| 40 | `bone_scint_exam_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 全身骨显像检查类型标志 |
| 41 | `iv_rad_pharm_extrav_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 静脉注射放射性药物外渗标志 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；41 列，主键 sys_soid, hosp_scope_soid, ris_exam_id。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
