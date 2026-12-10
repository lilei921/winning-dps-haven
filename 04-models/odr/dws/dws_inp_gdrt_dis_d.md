# dws_inp_gdrt_dis_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_inp_gdrt_dis_d` |
| 对象类型 | TABLE |
| 表注释 | 住院广东限制类技术出院事实表 |
| 字段数 | 44 |
| 主键 | `encounter_id`, `sys_soid`, `hosp_scope_soid` |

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
| 12 | `encounter_id` | character varying | 64 | — | — | 是 | 是 | — | 就诊标识；关联DWS_INP_ENCOUNTER_D |
| 13 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识；关联DWS_INP_ENCOUNTER_D |
| 14 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院科室代理键；关联dim_dept |
| 15 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 出院科室标识 |
| 16 | `dept_no` | character varying | 32 | — | — | 否 | 否 | — | 出院科室编号 |
| 17 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 出院科室名称 |
| 18 | `discharged_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 出院时间；指标统计时间：出院时间（与清单事件时间字段 discharge_time 对应）；死亡/结算/再住院类指标亦按出院时间统计；无需单独 STAT_DATE |
| 19 | `actual_inpat_days` | numeric | — | 8 | 0 | 否 | 否 | — | 实际住院天数；出院患者占用床日数 |
| 20 | `total_fee_amt` | numeric | — | 18 | 2 | 否 | 否 | — | 住院总费用；出院结算金额，单位元 |
| 21 | `cvd_interv_tech_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 心血管疾病介入诊疗技术标志；1:是(心血管疾病介入诊疗技术),0:否; DICT物化:dim_tech_restricted.tech_restricted_name IN (心血管疾病介入诊疗技术) |
| 22 | `comp_interv_tech_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 综合介入诊疗技术标志；1:是(综合介入诊疗技术),0:否; DICT物化:dim_tech_restricted.tech_restricted_name IN (综合介入诊疗技术) |
| 23 | `periph_vasc_interv_tech_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 外周血管介入诊疗技术标志；1:是(外周血管介入诊疗技术),0:否; DICT物化:dim_tech_restricted.tech_restricted_name IN (外周血管介入诊疗技术) |
| 24 | `neuro_vasc_interv_tech_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 神经血管介入诊疗技术标志；1:是(神经血管介入诊疗技术),0:否; DICT物化:dim_tech_restricted.tech_restricted_name IN (神经血管介入诊疗技术) |
| 25 | `spine_endo_tech_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 脊柱内镜诊疗技术标志；1:是(脊柱内镜诊疗技术),0:否; DICT物化:dim_tech_restricted.tech_restricted_name IN (脊柱内镜诊疗技术) |
| 26 | `arthroscopy_tech_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 关节镜诊疗技术标志；1:是(关节镜诊疗技术),0:否; DICT物化:dim_tech_restricted.tech_restricted_name IN (关节镜诊疗技术) |
| 27 | `hip_replacement_tech_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 人工髋关节置换技术标志；1:是(人工髋关节置换技术),0:否; DICT物化:dim_tech_restricted.tech_restricted_name IN (人工髋关节置换技术) |
| 28 | `knee_replacement_tech_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 人工膝关节置换技术标志；1:是(人工膝关节置换技术),0:否; DICT物化:dim_tech_restricted.tech_restricted_name IN (人工膝关节置换技术) |
| 29 | `resp_endo_tech_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 呼吸内镜诊疗技术标志；1:是(呼吸内镜诊疗技术),0:否; DICT物化:dim_tech_restricted.tech_restricted_name IN (呼吸内镜诊疗技术) |
| 30 | `gi_endo_tech_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 消化内镜诊疗技术标志；1:是(消化内镜诊疗技术),0:否; DICT物化:dim_tech_restricted.tech_restricted_name IN (消化内镜诊疗技术) |
| 31 | `nasal_endo_tech_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 鼻科内镜诊疗技术标志；1:是(鼻科内镜诊疗技术),0:否; DICT物化:dim_tech_restricted.tech_restricted_name IN (鼻科内镜诊疗技术) |
| 32 | `larynx_endo_tech_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 咽喉内镜诊疗技术标志；1:是(咽喉内镜诊疗技术),0:否; DICT物化:dim_tech_restricted.tech_restricted_name IN (咽喉内镜诊疗技术) |
| 33 | `thoracic_endo_tech_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 胸外科内镜诊疗技术标志；1:是(胸外科内镜诊疗技术),0:否; DICT物化:dim_tech_restricted.tech_restricted_name IN (胸外科内镜诊疗技术) |
| 34 | `gyne_endo_tech_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 妇科内镜诊疗技术标志；1:是(妇科内镜诊疗技术),0:否; DICT物化:dim_tech_restricted.tech_restricted_name IN (妇科内镜诊疗技术) |
| 35 | `uro_endo_tech_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 泌尿外科内镜诊疗技术标志；1:是(泌尿外科内镜诊疗技术),0:否; DICT物化:dim_tech_restricted.tech_restricted_name IN (泌尿外科内镜诊疗技术) |
| 36 | `gen_surg_endo_tech_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 普通外科内镜技术标志；1:是(普通外科内镜技术),0:否; DICT物化:dim_tech_restricted.tech_restricted_name IN (普通外科内镜技术) |
| 37 | `peds_surg_endo_tech_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 小儿外科内镜诊疗技术标志；1:是(小儿外科内镜诊疗技术),0:否; DICT物化:dim_tech_restricted.tech_restricted_name IN (小儿外科内镜诊疗技术) |
| 38 | `peds_resp_endo_tech_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 儿科呼吸内镜技术标志；1:是(儿科呼吸内镜技术),0:否; DICT物化:dim_tech_restricted.tech_restricted_name IN (儿科呼吸内镜技术) |
| 39 | `peds_gi_endo_tech_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 儿科消化内镜诊疗技术标志；1:是(儿科消化内镜诊疗技术),0:否; DICT物化:dim_tech_restricted.tech_restricted_name IN (儿科消化内镜诊疗技术) |
| 40 | `peds_tech_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 儿科技术标志；1:是(儿科技术),0:否; DICT物化:dim_tech_restricted.tech_restricted_name IN (儿科技术) |
| 41 | `gdrt_tech_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 限制类技术标志；1:是(广东省限制类医疗技术),0:否; DICT物化:DICT_GD_RSTECH.限制类技术 |
| 42 | `ura31_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 出院后0-31天非预期再住院标志；1:是(出院后0-31天非预期再住院标志),0:否; TAG物化:出院后0-31天非预期再住院标志 |
| 43 | `gdrt_compl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 限制类技术并发症发生标志；1:是(限制类技术并发症发生标志),0:否; TAG物化:限制类技术并发症发生标志 |
| 44 | `death_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 住院死亡标志；1:是(住院死亡),0:否; 业务活动DTH/死亡时间非空 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；44 列，主键 encounter_id, sys_soid, hosp_scope_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
