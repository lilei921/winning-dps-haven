# ads_outp_derm_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_outp_derm_d` |
| 对象类型 | TABLE |
| 表注释 | ADS_皮肤性病(derm)_皮肤和性传播疾病门急诊就诊汇总表 |
| 字段数 | 53 |
| 主键 | `hospital_key`, `encounter_type_key`, `dept_key`, `time_key` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 2 | `hospital_key` | numeric | — | 19 | 0 | 是 | 是 | — | 机构维度键 |
| 3 | `time_key` | timestamp without time zone | — | — | — | 是 | 是 | — | 时间维度键 (YYYYMMDD, visit_time) |
| 4 | `dept_key` | numeric | — | 19 | 0 | 是 | 是 | — | 科室维度键 (exec_dept_key) |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 机构SOID |
| 6 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统SOID |
| 7 | `encounter_type_key` | numeric | — | 19 | 0 | 是 | 是 | — | 就诊类型维度键 (1:门诊, 2:急诊) |
| 8 | `vst_pat_cnt_qty` | numeric | — | 20 | 0 | 否 | 否 | — | 门急诊就诊人次 |
| 9 | `pat_dcnt_qty` | numeric | — | 20 | 0 | 否 | 否 | — | 门急诊就诊人数 |
| 10 | `sur_opr_cnt_qty` | numeric | — | 20 | 0 | 否 | 否 | — | 门急诊手术例数 |
| 11 | `derm_scopy_qty` | numeric | — | 20 | 0 | 否 | 否 | — | 门急诊开展皮肤镜检查人数 |
| 12 | `derm_rcm_qty` | numeric | — | 20 | 0 | 否 | 否 | — | 门急诊开展皮肤共聚焦检查人数 |
| 13 | `derm_histopath_qty` | numeric | — | 20 | 0 | 否 | 否 | — | 门急诊开展组织病理检查人数 |
| 14 | `derm_le_qty` | numeric | — | 20 | 0 | 否 | 否 | — | 门急诊红斑狼疮患者人数 |
| 15 | `derm_sle_qty` | numeric | — | 20 | 0 | 否 | 否 | — | 门急诊系统性红斑狼疮患者人数 |
| 16 | `derm_dle_qty` | numeric | — | 20 | 0 | 否 | 否 | — | 门急诊盘状红斑狼疮患者人数 |
| 17 | `derm_cle_qty` | numeric | — | 20 | 0 | 否 | 否 | — | 门急诊皮肤型红斑狼疮患者人数 |
| 18 | `derm_le_unspec_qty` | numeric | — | 20 | 0 | 否 | 否 | — | 门急诊红斑狼疮亚型不明确人数 |
| 19 | `derm_le_gcs_qty` | numeric | — | 20 | 0 | 否 | 否 | — | 门急诊SLE使用糖皮质激素治疗人数 |
| 20 | `derm_le_isa2_qty` | numeric | — | 20 | 0 | 否 | 否 | — | 门急诊SLE使用两种及以上免疫抑制剂人数 |
| 21 | `derm_le_bio_qty` | numeric | — | 20 | 0 | 否 | 否 | — | 门急诊SLE使用生物制剂人数 |
| 22 | `derm_le_hcq_qty` | numeric | — | 20 | 0 | 否 | 否 | — | 门急诊SLE使用羟氯喹人数 |
| 23 | `derm_dle_gcs_qty` | numeric | — | 20 | 0 | 否 | 否 | — | 门急诊DLE使用糖皮质激素治疗人数 |
| 24 | `derm_dle_isa2_qty` | numeric | — | 20 | 0 | 否 | 否 | — | 门急诊DLE使用两种及以上免疫抑制剂人数 |
| 25 | `derm_dle_bio_qty` | numeric | — | 20 | 0 | 否 | 否 | — | 门急诊DLE使用生物制剂人数 |
| 26 | `derm_dle_hcq_qty` | numeric | — | 20 | 0 | 否 | 否 | — | 门急诊DLE使用羟氯喹人数 |
| 27 | `derm_dle_thal_qty` | numeric | — | 20 | 0 | 否 | 否 | — | 门急诊DLE使用沙利度胺人数 |
| 28 | `derm_cle_thal_qty` | numeric | — | 20 | 0 | 否 | 否 | — | 门急诊CLE使用沙利度胺人数 |
| 29 | `derm_cle_histopath_qty` | numeric | — | 20 | 0 | 否 | 否 | — | 门急诊CLE开展组织病理检查人数 |
| 30 | `derm_psor_qty` | numeric | — | 20 | 0 | 否 | 否 | — | 门急诊银屑病患者人数 |
| 31 | `derm_psor_plaq_ms_qty` | numeric | — | 20 | 0 | 否 | 否 | — | 门急诊中重度斑块状银屑病患者人数 |
| 32 | `derm_psor_eryth_qty` | numeric | — | 20 | 0 | 否 | 否 | — | 门急诊红皮病型银屑病患者人数 |
| 33 | `derm_psor_arth_qty` | numeric | — | 20 | 0 | 否 | 否 | — | 门急诊关节病型银屑病患者人数 |
| 34 | `derm_psor_pust_qty` | numeric | — | 20 | 0 | 否 | 否 | — | 门急诊脓疱型银屑病患者人数 |
| 36 | `derm_psor_trad_qty` | numeric | — | 20 | 0 | 否 | 否 | — | 门急诊银屑病使用传统系统治疗人数 |
| 37 | `derm_psor_uv_qty` | numeric | — | 20 | 0 | 否 | 否 | — | 门急诊银屑病使用紫外线治疗人数 |
| 38 | `derm_psor_dermoscopy_qty` | numeric | — | 20 | 0 | 否 | 否 | — | 门急诊银屑病开展皮肤镜检查人数 |
| 39 | `derm_psor_rcm_qty` | numeric | — | 20 | 0 | 否 | 否 | — | 门急诊银屑病开展共聚焦检查人数 |
| 40 | `derm_psor_histopath_qty` | numeric | — | 20 | 0 | 否 | 否 | — | 门急诊银屑病开展组织病理检查人数 |
| 41 | `derm_syph12l_qty` | numeric | — | 20 | 0 | 否 | 否 | — | 门急诊一期二期隐性梅毒患者人数 |
| 42 | `derm_syph12l_bpg_qty` | numeric | — | 20 | 0 | 否 | 否 | — | 门急诊一期二期隐性梅毒使用苄星青霉素治疗人数 |
| 43 | `derm_syph12l_ctrx_qty` | numeric | — | 20 | 0 | 否 | 否 | — | 门急诊一期二期隐性梅毒使用头孢曲松治疗人数 |
| 44 | `derm_syph12l_doxy_qty` | numeric | — | 20 | 0 | 否 | 否 | — | 门急诊一期二期隐性梅毒使用多西环素治疗人数 |
| 45 | `derm_ad_qty` | numeric | — | 20 | 0 | 否 | 否 | — | 门急诊特应性皮炎患者人数 |
| 46 | `derm_ad_mild_qty` | numeric | — | 20 | 0 | 否 | 否 | — | 门急诊轻度特应性皮炎患者人数 |
| 47 | `derm_ad_ms_qty` | numeric | — | 20 | 0 | 否 | 否 | — | 门急诊中重度特应性皮炎患者人数 |
| 48 | `derm_ad_comorbid_qty` | numeric | — | 20 | 0 | 否 | 否 | — | 门急诊特应性皮炎共病患者人数 |
| 49 | `derm_ad_isa_jak_lab_qty` | numeric | — | 20 | 0 | 否 | 否 | — | 门急诊特应性皮炎免疫抑制剂/JAK实验室检测人数 |
| 50 | `derm_ad_ms_lab_qty` | numeric | — | 20 | 0 | 否 | 否 | — | 门急诊中重度特应性皮炎实验室检测人数 |
| 51 | `derm_ad_ms_bio_qty` | numeric | — | 20 | 0 | 否 | 否 | — | 门急诊中重度特应性皮炎使用生物制剂人数 |
| 52 | `derm_ad_ms_isa_qty` | numeric | — | 20 | 0 | 否 | 否 | — | 门急诊中重度特应性皮炎使用免疫抑制剂人数 |
| 53 | `derm_ad_ms_gcs_qty` | numeric | — | 20 | 0 | 否 | 否 | — | 门急诊中重度特应性皮炎使用糖皮质激素人数 |
| 54 | `derm_ad_ms_jak_qty` | numeric | — | 20 | 0 | 否 | 否 | — | 门急诊中重度特应性皮炎使用JAK抑制剂人数 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；53 列，主键 hospital_key, encounter_type_key, dept_key, time_key。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
