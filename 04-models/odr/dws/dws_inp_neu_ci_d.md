# dws_inp_neu_ci_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_inp_neu_ci_d` |
| 对象类型 | TABLE |
| 表注释 | dws_神经系统(neu)_脑梗死日粒度业务表 |
| 字段数 | 75 |
| 主键 | `hosp_scope_soid`, `encounter_id`, `sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构SOID |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 4 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 6 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 7 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 8 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志 |
| 9 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 10 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |
| 11 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 12 | `encounter_id` | character varying | 64 | — | — | 是 | 是 | — | 就诊标识 |
| 13 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 |
| 14 | `admission_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 入院时间 |
| 15 | `discharge_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 出院时间 |
| 16 | `death_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 死亡时间 |
| 17 | `oper_key` | numeric | — | 19 | 0 | 否 | 否 | — | 手术操作代理键 |
| 18 | `oper_code` | character varying | 64 | — | — | 否 | 否 | — | 手术操作代码 |
| 19 | `oper_name` | character varying | 256 | — | — | 否 | 否 | — | 手术操作名称 |
| 20 | `oper_type_name` | character varying | 128 | — | — | 否 | 否 | — | 手术类型 |
| 21 | `oper_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 手术开始时间 |
| 22 | `oper_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 手术结束时间 |
| 23 | `onset_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 发病时间 |
| 24 | `arrival_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 到院时间 |
| 25 | `em_visit_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 急诊就诊时间 |
| 26 | `ct_report_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 头颅CT报告时间 |
| 27 | `lab_report_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 实验室报告时间 |
| 28 | `ivt_drug_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 首次静脉溶栓给药时间 |
| 29 | `arterial_puncture_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 动脉穿刺时间 |
| 30 | `reperfusion_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 成功再灌注时间 |
| 31 | `nihss_score` | numeric | — | 10 | 2 | 否 | 否 | — | NIHSS评分 |
| 32 | `mrs_90d_score` | numeric | — | 10 | 2 | 否 | 否 | — | 术后90天mRS评分 |
| 33 | `mtici_grade` | character varying | 32 | — | — | 否 | 否 | — | mTICI分级 |
| 34 | `ci_nihss_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 入院时NIHSS评估完成住院脑梗死患者标志 |
| 35 | `ci_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 住院脑梗死患者标志 |
| 36 | `ci_24hed_ct30m_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 发病24小时内急诊就诊30分钟内头颅CT完成住院脑梗死患者标志 |
| 37 | `ci_24hed_hcct_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 发病24小时内急诊就诊行头颅CT住院脑梗死患者标志 |
| 38 | `ci_24hed_lab45m_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 发病24小时内急诊就诊45分钟内实验室检查完成住院脑梗死患者标志 |
| 39 | `ci_24hed_hlab_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 发病24小时内急诊就诊行实验室检查住院脑梗死患者标志 |
| 40 | `ci_45h_ivt_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 发病4.5小时内静脉溶栓治疗住院脑梗死患者标志 |
| 41 | `ci_45h_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 发病4.5小时内到院住院脑梗死患者标志 |
| 42 | `ci_ivt_dnt60_flag` | numeric | — | 4 | 0 | 否 | 否 | — | DNT小于60分钟静脉溶栓住院脑梗死患者标志 |
| 43 | `ci_ivt_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 静脉溶栓治疗住院脑梗死患者标志 |
| 44 | `ci_6h_alvo_evt_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 发病6小时内行血管内治疗前循环大血管闭塞住院脑梗死患者标志 |
| 45 | `ci_6h_alvo_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 发病6小时内到院前循环大血管闭塞住院脑梗死患者标志 |
| 46 | `ci_apt48_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 入院48小时内抗血小板药物治疗住院脑梗死患者标志 |
| 47 | `ci_ndis_dapt_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 发病24小时内双重强化抗血小板治疗非致残性住院脑梗死患者标志 |
| 48 | `ci_ndis_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 住院非致残性脑梗死患者标志 |
| 49 | `ci_nwlk_dvt48_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 入院48小时内DVT预防不能自行行走住院脑梗死患者标志 |
| 50 | `ci_nwlk_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 不能自行行走住院脑梗死患者标志 |
| 51 | `ci_vasc7_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 住院7天内血管评价完成住院脑梗死患者标志 |
| 52 | `ci_statin_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 住院期间他汀类药物治疗住院脑梗死患者标志 |
| 53 | `ci_af_acg_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 住院期间抗凝治疗脑梗死合并房颤患者标志 |
| 54 | `ci_af_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 住院脑梗死合并房颤患者标志 |
| 56 | `ci_rehab_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 康复评估完成住院脑梗死患者标志 |
| 57 | `ci_disat_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 出院时抗栓药物治疗住院脑梗死患者标志 |
| 58 | `ci_disstat_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 出院时他汀类药物治疗住院脑梗死患者标志 |
| 59 | `ci_htn_ahtn_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 出院时降压药物治疗合并高血压住院脑梗死患者标志 |
| 60 | `ci_htn_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 合并高血压住院脑梗死患者标志 |
| 61 | `ci_dm_adm_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 出院时降糖药物治疗合并糖尿病住院脑梗死患者标志 |
| 62 | `ci_dm_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 合并糖尿病住院脑梗死患者标志 |
| 63 | `ci_af_disacg_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 出院时抗凝药物治疗脑梗死合并房颤患者标志 |
| 64 | `dth_ci_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 住院脑梗死在院死亡标志 |
| 65 | `ci_24hevt_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 发病24小时内行血管内治疗住院脑梗死患者标志 |
| 66 | `ci_24h_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 发病24小时内收治住院脑梗死患者标志 |
| 67 | `ci_24hevt_pimg_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 发病24小时内行血管内治疗术前影像评估完成住院脑梗死患者标志 |
| 68 | `ci_24hevt_dpt90_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 发病24小时内行血管内治疗入院至动脉穿刺90分钟内住院脑梗死患者标志 |
| 69 | `ci_24hevt_prt60_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 发病24小时内行血管内治疗穿刺至再灌注60分钟内住院脑梗死患者标志 |
| 70 | `ci_24hevt_recan_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 发病24小时内行血管内治疗术后即刻脑血管造影提示靶血管成功再通住院脑梗死患者标志 |
| 71 | `ci_24hevt_neoem_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 发病24小时内行血管内治疗术中新发部位栓塞住院脑梗死患者标志 |
| 72 | `ci_24hevt_sich_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 发病24小时内行血管内治疗术后症状性颅内出血住院脑梗死患者标志 |
| 73 | `ci_24hevt_mrs90_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 发病24小时内行血管内治疗术后90天mRS评估完成住院脑梗死患者标志 |
| 74 | `ci_24hevt_mrs02_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 发病24小时内行血管内治疗术后90天mRS良好预后住院脑梗死患者标志 |
| 75 | `dth_ci_24hevt_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 发病24小时内行血管内治疗术后住院期间死亡脑梗死患者标志 |
| 76 | `ci_24hevt_dth90_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 发病24小时内行血管内治疗术后90天死亡脑梗死患者标志 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；75 列，主键 hosp_scope_soid, encounter_id, sys_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
