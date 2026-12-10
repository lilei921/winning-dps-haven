# dws_ae_main_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_ae_main_d` |
| 对象类型 | TABLE |
| 表注释 | dws_门诊管理(outp)_不良事件主 |
| 字段数 | 82 |
| 主键 | `hosp_scope_soid`, `sys_soid`, `adverse_event_id` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `reported_ae_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 已上报不良事件标志 |
| 2 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构SOID 主键组成部分 |
| 3 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID 主键组成部分 |
| 4 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 关联dim_hospital |
| 5 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 6 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 7 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 8 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 9 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志 0:否,1:是 |
| 10 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 11 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |
| 12 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 13 | `adverse_event_id` | character varying | 64 | — | — | 是 | 是 | — | 不良事件标识 业务主键，不良事件唯一标识 |
| 14 | `encounter_id` | character varying | 64 | — | — | 否 | 否 | — | 就诊标识 关联就诊记录 |
| 15 | `adverse_event_status` | character varying | 64 | — | — | 否 | 否 | — | 事件状态 已上报/已处理/已关闭等 |
| 16 | `reject_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 驳回标志 1:是,0:否 |
| 17 | `first_report_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 是否首次上报 1:是,0:否 |
| 18 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 关联患者 |
| 19 | `full_name` | character varying | 128 | — | — | 否 | 否 | — | 患者姓名 |
| 20 | `mrn` | character varying | 64 | — | — | 否 | 否 | — | 病历号 |
| 21 | `biz_role_age` | numeric | — | 4 | 0 | 否 | 否 | — | 患者年龄 |
| 22 | `biz_role_gender_code` | character varying | 64 | — | — | 否 | 否 | — | 患者性别代码 |
| 23 | `biz_role_gender_no` | character varying | 64 | — | — | 否 | 否 | — | 患者性别编码 |
| 24 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 关联dim_encounter_type |
| 25 | `encounter_type_code` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型代码 |
| 26 | `encounter_type_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型编码 |
| 27 | `encounter_type_name` | character varying | 128 | — | — | 否 | 否 | — | 就诊类型名称 急诊/门诊/住院/体检等 |
| 28 | `event_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 事件发生科室代理键 关联dim_dept |
| 29 | `event_dept_id` | character varying | 64 | — | — | 否 | 否 | — | 事件发生科室标识 |
| 30 | `event_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 事件发生科室编码 |
| 31 | `event_dept_name` | character varying | 128 | — | — | 否 | 否 | — | 事件发生科室名称 |
| 32 | `event_ward_id` | character varying | 64 | — | — | 否 | 否 | — | 事件发生病区标识 |
| 33 | `event_ward_no` | character varying | 64 | — | — | 否 | 否 | — | 事件发生病区编码 |
| 34 | `event_ward_name` | character varying | 128 | — | — | 否 | 否 | — | 事件发生病区名称 |
| 35 | `event_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 事件发生时间 主要统计时间，时间筛选字段 |
| 36 | `first_report_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 首次上报时间 |
| 37 | `ae_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 不良事件类型代理键 关联dim_ae_type |
| 38 | `ae_type_code` | character varying | 64 | — | — | 否 | 否 | — | 不良事件类型代码 |
| 39 | `ae_type_no` | character varying | 64 | — | — | 否 | 否 | — | 不良事件类型编码 |
| 40 | `ae_type_name` | character varying | 128 | — | — | 否 | 否 | — | 不良事件类型名称 如:跌倒/坠床、用药错误、输液反应等 |
| 41 | `event_level1_type` | character varying | 128 | — | — | 否 | 否 | — | 事件一级类型 一级分类 |
| 42 | `event_level2_type` | character varying | 128 | — | — | 否 | 否 | — | 事件二级类型 二级分类 |
| 43 | `ae_level_key` | numeric | — | 19 | 0 | 否 | 否 | — | 不良事件等级代理键 关联dim_ae_level |
| 44 | `ae_level_code` | character varying | 64 | — | — | 否 | 否 | — | 不良事件等级代码 |
| 45 | `ae_level_no` | character varying | 64 | — | — | 否 | 否 | — | 不良事件等级编码 |
| 46 | `ae_level_name` | character varying | 128 | — | — | 否 | 否 | — | 不良事件等级名称 I级警告事件/II级不良后果事件/III级未造成后果事件/IV级隐患事件 |
| 47 | `event_place` | character varying | 128 | — | — | 否 | 否 | — | 事件发生地点 具体位置 |
| 48 | `event_subject` | character varying | 256 | — | — | 否 | 否 | — | 事件主题 |
| 49 | `event_severity_no` | character varying | 64 | — | — | 否 | 否 | — | 事件严重程度编码 |
| 50 | `pat_disea_condition_no` | character varying | 64 | — | — | 否 | 否 | — | 病人病情编码 |
| 51 | `rpt_by_no` | character varying | 64 | — | — | 否 | 否 | — | 上报人工号 |
| 52 | `rpt_by_name` | character varying | 128 | — | — | 否 | 否 | — | 上报人姓名 |
| 53 | `rpt_by_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 上报人科室编码 |
| 54 | `rpt_by_dept_name` | character varying | 128 | — | — | 否 | 否 | — | 上报人科室名称 |
| 55 | `anonymous_rpt_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 匿名上报标志 1:是,0:否 |
| 56 | `proactive_rpt_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 是否主动上报 1:是,0:否 |
| 57 | `party_by` | character varying | 64 | — | — | 否 | 否 | — | 当事人ID |
| 58 | `party_by_name` | character varying | 128 | — | — | 否 | 否 | — | 当事人姓名 |
| 59 | `party_by_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 当事人科室编码 |
| 60 | `party_by_dept_name` | character varying | 128 | — | — | 否 | 否 | — | 当事人科室名称 |
| 61 | `party_by_title_no` | character varying | 64 | — | — | 否 | 否 | — | 当事人职称编码 |
| 62 | `party_by_title_name` | character varying | 128 | — | — | 否 | 否 | — | 当事人职称 |
| 63 | `party_by_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 是否为当事人 1:是,0:否 |
| 64 | `diag_desc` | character varying | 512 | — | — | 否 | 否 | — | 诊断说明 |
| 65 | `outp_emer_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 门急诊标志 1:是(门诊;急诊),0:否; DICT物化:DICT_ENCOUNTER_TYPE.就诊类型 IN (门诊;急诊) |
| 66 | `iv_therapy_ae_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 静脉治疗相关不良事件标志 1:是(静脉治疗相关不良事件),0:否; DICT物化:DICT_AE_TYPE.不良事件类型 IN (静脉输液反应;静脉炎;导管相关感染;输液外渗;输血反应) |
| 67 | `ae_ntr_category_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 营养治疗不良事件大类标志 1:是,0:否; DICT物化:DICT_AE_TYPE事件分类∈营养治疗不良事件 |
| 68 | `pn_ae_source_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 肠外营养治疗来源标志 1:是,0:否; TAG物化:来源=肠外营养治疗过程 |
| 69 | `en_ae_source_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 肠内营养治疗来源标志 1:是,0:否; TAG物化:来源=肠内营养治疗过程 |
| 70 | `dn_ae_source_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 膳食营养治疗来源标志 1:是,0:否; TAG物化:来源=膳食营养治疗过程 |
| 71 | `ae_main_id` | character varying | 64 | — | — | 否 | 否 | — | 不良事件主标识 分组标识 |
| 72 | `adr_type_code` | character varying | 64 | — | — | 否 | 否 | — | 不良反应类型代码 一般/严重/新的等 |
| 73 | `adr_type_name` | character varying | 128 | — | — | 否 | 否 | — | 不良反应类型名称 |
| 74 | `error_level_code` | character varying | 64 | — | — | 否 | 否 | — | 错误级别代码 NCC MERP A-I级 |
| 75 | `error_level_name` | character varying | 128 | — | — | 否 | 否 | — | 错误级别名称 |
| 76 | `mae_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 药品不良反应标志 1:是(事件分类=药品不良反应),0:否; DICT物化:DICT_AE_TYPE.事件分类 IN (药品不良反应) |
| 77 | `serious_or_new_adr_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 严重或新的ADR标志 1:是(不良反应类型为严重或新的),0:否 |
| 78 | `med_error_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 用药错误标志 1:是(事件类型=用药错误),0:否 |
| 79 | `med_error_ci_flag` | numeric | — | 4 | 0 | 否 | 否 | — | C-I级用药错误标志 1:是(用药错误严重程度=C-I级),0:否; 依赖MED_ERROR_FLAG=1 |
| 80 | `device_ae_flag` | numeric | — | 4 | 0 | 否 | 否 | — | DEVICE_AE_FLAG；1:是(器械不良事件标志),0:否; DICT物化:DICT_AE_TYPE.不良事件分类 = 器械不良事件 |
| 81 | `endo_broken_instrument_flag` | numeric | — | 4 | 0 | 否 | 否 | — | ENDO_BROKEN_INSTRUMENT_FLAG；1:是(根管治疗断针标志),0:否; TAG物化:根管治疗断针标志 |
| 82 | `iol_ae_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 互联网诊疗不良事件标志；1:是(互联网诊疗不良事件标志),0:否; TAG物化:互联网诊疗不良事件标志 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；82 列，主键 hosp_scope_soid, sys_soid, adverse_event_id。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
