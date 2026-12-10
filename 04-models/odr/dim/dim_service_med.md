# dim_service_med

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DIM |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dim_service_med` |
| 对象类型 | TABLE |
| 表注释 | dim_药事(drug)_药品服务信息 |
| 字段数 | 59 |
| 主键 | `med_adn_id`, `sys_soid`, `hosp_scope_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键 |
| 2 | `hospital_no` | character varying | 64 | — | — | 否 | 是 | — | 医院代码 |
| 3 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 4 | `etl_time` | timestamp without time zone | — | — | — | 否 | 是 | — | 数据加载日期 |
| 5 | `med_adn_id` | character varying | 64 | — | — | 是 | 是 | — | 药品通用id |
| 6 | `med_adn_no` | character varying | 64 | — | — | 否 | 否 | — | 药品通用编码 |
| 7 | `med_adn_chinese_name` | character varying | 128 | — | — | 否 | 否 | — | 药品通用名称（中文） |
| 8 | `med_adn_english_name` | character varying | 128 | — | — | 否 | 否 | — | 药品通用名称（英文） |
| 9 | `med_chemical_name` | character varying | 128 | — | — | 否 | 否 | — | 药品化学名称 |
| 10 | `service_category_code` | character varying | 64 | — | — | 否 | 否 | — | 开立分类代码 |
| 11 | `service_category_no` | character varying | 64 | — | — | 否 | 否 | — | 开立分类编码 |
| 12 | `service_category_name` | character varying | 128 | — | — | 否 | 否 | — | 开立分类名称 |
| 13 | `med_type_code` | character varying | 64 | — | — | 否 | 否 | — | 药品类型代码 |
| 14 | `med_type_no` | character varying | 64 | — | — | 否 | 否 | — | 药品类型编码 |
| 15 | `med_type_name` | character varying | 128 | — | — | 否 | 否 | — | 药品类型名称 |
| 16 | `med_pharm_id` | character varying | 64 | — | — | 否 | 否 | — | 药理分类id |
| 17 | `med_pharm_no` | character varying | 64 | — | — | 否 | 否 | — | 药理分类编码 |
| 18 | `med_pharm_name` | character varying | 128 | — | — | 否 | 否 | — | 药理分类名称 |
| 19 | `med_dosage_form_id` | character varying | 64 | — | — | 否 | 否 | — | 药品剂型id |
| 20 | `med_dosage_form_no` | character varying | 64 | — | — | 否 | 否 | — | 药品剂型编码 |
| 21 | `med_dosage_form_name` | character varying | 128 | — | — | 否 | 否 | — | 药品剂型名称 |
| 22 | `med_dosage_route_id` | character varying | 64 | — | — | 否 | 否 | — | 药品给药途径id |
| 23 | `med_dosage_route_no` | character varying | 64 | — | — | 否 | 否 | — | 药品给药途径编码 |
| 24 | `med_dosage_route_name` | character varying | 128 | — | — | 否 | 否 | — | 药品给药途径名称 |
| 25 | `medicine_spec` | character varying | 128 | — | — | 否 | 否 | — | 药品规格 |
| 26 | `dosage_conv_factor` | numeric | — | 16 | 4 | 否 | 否 | — | 规格剂量系数 |
| 27 | `dosage_unit_code` | character varying | 64 | — | — | 否 | 否 | — | 规格剂量单位代码 |
| 28 | `dosage_unit_no` | character varying | 64 | — | — | 否 | 否 | — | 规格剂量单位编码 |
| 29 | `dosage_unit_name` | character varying | 128 | — | — | 否 | 否 | — | 规格剂量单位名称 |
| 30 | `basic_pack_unit_code` | character varying | 64 | — | — | 否 | 否 | — | 基本包装单位代码 |
| 31 | `basic_pack_unit_no` | character varying | 64 | — | — | 否 | 否 | — | 基本包装单位编码 |
| 32 | `basic_pack_unit_name` | character varying | 128 | — | — | 否 | 否 | — | 基本包装单位编名称 |
| 33 | `psychotropics_code` | character varying | 64 | — | — | 否 | 否 | — | 精麻毒放代码 |
| 34 | `psychotropics_no` | character varying | 64 | — | — | 否 | 否 | — | 精麻毒放编码 |
| 35 | `psychotropics_name` | character varying | 128 | — | — | 否 | 否 | — | 精麻毒放名称 |
| 36 | `antibactrl_level_code` | character varying | 64 | — | — | 否 | 否 | — | 抗菌药物等级代码 |
| 37 | `antibactrl_level_no` | character varying | 64 | — | — | 否 | 否 | — | 抗菌药物等级编码 |
| 38 | `antibactrl_level_name` | character varying | 128 | — | — | 否 | 否 | — | 抗菌药物等级名称 |
| 39 | `ast_reqired_flag` | numeric | — | 10 | 0 | 否 | 否 | — | 需皮试标志 |
| 40 | `solvent_flag` | numeric | — | 10 | 0 | 否 | 否 | — | 溶媒标志 |
| 41 | `compound_presc_flag` | numeric | — | 10 | 0 | 否 | 否 | — | 复方标志 |
| 42 | `slow_release_prep_flag` | numeric | — | 10 | 0 | 否 | 否 | — | 缓释制剂标志 |
| 43 | `biologic_agent_flag` | numeric | — | 10 | 0 | 否 | 否 | — | 生物制剂标志 |
| 44 | `injection_flag` | numeric | — | 10 | 0 | 否 | 否 | — | 注射类药品标志 |
| 45 | `lactation_prudent_flag` | numeric | — | 10 | 0 | 否 | 否 | — | 哺乳期慎用标志 |
| 46 | `stat_standard_no` | character varying | 64 | — | — | 否 | 否 | — | 统计标准编码 |
| 47 | `stat_standard_name` | character varying | 128 | — | — | 否 | 否 | — | 统计标准名称 |
| 48 | `source_serial_no` | character varying | 64 | — | — | 否 | 否 | — | 治理来源序列号 |
| 49 | `current_status` | numeric | — | 10 | 0 | 否 | 否 | — | 当前记录状态 |
| 50 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院id |
| 51 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统id |
| 52 | `is_del` | numeric | — | 10 | 0 | 否 | 否 | — | 逻辑删除 |
| 53 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 源创建日期时间 |
| 54 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 源修改日期时间 |
| 55 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 目标创建日期时间 |
| 56 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 目标修改日期时间 |
| 57 | `med_adn_key` | numeric | — | 10 | 0 | 否 | 是 | — | 药品通用代理键 |
| 58 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院机构SOID |
| 59 | `source_med_adn_no` | character varying | 64 | — | — | 否 | 否 | — | 原药品通用编码 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；59 列，主键 med_adn_id, sys_soid, hosp_scope_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
