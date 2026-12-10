# dws_outp_aesth_caliber_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_outp_aesth_caliber_d` |
| 对象类型 | TABLE |
| 表注释 | 门诊医疗美容就诊口径前置表 |
| 字段数 | 26 |
| 主键 | `hosp_scope_soid`, `sys_soid`, `visit_id` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构SOID；主键组成部分 |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID；主键组成部分 |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键；关联 dim_hospital |
| 4 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 6 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳；源表更新时间 |
| 7 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源；业务系统来源 |
| 8 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志；1:删除,0:正常 |
| 9 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间；记录创建时间 |
| 10 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间；记录最后修改时间 |
| 11 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间；ETL装载时间 |
| 12 | `visit_id` | character varying | 64 | — | — | 是 | 是 | — | 门诊就诊标识；业务主键，来源HIS.OP_VISIT |
| 13 | `encounter_id` | character varying | 64 | — | — | 否 | 否 | — | 就诊标识；关联DWS_OUTP_ENCOUNTER_D获取患者基础属性 |
| 14 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识；患者源系统标识 |
| 15 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键；关联 dim_dept |
| 16 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 科室标识 |
| 17 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 科室编号 |
| 18 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 科室名称 |
| 19 | `visit_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 就诊时间；指标统计时间：就诊时间；与清单事件时间字段 visit_date 对应；无需单独STAT_DATE |
| 20 | `aesth_surgery_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 整形美容手术项目标志；1:是(项目类型=整形美容手术),0:否; DICT物化:DICT_MED_AESTHETIC_ITEM.项目类型 = 整形美容手术 |
| 21 | `aesth_injection_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 注射美容项目标志；1:是(项目类型=注射美容),0:否; DICT物化:DICT_MED_AESTHETIC_ITEM.项目类型 = 注射美容 |
| 22 | `aesth_phototherapy_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 光电治疗项目标志；1:是(项目类型=光电治疗),0:否; DICT物化:DICT_MED_AESTHETIC_ITEM.项目类型 = 光电治疗 |
| 23 | `aesth_treatment_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 整形美容治疗标志；1:是(整形美容手术或注射美容或光电治疗),0:否; DICT物化:DICT_MED_AESTHETIC_ITEM.项目类型 IN (整形美容手术,注射美容,光电治疗) |
| 24 | `injection_btx_flag` | numeric | — | 4 | 0 | 否 | 否 | — | A型肉毒毒素注射标志；1:是(注射材料=A型肉毒毒素),0:否; DICT物化:DICT_INJECTION_MATERIAL.注射材料 = A型肉毒毒素 |
| 25 | `injection_ha_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 玻尿酸注射标志；1:是(注射材料=玻尿酸(透明质酸)),0:否; DICT物化:DICT_INJECTION_MATERIAL.注射材料 = 玻尿酸(透明质酸) |
| 26 | `injection_complication_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 注射美容并发症标志；1:是(注射美容后发生不良反应或并发症),0:否; TAG物化:injection_complication_flag = 1 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；26 列，主键 hosp_scope_soid, sys_soid, visit_id。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
