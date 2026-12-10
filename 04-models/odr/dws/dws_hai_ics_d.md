# dws_hai_ics_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_hai_ics_d` |
| 对象类型 | TABLE |
| 表注释 | dws_院感感染事件监测表 |
| 字段数 | 58 |
| 主键 | `sys_soid`, `encounter_id`, `hosp_scope_soid`, `infection_id` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构SOID |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 4 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 5 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 6 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 7 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志 |
| 8 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 9 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |
| 10 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 11 | `encounter_id` | character varying | 64 | — | — | 是 | 是 | — | 就诊标识 |
| 12 | `infection_id` | character varying | 64 | — | — | 是 | 是 | — | 感染事件标识 |
| 13 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 |
| 14 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 |
| 15 | `encounter_type_code` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型代码 |
| 16 | `encounter_type_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型编码 |
| 17 | `encounter_type_name` | character varying | 128 | — | — | 否 | 否 | — | 就诊类型名称 |
| 18 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键 |
| 19 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 科室标识 |
| 20 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 科室编号 |
| 21 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 科室名称 |
| 22 | `infection_confirm_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 感染确认时间 |
| 23 | `stat_date` | date | — | — | — | 否 | 否 | — | 统计日期 |
| 24 | `infection_site_key` | numeric | — | 19 | 0 | 否 | 否 | — | 感染部位代理键 |
| 25 | `infection_site_code` | character varying | 64 | — | — | 否 | 否 | — | 感染部位代码 |
| 26 | `infection_site_no` | character varying | 64 | — | — | 否 | 否 | — | 感染部位编码 |
| 27 | `infection_site_name` | character varying | 128 | — | — | 否 | 否 | — | 感染部位名称 |
| 28 | `infection_diagnosis_code` | character varying | 64 | — | — | 否 | 否 | — | 感染诊断ICD编码 |
| 29 | `infection_diagnosis_name` | character varying | 128 | — | — | 否 | 否 | — | 感染诊断名称 |
| 30 | `hai_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 医院感染标志 |
| 31 | `neo_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 新生儿标志 |
| 32 | `clabsi_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 血管导管相关血流感染标志 |
| 33 | `cvc_clabsi_flag` | numeric | — | 4 | 0 | 否 | 否 | — | CVC相关血流感染标志 |
| 34 | `picc_clabsi_flag` | numeric | — | 4 | 0 | 否 | 否 | — | PICC相关血流感染标志 |
| 35 | `port_clabsi_flag` | numeric | — | 4 | 0 | 否 | 否 | — | PORT相关血流感染标志 |
| 36 | `umbili_clabsi_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 脐静脉导管相关血流感染标志 |
| 37 | `vap_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 呼吸机相关肺炎标志 |
| 38 | `cauti_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 导尿管相关尿路感染标志 |
| 39 | `mdro_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 特定多重耐药菌标志 |
| 40 | `miss_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 漏报标志 |
| 41 | `late_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 迟报标志 |
| 42 | `hd_infection_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 血液透析相关感染标志 |
| 43 | `mdro_type_code` | character varying | 64 | — | — | 否 | 否 | — | 多重耐药菌类型代码 |
| 44 | `mdro_type_name` | character varying | 128 | — | — | 否 | 否 | — | 多重耐药菌类型名称 |
| 45 | `mrsa_flag` | numeric | — | 4 | 0 | 否 | 否 | — | MRSA菌株标志 |
| 46 | `vre_flag` | numeric | — | 4 | 0 | 否 | 否 | — | VRE菌株标志 |
| 47 | `crkp_flag` | numeric | — | 4 | 0 | 否 | 否 | — | CRKP菌株标志 |
| 48 | `crec_flag` | numeric | — | 4 | 0 | 否 | 否 | — | CREC菌株标志 |
| 49 | `crpa_flag` | numeric | — | 4 | 0 | 否 | 否 | — | CRPA菌株标志 |
| 50 | `crab_flag` | numeric | — | 4 | 0 | 否 | 否 | — | CRAB菌株标志 |
| 51 | `mdro_strain_count` | numeric | — | 19 | 4 | 否 | 否 | — | 多重耐药菌株计数 |
| 52 | `mdro_strain_desc` | character varying | 512 | — | — | 否 | 否 | — | 多重耐药菌株描述 |
| 53 | `clabsi_hdcvc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 血透相关CLABSI标志；1:是,0:否；CVC相关CLABSI且血透感染 |
| 54 | `report_due_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 报告应完成时间；指标统计时间：报告应完成时间（对应清单 report_due_time）；无需单独 STAT_DATE |
| 55 | `hai_report_required_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 医院感染应报告标志；1:是,0:否；TAG物化：应报告医院感染病例 |
| 56 | `hai_report_confirmed_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 医院感染已确认上报标志；1:是,0:否；TAG物化：临床已在规定时限内上报确认 |
| 57 | `hai_dx_etiology_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 医院感染诊断相关病原学送检标志；1:是,0:否；TAG物化：医院感染诊断相关病原学检验标本已送检 |
| 58 | `inf_strain_count` | numeric | — | 19 | 2 | 否 | 否 | — | 感染菌株计数；1:是,0:否；感染菌株计数 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；58 列，主键 sys_soid, encounter_id, hosp_scope_soid, infection_id。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
