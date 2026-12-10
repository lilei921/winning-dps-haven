# dws_phm_ipx_use_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_phm_ipx_use_d` |
| 对象类型 | TABLE |
| 表注释 | dws_药事服务(phm)_住院药品使用明细 |
| 字段数 | 66 |
| 主键 | `dispense_date`, `hosp_scope_soid`, `cli_order_item_id`, `sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构SOID 主键组成部分 |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID 主键组成部分 |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 关联dim_hospital |
| 4 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 6 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 7 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 8 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志 0:否,1:是 |
| 9 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 10 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |
| 11 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 12 | `cli_order_item_id` | character varying | 64 | — | — | 是 | 是 | — | 医嘱项标识 业务主键组成部分 |
| 13 | `dispense_date` | date | — | — | — | 是 | 是 | — | 发药日期 业务主键组成部分 |
| 14 | `encounter_id` | character varying | 64 | — | — | 否 | 否 | — | 就诊标识 关联住院就诊 |
| 15 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 |
| 16 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 关联dim_encounter_type |
| 17 | `encounter_type_code` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型代码 |
| 18 | `encounter_type_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型编码 |
| 19 | `encounter_type_name` | character varying | 128 | — | — | 否 | 否 | — | 就诊类型名称 急诊/门诊/住院/体检等 |
| 20 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键 关联dim_dept |
| 21 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 科室标识 |
| 22 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 科室编号 |
| 23 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 科室名称 |
| 24 | `doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医生代理键 关联dim_doctor |
| 25 | `doctor_id` | character varying | 64 | — | — | 否 | 否 | — | 医生标识 |
| 26 | `doctor_no` | character varying | 64 | — | — | 否 | 否 | — | 医生编码 |
| 27 | `doctor_name` | character varying | 128 | — | — | 否 | 否 | — | 医生姓名 |
| 28 | `dispense_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 发药时间 主要统计时间 |
| 29 | `stat_date` | date | — | — | — | 否 | 否 | — | 统计日期 统计时间维度 |
| 30 | `medicine_id` | character varying | 64 | — | — | 否 | 否 | — | 药品商品ID |
| 31 | `medicine_primary_no` | character varying | 64 | — | — | 否 | 否 | — | 药品商品主编码 |
| 32 | `medicine_name` | character varying | 128 | — | — | 否 | 否 | — | 药品商品名称 |
| 33 | `drug_spec` | character varying | 256 | — | — | 否 | 否 | — | 药品规格 |
| 34 | `drug_category_code` | character varying | 64 | — | — | 否 | 否 | — | 药品分类代码 |
| 35 | `drug_category_name` | character varying | 128 | — | — | 否 | 否 | — | 药品分类名称 |
| 36 | `ab_level_code` | character varying | 64 | — | — | 否 | 否 | — | 抗菌药物管理级别代码 非限制/限制/特殊使用级 |
| 37 | `ab_level_name` | character varying | 128 | — | — | 否 | 否 | — | 抗菌药物管理级别名称 |
| 38 | `admin_route_code` | character varying | 64 | — | — | 否 | 否 | — | 用药方式代码 静脉输液/口服/肌注等 |
| 39 | `admin_route_name` | character varying | 128 | — | — | 否 | 否 | — | 用药方式名称 |
| 40 | `admin_device_code` | character varying | 64 | — | — | 否 | 否 | — | 给药装置代码 输液泵/注射泵等 |
| 41 | `admin_device_name` | character varying | 128 | — | — | 否 | 否 | — | 给药装置名称 |
| 42 | `volume_ml` | numeric | — | 12 | 2 | 否 | 否 | — | 使用体积(mL) 静脉输液体积 |
| 43 | `qty` | numeric | — | 12 | 2 | 否 | 否 | — | 数量 |
| 44 | `dosage` | numeric | — | 12 | 4 | 否 | 否 | — | 剂量 |
| 45 | `dosage_unit` | character varying | 32 | — | — | 否 | 否 | — | 剂量单位 |
| 46 | `ddd_value` | numeric | — | 12 | 4 | 否 | 否 | — | DDD值 WHO标准DDD值 |
| 47 | `ddd_count` | numeric | — | 12 | 4 | 否 | 否 | — | DDD数 实际消耗DDD数=用药量/DDD值 |
| 48 | `ivf_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 静脉输液标志 1:是(静脉给药>=50mL),0:否 |
| 49 | `iv_route_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 静脉途径标志 1:是(经静脉途径给药),0:否 |
| 50 | `ivpump_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 静脉输液泵标志 1:是(使用输液泵/注射泵给药),0:否 |
| 51 | `ab_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 抗菌药物标志 1:是(属于抗菌药物分类),0:否 |
| 52 | `ab_special_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 特殊使用级抗菌药物标志 1:是(抗菌药物管理级别=特殊使用级),0:否 |
| 53 | `key_drug_monitor_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 重点监控药品标志 1:是(列入重点监控合理用药药品目录),0:否 |
| 54 | `abinj_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 抗菌药物注射剂静脉输液标志；抗菌药物+注射剂+静脉输液 |
| 55 | `tcminj_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 中药注射剂静脉输液标志；中药注射剂+静脉输液 |
| 56 | `ppi_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 质子泵抑制剂注射剂静脉使用标志 |
| 57 | `pn_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 肠外营养使用标志；复用临床营养PN语义 |
| 58 | `pn_svp_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 单瓶输注肠外营养标志 |
| 59 | `antiem_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 止吐药注射剂静脉输液标志 |
| 60 | `gluco_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 糖皮质激素静脉输液标志 |
| 61 | `sab_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 特殊使用级抗菌药物标志 |
| 62 | `erta_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 厄他培南标志 |
| 63 | `imip_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 亚胺培南标志 |
| 64 | `mero_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 美罗培南标志 |
| 65 | `biap_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 比阿培南标志 |
| 66 | `tige_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 替加环素标志 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；66 列，主键 dispense_date, hosp_scope_soid, cli_order_item_id, sys_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
