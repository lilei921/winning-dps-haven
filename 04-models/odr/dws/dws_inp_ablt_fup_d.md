# dws_inp_ablt_fup_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_inp_ablt_fup_d` |
| 对象类型 | TABLE |
| 表注释 | dws_肿瘤(ablt)_肿瘤消融术后随访完成业务表 |
| 字段数 | 36 |
| 主键 | `followup_at`, `sys_soid`, `hosp_scope_soid`, `encounter_id`, `procedure_id` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构SOID |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 4 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构编码 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 6 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 7 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 8 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志 |
| 9 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 10 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |
| 11 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 12 | `encounter_id` | character varying | 64 | — | — | 是 | 是 | — | 就诊标识 |
| 13 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 |
| 14 | `procedure_id` | character varying | 64 | — | — | 是 | 是 | — | 肿瘤消融治疗记录标识 |
| 15 | `followup_at` | timestamp without time zone | — | — | — | 是 | 是 | — | 随访时间 |
| 16 | `followup_id` | character varying | 64 | — | — | 否 | 否 | — | 随访记录标识 |
| 17 | `followup_window_code` | character varying | 64 | — | — | 否 | 否 | — | 随访窗口代码 |
| 18 | `followup_status_code` | character varying | 64 | — | — | 否 | 否 | — | 随访状态代码 |
| 19 | `enhanced_image_result_code` | character varying | 64 | — | — | 否 | 否 | — | 增强影像结果代码 |
| 20 | `enhanced_image_result_name` | character varying | 128 | — | — | 否 | 否 | — | 增强影像结果名称 |
| 21 | `death_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 死亡时间 |
| 22 | `ablt_followup_record_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 肿瘤消融随访记录标志 |
| 23 | `fup_window_1m_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 消融术后满1个月随访期标志 |
| 24 | `ablt_local_ctrl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 消融后局部有效控制标志 |
| 25 | `fup_window_30d_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 消融术后满30天随访期标志 |
| 26 | `death_30d_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 消融术后30天内死亡标志 |
| 27 | `fup_window_6m_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 消融术后满6个月随访期标志 |
| 28 | `fup_done_6m_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 消融6个月随访完成标志 |
| 29 | `fup_window_1y_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 消融术后满1年随访期标志 |
| 30 | `fup_done_1y_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 消融1年随访完成标志 |
| 31 | `fup_window_2y_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 消融术后满2年随访期标志 |
| 32 | `fup_done_2y_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 消融2年随访完成标志 |
| 33 | `fup_window_3y_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 消融术后满3年随访期标志 |
| 34 | `fup_done_3y_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 消融3年随访完成标志 |
| 35 | `fup_window_5y_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 消融术后满5年随访期标志 |
| 36 | `fup_done_5y_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 消融5年随访完成标志 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；36 列，主键 followup_at, sys_soid, hosp_scope_soid, encounter_id, procedure_id。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
