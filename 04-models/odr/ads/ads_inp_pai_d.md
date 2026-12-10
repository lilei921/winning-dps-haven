# ads_inp_pai_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_inp_pai_d` |
| 对象类型 | TABLE |
| 表注释 | ADS_住院(inp)_疼痛专业-住院疼痛评估与治疗汇总表（非快照类） |
| 字段数 | 28 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 2 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院维度键 |
| 3 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间代理键（对应分析维度：时间） |
| 4 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室维度键（分析维度-出院科室） |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院范围标识 |
| 6 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统标识 |
| 7 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 |
| 8 | `gender_key` | numeric | — | 19 | 0 | 否 | 否 | — | 性别维度键 |
| 9 | `medinsur_category_key` | numeric | — | 19 | 0 | 否 | 否 | — | medinsur_category代理键 |
| 10 | `dis_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 出院人次（同期住院患者总例数） |
| 11 | `paineval_8h_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 入院8h内完成疼痛程度评估出院人次 |
| 12 | `fulleval_24h_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 入院24h内完成疼痛全面评估出院人次 |
| 13 | `phn_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | PHN出院人次 |
| 14 | `phn_first_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | PHN初诊出院人次 |
| 15 | `phn_first_1ldrug_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 使用一线药物的PHN初诊出院人次 |
| 16 | `phn_trt_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 治疗的PHN出院人次 |
| 17 | `phn_trt_eff_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 治疗后有效缓解的PHN出院人次 |
| 18 | `phn_surg_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | PHN手术治疗出院人次 |
| 19 | `phn_surg_comp_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | PHN手术后发生并发症出院人次 |
| 20 | `phn_mentaleval_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 进行精神心理评估的PHN出院人次 |
| 21 | `canpain_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 癌症疼痛出院人次 |
| 22 | `canpain_fulleval_24h_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 入院24h内完成全面评估的癌症疼痛出院人次 |
| 23 | `canpain_modsev_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 中重度癌症疼痛出院人次 |
| 24 | `canpain_modsev_opioid_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 使用阿片类药物的中重度癌症疼痛出院人次 |
| 25 | `canpain_trt_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 治疗的癌症疼痛出院人次 |
| 26 | `canpain_trt_eff_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 治疗后有效缓解的癌症疼痛出院人次 |
| 27 | `canpain_surg_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 癌症疼痛手术治疗出院人次 |
| 28 | `canpain_surg_death_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术后院内死亡的癌症疼痛手术出院人次 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；28 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
