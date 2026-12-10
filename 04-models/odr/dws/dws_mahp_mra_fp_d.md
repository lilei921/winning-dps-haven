# dws_mahp_mra_fp_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_mahp_mra_fp_d` |
| 对象类型 | TABLE |
| 表注释 | dws_病案_病案首页必填项目口径前置明细表 |
| 字段数 | 26 |
| 主键 | `sys_soid`, `hosp_scope_soid`, `fp_item_id` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构SOID；主键组成部分 |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID；主键组成部分 |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键；关联dim_hospital |
| 4 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 6 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 7 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 8 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志；0:否,1:是 |
| 9 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 10 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |
| 11 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 12 | `fp_item_id` | character varying | 64 | — | — | 是 | 是 | — | 首页必填项目记录标识；业务主键；病案首页必填项目明细唯一标识 |
| 13 | `encounter_id` | character varying | 64 | — | — | 否 | 否 | — | 就诊标识；关联DWS_MAHP_MRA_D |
| 14 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识；关联患者主索引 |
| 15 | `mahp_id` | character varying | 64 | — | — | 否 | 否 | — | 病案标识；病案系统唯一标识 |
| 16 | `discharged_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 出院时间；指标统计时间；与清单事件时间字段 discharge_time 对应 |
| 17 | `fp_fill_comp_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 首页必填项目完整填报标志；1:是(病案首页全部必填项目均已完整填报),0:否; TAG物化:首页必填项目完整填报标志 |
| 18 | `fp_excellent_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 首页数据质量优秀标志；1:是(病案首页数据质量评价为优秀),0:否; TAG物化:首页数据质量优秀标志 |
| 19 | `fee_acc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 医疗费用信息准确标志；1:是(首页医疗费用信息与结算/收费系统一致),0:否; TAG物化:医疗费用信息准确标志 |
| 20 | `fp_upload_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 首页数据已上传标志；1:是(病案首页数据已按要求上传),0:否; TAG物化:首页数据已上传标志 |
| 21 | `odx_corr_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 其他诊断填写完整正确标志；1:是(其他诊断填写完整且符合规范),0:否; TAG物化:其他诊断填写完整正确标志 |
| 22 | `odxcd_corr_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 其他诊断编码正确标志；1:是(其他诊断编码符合国家临床版),0:否; TAG物化:其他诊断编码正确标志 |
| 23 | `surgop_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 有手术及操作记录标志；1:是(病案存在手术或ICD-9-CM-3操作记录),0:否; TAG物化:有手术及操作记录标志 |
| 24 | `surgop_cd_corr_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术及操作编码正确标志；1:是(手术及操作编码正确),0:否; TAG物化:手术及操作编码正确标志 |
| 25 | `fp_required_total_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 首页必填项目数量；数值 |
| 26 | `fp_required_filled_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 首页必填项目已填数量；数值 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；26 列，主键 sys_soid, hosp_scope_soid, fp_item_id。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
