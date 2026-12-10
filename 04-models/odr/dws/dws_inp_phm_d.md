# dws_inp_phm_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_inp_phm_d` |
| 对象类型 | TABLE |
| 表注释 | dws_住院诊疗(inp)_住院药事评价 |
| 字段数 | 51 |
| 主键 | `encounter_id`, `hosp_scope_soid`, `sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `infusion_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 接受输注标志 |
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
| 13 | `encounter_id` | character varying | 64 | — | — | 是 | 是 | — | 就诊标识 业务主键，关联DWS_INP_ENCOUNTER_D |
| 14 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 |
| 15 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 关联dim_encounter_type |
| 16 | `encounter_type_code` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型代码 |
| 17 | `encounter_type_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型编码 |
| 18 | `encounter_type_name` | character varying | 128 | — | — | 否 | 否 | — | 就诊类型名称 急诊/门诊/住院/体检等 |
| 19 | `gender_key` | numeric | — | 19 | 0 | 否 | 否 | — | 性别代理键 关联dim_person_gender; 高频分析维度 |
| 20 | `mrn` | character varying | 64 | — | — | 否 | 否 | — | 病历号 患者跨系统关联必需 |
| 21 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键 关联dim_dept |
| 22 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 科室标识 |
| 23 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 科室编号 |
| 24 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 科室名称 |
| 25 | `doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医生代理键 关联dim_doctor |
| 26 | `doctor_id` | character varying | 64 | — | — | 否 | 否 | — | 医生标识 |
| 27 | `doctor_no` | character varying | 64 | — | — | 否 | 否 | — | 医生编码 |
| 28 | `doctor_name` | character varying | 128 | — | — | 否 | 否 | — | 医生姓名 |
| 29 | `discharge_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 出院时间 主要统计时间 |
| 30 | `stat_date` | date | — | — | — | 否 | 否 | — | 统计日期 统计时间维度 |
| 31 | `reviewed_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 已点评标志 1:是(已完成用药医嘱点评),0:否 |
| 32 | `reasonable_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 点评合理标志 1:是(点评结论为合理用药),0:否; 依赖REVIEWED_FLAG=1 |
| 33 | `key_drug_monitor_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 重点监控药品标志 1:是(使用重点监控合理用药药品),0:否 |
| 34 | `key_drug_reviewed_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 重点监控药品已点评标志 1:是(重点监控药品已完成点评),0:否; 依赖KEY_DRUG_MONITOR_FLAG=1 |
| 35 | `key_drug_reasonable_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 重点监控药品合理标志 1:是(重点监控药品点评合理),0:否; 依赖KEY_DRUG_REVIEWED_FLAG=1 |
| 36 | `phm_care_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 药学监护标志 1:是(接受临床药师药学监护),0:否 |
| 37 | `ivf_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 静脉输液标志 1:是(住院期间使用静脉输液>=50mL),0:否 |
| 38 | `ab_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 抗菌药物标志 1:是(住院期间使用抗菌药物),0:否 |
| 39 | `ivpump_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 静脉输液泵标志 1:是(住院期间使用输液泵/注射泵),0:否 |
| 40 | `drug_use_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 已用药标志 1:是(住院期间有用药医嘱),0:否 |
| 41 | `c1_incision_flag` | numeric | — | 4 | 0 | 否 | 否 | — | Ⅰ类切口手术标志 1:是,0:否 |
| 42 | `c2_incision_flag` | numeric | — | 4 | 0 | 否 | 否 | — | Ⅱ类切口手术标志 1:是,0:否 |
| 43 | `iv_ab_preventive_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 经静脉预防使用抗菌药物标志 1:是,0:否 |
| 44 | `iv_ab_prev_le24h_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 经静脉预防使用抗菌药物时长≤24小时标志 1:是,0:否 |
| 45 | `nsurg_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 非手术患者标志；非手术=手术标志否 |
| 46 | `nsurg_ivf_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 非手术静脉输液使用标志；新增修饰词_NSURG_IVF |
| 47 | `tcminj_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 使用中药注射剂静脉输液出院标志 |
| 48 | `abinj_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 使用抗菌药物注射剂静脉输液出院标志 |
| 49 | `ppi_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 静脉使用PPI注射剂出院标志 |
| 50 | `pn_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 使用肠外营养出院标志 |
| 52 | `antiem_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 使用止吐药注射剂静脉输液出院标志 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；51 列，主键 encounter_id, hosp_scope_soid, sys_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
