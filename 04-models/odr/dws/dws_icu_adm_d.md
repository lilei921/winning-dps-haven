# dws_icu_adm_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_icu_adm_d` |
| 对象类型 | TABLE |
| 表注释 | dws_重症医学(icu)_ICU入区业务日表 |
| 字段数 | 48 |
| 主键 | `hosp_scope_soid`, `icu_adm_id`, `sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构 |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统来源 |
| 3 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 4 | `updated_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 更新时间 |
| 5 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 6 | `is_current` | numeric | — | 4 | 0 | 否 | 否 | — | 当前有效标志，1:是,0:否 |
| 7 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 删除标志，1:删除,0:正常 |
| 8 | `src_sys` | character varying | 64 | — | — | 否 | 否 | — | 来源系统 |
| 9 | `encounter_id` | character varying | 64 | — | — | 否 | 否 | — | 住院就诊标识 |
| 10 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 |
| 11 | `icu_adm_id` | character varying | 64 | — | — | 是 | 是 | — | ICU入区记录标识 |
| 12 | `adm_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 入区时间，主要统计时间 |
| 13 | `adm_disch_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 出区时间 |
| 14 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 15 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 16 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院soid |
| 17 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键，dim_dept |
| 18 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 科室标识 |
| 19 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 科室编号 |
| 20 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 科室名称 |
| 21 | `ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 病区代理键，dim_ward |
| 22 | `ward_id` | character varying | 64 | — | — | 否 | 否 | — | 病区标识 |
| 23 | `ward_no` | character varying | 64 | — | — | 否 | 否 | — | 病区编号 |
| 24 | `ward_name` | character varying | 64 | — | — | 否 | 否 | — | 病区名称 |
| 25 | `doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医生代理键，dim_doctor |
| 26 | `doctor_id` | character varying | 64 | — | — | 否 | 否 | — | 医生标识 |
| 27 | `doctor_no` | character varying | 64 | — | — | 否 | 否 | — | 医生编号 |
| 28 | `doctor_name` | character varying | 64 | — | — | 否 | 否 | — | 医生名称 |
| 29 | `adm_diag_key` | numeric | — | 19 | 0 | 否 | 否 | — | 入区主要诊断代理键，dim_diag |
| 30 | `adm_diag_id` | character varying | 64 | — | — | 否 | 否 | — | 入区主要诊断标识 |
| 31 | `adm_diag_no` | character varying | 64 | — | — | 否 | 否 | — | 入区主要诊断编码 |
| 32 | `adm_diag_name` | character varying | 256 | — | — | 否 | 否 | — | 入区主要诊断名称 |
| 33 | `adm_src` | character varying | 64 | — | — | 否 | 否 | — | 入区来源，急诊/手术室/病房/其他 |
| 34 | `adm_type` | character varying | 64 | — | — | 否 | 否 | — | 入区方式，计划/非计划 |
| 35 | `surgery_adm_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术转入标志，1:是,0:否 |
| 36 | `apache_ii_score` | numeric | — | 19 | 2 | 否 | 否 | — | APACHE II评分，首次入区评分 |
| 37 | `apache_ii_score_gt15_flag` | numeric | — | 4 | 0 | 否 | 否 | — | APACHE II >=15分标志，1:是,0:否 |
| 38 | `apache_diag_score` | numeric | — | 19 | 2 | 否 | 否 | — | 入ICU主要疾病得分 |
| 39 | `emergency_surgery_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 急诊手术标志，1:是,0:否;用于计算死亡危险性 |
| 40 | `gcs_score` | numeric | — | 19 | 2 | 否 | 否 | — | GCS评分，格拉斯哥昏迷评分 |
| 41 | `sofa_score` | numeric | — | 19 | 2 | 否 | 否 | — | SOFA评分，序贯器官衰竭评分 |
| 42 | `valid_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 有效入区标志，1:有效,0:取消入区 |
| 43 | `sepsis_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 感染性休克标志，1:是,0:否;入区诊断为感染性休克 |
| 44 | `bundle_1h_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 1h bundle完成标志，1:是,0:否 |
| 45 | `bundle_3h_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 3h bundle完成标志，1:是,0:否 |
| 46 | `bundle_6h_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 6h bundle完成标志，1:是,0:否 |
| 47 | `bundle_any_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 任意bundle完成标志，1:是,0:否;1h/3h/6h任一完成 |
| 48 | `death_risk` | numeric | — | 19 | 8 | 否 | 否 | — | 死亡危险性，In(R/1-R)=-3.517+APACHEII*0.146+疾病得分+0.603(急诊手术) |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；48 列，主键 hosp_scope_soid, icu_adm_id, sys_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
