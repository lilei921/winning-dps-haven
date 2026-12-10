# ads_inp_pop_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_inp_pop_d` |
| 对象类型 | TABLE |
| 表注释 | ADS层-盆腔器官脱垂手术出院质控汇总 |
| 字段数 | 41 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 2 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院维度键 |
| 3 | `time_key` | timestamp without time zone | — | — | — | 否 | 是 | — | 时间代理键（出院） |
| 4 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室维度键（来自就诊模型current_dept_key） |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院范围标识 |
| 6 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统标识 |
| 7 | `gender_key` | numeric | — | 19 | 0 | 否 | 否 | — | 性别维度键 |
| 8 | `addr_province_key` | numeric | — | 19 | 0 | 否 | 否 | — | 地址-省代理键 |
| 9 | `addr_city_key` | numeric | — | 19 | 0 | 否 | 否 | — | 地址-市代理键 |
| 10 | `addr_county_key` | numeric | — | 19 | 0 | 否 | 否 | — | 地址-县代理键 |
| 11 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 |
| 12 | `current_medical_group_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗组代理键 |
| 13 | `doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 主治医生代理键 |
| 14 | `ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 病区代理键 |
| 15 | `discharge_outcome_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院情况代理键 |
| 16 | `discharge_diag_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院诊断代理键 |
| 17 | `medinsur_category_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医保类别代理键 |
| 18 | `pop_docqual_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 主刀医师资质符合的盆腔器官脱垂手术出院患者人次 |
| 19 | `pop_dis_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 盆腔器官脱垂手术出院患者总人次 |
| 20 | `pop_dxok_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 诊断规范的盆腔器官脱垂手术出院患者人次 |
| 21 | `pop_mdt_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 需MDT且已接受治疗干预的盆腔器官脱垂手术出院患者人次 |
| 22 | `pop_mdtreq_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 需MDT治疗干预的盆腔器官脱垂手术出院患者人次 |
| 23 | `pop_preass_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术前适用项目评估完整的盆腔器官脱垂手术出院患者人次 |
| 24 | `pop_meshind_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 网片使用指征符合的盆腔器官脱垂手术出院患者人次 |
| 25 | `pop_mesh_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 实际植入网片的盆腔器官脱垂手术出院患者人次 |
| 26 | `pop_oprec_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 手术记录规范的盆腔器官脱垂手术出院患者人次 |
| 27 | `pop_meshreg_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 网片植入告知登记及条码完整的盆腔器官脱垂手术出院患者人次 |
| 28 | `pop_abxok_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 预防性抗菌药物使用规范的盆腔器官脱垂手术出院患者人次 |
| 29 | `pop_abx_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 实际使用抗菌药物的盆腔器官脱垂手术出院患者人次 |
| 30 | `pop_pathok_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 病理资料完善的盆腔器官脱垂手术出院患者人次 |
| 31 | `pop_path_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 有病理标本的盆腔器官脱垂手术出院患者人次 |
| 32 | `pop_comp30_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术后30天内发生规定并发症的盆腔器官脱垂手术出院患者人次 |
| 33 | `pop_fu30_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术后30天内完成随访的盆腔器官脱垂手术出院患者人次 |
| 34 | `pop_edu_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术后接受书面宣教的盆腔器官脱垂手术出院患者人次 |
| 35 | `pop_recur2y_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术后2年内复发的盆腔器官脱垂手术出院患者人次 |
| 36 | `pop_fu5y_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术后5年内按规范定期随访的盆腔器官脱垂手术出院患者人次 |
| 37 | `pop_stay_day_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 盆腔器官脱垂手术出院患者占用总床日数 |
| 38 | `pop_inp_amt` | numeric | — | 19 | 4 | 否 | 否 | — | 盆腔器官脱垂手术出院患者住院总费用 |
| 39 | `pop_drug_amt` | numeric | — | 19 | 4 | 否 | 否 | — | 盆腔器官脱垂手术出院患者住院药品总费用 |
| 40 | `pop_oper_amt` | numeric | — | 19 | 4 | 否 | 否 | — | 盆腔器官脱垂手术出院患者住院手术治疗总费用 |
| 41 | `pop_dspmat_amt` | numeric | — | 19 | 4 | 否 | 否 | — | 盆腔器官脱垂手术出院患者住院手术用一次性医用材料总费用 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；41 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
