# ads_inp_ren_iga_dis_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_inp_ren_iga_dis_d` |
| 对象类型 | TABLE |
| 表注释 | ads_住院(inp)_肾病专业IgA肾病出院汇总表 |
| 字段数 | 25 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 2 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院维度键 |
| 3 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间代理键（出院） |
| 4 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室维度键（住院就诊当前科室） |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院范围标识 |
| 6 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统标识 |
| 7 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型维度键 |
| 8 | `doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 主治医生维度键 |
| 9 | `ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 病区维度键 |
| 10 | `current_medical_group_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗组维度键 |
| 11 | `discharge_outcome_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院情况维度键 |
| 12 | `discharge_diag_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院诊断维度键 |
| 13 | `gender_key` | numeric | — | 19 | 0 | 否 | 否 | — | 性别维度键 |
| 14 | `iga_preop_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 2周内完成术前检查的IgA肾病肾活检出院人次 |
| 15 | `iga_biopsy_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | IgA肾病肾活检出院人次 |
| 16 | `iga_stain_norm_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术后2周内规范完成肾脏病理切片染色的IgA肾病肾活检出院人次 |
| 17 | `iga_stained_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 完成肾脏病理切片染色的IgA肾病肾活检出院人次 |
| 18 | `iga_pathtype_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术后2周内完成肾脏病理分型诊断的IgA肾病肾活检出院人次 |
| 19 | `iga_pathdiag_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 完成肾脏病理诊断的IgA肾病肾活检出院人次 |
| 20 | `iga_ras_use_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 使用RAS阻断剂的IgA肾病出院人次 |
| 21 | `iga_ras_ind_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 适合使用RAS阻断剂的IgA肾病出院人次 |
| 22 | `iga_dis_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | IgA肾病出院人次 |
| 23 | `iga_bx_compl_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 肾活检发生严重并发症的IgA肾病出院人次 |
| 24 | `iga_is_compl_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 应用激素免疫抑制剂治疗6个月内出现严重并发症的IgA肾病出院人次 |
| 25 | `iga_immunosupp_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 应用激素免疫抑制剂治疗的IgA肾病出院人次 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；25 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
