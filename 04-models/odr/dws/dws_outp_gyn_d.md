# dws_outp_gyn_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_outp_gyn_d` |
| 对象类型 | TABLE |
| 表注释 | DWS层-妇科门急诊业务表 |
| 字段数 | 29 |
| 主键 | `sys_soid`, `hosp_scope_soid`, `encounter_id` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构SOID；主键组成部分 |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID；主键组成部分 |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 机构代理键；关联dim_hospital |
| 4 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 6 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 7 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 8 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志；0:否,1:是 |
| 9 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 10 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |
| 11 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 12 | `encounter_id` | character varying | 64 | — | — | 是 | 是 | — | 就诊标识；关联DWS_OUTP_ENCOUNTER_D |
| 13 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 |
| 14 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键；关联dim_encounter_type |
| 15 | `encounter_type_code` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型代码 |
| 16 | `encounter_type_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型编码 |
| 17 | `encounter_type_name` | character varying | 128 | — | — | 否 | 否 | — | 就诊类型名称；门诊/急诊 |
| 18 | `exec_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 执行科室代理键；关联dim_dept |
| 19 | `visit_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 就诊时间；指标统计时间字段 |
| 20 | `gyn_dept_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 妇科科室标志；1:是(科室∈{妇科}),0:否; DICT物化:DICT_DEPT.科室 IN (妇科) |
| 21 | `gyn_cervix_vst_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 宫颈疾病专科门诊标志；1:是(门诊类别=宫颈疾病专科门诊),0:否 |
| 22 | `gyn_pid_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 门诊急性盆腔炎症标志；1:是(诊断∈急性盆腔炎ICD编码),0:否; TERM物化:ICD-10 N70/N71/N73 |
| 23 | `gyn_pid_std_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 门诊急性盆腔炎规范化治疗标志；1:是,0:否; 依赖GYN_PID_FLAG=1 AND 初始抗菌药方案符合规范 |
| 24 | `gyn_em_pid_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 急诊急性盆腔炎症标志；1:是(诊断∈急性盆腔炎ICD编码),0:否; TERM物化:ICD-10 N70/N71/N73 |
| 25 | `gyn_em_pid_std_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 急诊急性盆腔炎规范化治疗标志；1:是,0:否; 依赖GYN_EM_PID_FLAG=1 AND 初始抗菌药方案符合规范 |
| 26 | `op_pat_cnt` | numeric | — | 10 | 0 | 否 | 否 | — | 妇科门诊人次 |
| 27 | `em_pat_cnt` | numeric | — | 10 | 0 | 否 | 否 | — | 急诊人次 |
| 28 | `op_pat_dcnt` | numeric | — | 10 | 0 | 否 | 否 | — | 妇科门诊人数；按PERSON_ID去重 |
| 29 | `em_pat_dcnt` | numeric | — | 10 | 0 | 否 | 否 | — | 急诊人数；按PERSON_ID去重 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；29 列，主键 sys_soid, hosp_scope_soid, encounter_id。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
