# dws_inp_pai_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_inp_pai_d` |
| 对象类型 | TABLE |
| 表注释 | dws_疼痛科住院患者出院业务表 |
| 字段数 | 41 |
| 主键 | `encounter_id`, `hosp_scope_soid`, `sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院范围SOID，HOSP_SCOPE级数据标识 |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID，系统级数据标识 |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键，关联dim_hospital |
| 4 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码，医院业务编码 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构SOID，医院SOID标识 |
| 6 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳，源表ETL时间 |
| 7 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源，数据来源标识 |
| 8 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志，0:正常 1:删除 |
| 9 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间，数据流水创建时间 |
| 10 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 修改时间，数据流水修改时间 |
| 11 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间，ETL数据加载时间 |
| 12 | `encounter_id` | character varying | 64 | — | — | 是 | 是 | — | 就诊标识，PK，关联DWS_INP_ENCOUNTER_D |
| 13 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识，关联DWS_INP_ENCOUNTER_D |
| 14 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键，关联dim_encounter_type |
| 15 | `encounter_type_code` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型代码 |
| 16 | `encounter_type_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型编码 |
| 17 | `encounter_type_name` | character varying | 128 | — | — | 否 | 否 | — | 就诊类型名称，急诊/门诊/住院/体检等 |
| 18 | `discharge_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 出院时间，核心时间字段 |
| 19 | `primary_diag_key` | numeric | — | 19 | 0 | 否 | 否 | — | 主要诊断代理键，关联dim_diag |
| 20 | `primary_diag_code` | character varying | 64 | — | — | 否 | 否 | — | 主要诊断代码，ICD-10编码 |
| 21 | `primary_diag_name` | character varying | 256 | — | — | 否 | 否 | — | 主要诊断名称 |
| 22 | `diag_code_set` | text | — | — | — | 否 | 否 | — | 诊断代码集，JSON格式所有出院诊断编码，用于诊断标签判定 |
| 23 | `phn_diag_flag` | numeric | — | 4 | 0 | 否 | 否 | — | PHN诊断标志，1:诊断包含带状疱疹后神经痛(B02.2),0:否; TERM物化:DIAGNOSIS_CODE IN {B02.2} |
| 24 | `canpain_diag_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 癌症疼痛诊断标志，1:诊断包含癌症疼痛(R52.1/R52.2/R52.9),0:否; TERM物化:DIAGNOSIS_CODE IN {R52.1,R52.2,R52.9} |
| 25 | `surg_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 疼痛手术治疗标志，1:行疼痛相关手术(颅和周围神经破坏术04.2x/神经刺激器导线置入03.9300+04.9200/输注泵置入86.0600+86.0601),0:否; DICT物化:DICT_SURG_OPERATION.手术编码 IN (04.2x全系列;03.9300;04.9200;86.0600;86.0601) |
| 26 | `surg_comp_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 疼痛手术并发症标志，1:术后发生并发症(感染/出血/气胸/神经功能障碍/器官组织损伤/全脊髓麻醉),0:否; DICT物化:DICT_COMPLICATION.并发症类型 IN (感染,出血,气胸,神经功能障碍,器官组织损伤,全脊髓麻醉) |
| 27 | `phn_1ldrug_flag` | numeric | — | 4 | 0 | 否 | 否 | — | PHN一线药物使用标志，1:使用PHN一线药物(钙离子通道调节剂/钠离子通道阻断剂/抗抑郁药),0:否; DICT物化:DICT_DRUG.药理分类 IN (钙通道调节剂,钠通道阻断剂,抗抑郁药) |
| 28 | `opioid_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 阿片类药物使用标志，1:使用阿片类药物治疗,0:否; DICT物化:DICT_DRUG.药理分类 IN (阿片类药物) |
| 29 | `surg_death_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 疼痛手术术后院内死亡标志，1:出院方式为死亡(术后院内死亡),0:否; DICT物化:DICT_DISCHARGE.离院方式 IN (死亡) |
| 30 | `paineval_8h_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 入院8h内疼痛评估完成标志，1:入院8h内使用VAS/NRS/VRS/FPS-R完成疼痛程度评估,0:否 |
| 31 | `phn_first_diag_flag` | numeric | — | 4 | 0 | 否 | 否 | — | PHN初诊标志，1:本机构首次诊断带状疱疹后神经痛(B02.2),0:非初诊 |
| 32 | `phn_trt_eff_flag` | numeric | — | 4 | 0 | 否 | 否 | — | PHN治疗后有效缓解标志，1:住院治疗1周后VAS/NRS疼痛评分较基线降低≥30%,0:无效 |
| 33 | `canpain_trt_eff_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 癌症疼痛治疗后有效缓解标志，1:满足(评分<3分/降>50%/药物减>50%/爆发痛<3次/d/功能改善)任一条,0:无效 |
| 34 | `trt_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 治疗标志，1:出院记录中接受过相关治疗（通用，跨PHN/CANPAIN复用）,0:否 |
| 35 | `mentaleval_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 精神心理评估完成标志，1:使用GAD-7/PHQ-9或其他量表完成精神心理评估,0:否 |
| 36 | `modsev_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 中重度疼痛标志，1:VAS或NRS疼痛评分≥4分（跨PHN/CANPAIN/随访复用）,0:否 |
| 37 | `fulleval_24h_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 入院24h内疼痛全面评估完成标志，1:入院24h内使用BPI等方法完成疼痛程度/性质/部位全面评估,0:否 |
| 38 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键，关联dim_dept |
| 39 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 科室标识，科室源系统ID |
| 40 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 科室编码，科室业务编码 |
| 41 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 科室名称，科室业务名称 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；41 列，主键 encounter_id, hosp_scope_soid, sys_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
