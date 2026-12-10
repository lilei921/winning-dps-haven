# ads_endo_inp_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_endo_inp_d` |
| 对象类型 | TABLE |
| 表注释 | 内分泌科住院汇总表 |
| 字段数 | 29 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 18 | 0 | 否 | 否 | — | 医院键 |
| 2 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间键（出院日期） |
| 3 | `dept_key` | numeric | — | 18 | 0 | 否 | 否 | — | 科室键 |
| 4 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 院区代码 |
| 5 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统代码 |
| 6 | `endo_dept_qty` | numeric | — | 10 | 0 | 否 | 否 | — | 内分泌科年出院患者例数 |
| 7 | `endo_t2dm_qty` | numeric | — | 10 | 0 | 否 | 否 | — | 2型糖尿病出院患者例数 |
| 8 | `endo_t2dm_cv_scrn_qty` | numeric | — | 10 | 0 | 否 | 否 | — | 2型糖尿病出院患者中完成血糖、血压和血脂监测例数 |
| 9 | `endo_t2dm_dr_scrn_qty` | numeric | — | 10 | 0 | 否 | 否 | — | 2型糖尿病出院患者中完成视网膜病变筛查例数 |
| 10 | `endo_t2dm_dkd_eval_qty` | numeric | — | 10 | 0 | 否 | 否 | — | 2型糖尿病出院患者中完成糖尿病肾病评估例数 |
| 11 | `endo_t2dm_dpn_eval_qty` | numeric | — | 10 | 0 | 否 | 否 | — | 2型糖尿病出院患者中完成周围神经病变评估例数 |
| 12 | `endo_t2dm_as_eval_qty` | numeric | — | 10 | 0 | 否 | 否 | — | 2型糖尿病出院患者中完成动脉粥样硬化病变评估例数 |
| 13 | `endo_t2dm_df_eval_qty` | numeric | — | 10 | 0 | 否 | 否 | — | 2型糖尿病出院患者中完成糖尿病足评估例数 |
| 14 | `endo_t2dm_sevcomp_mdt_qty` | numeric | — | 10 | 0 | 否 | 否 | — | 2型糖尿病难治严重并发症患者治疗前多学科会诊例数 |
| 15 | `endo_gd_qty` | numeric | — | 10 | 0 | 否 | 否 | — | 甲状腺功能亢进症出院患者例数 |
| 16 | `endo_gd_trab_test_qty` | numeric | — | 10 | 0 | 否 | 否 | — | 甲状腺功能亢进症出院患者中完成TRAb/TSI抗体检测例数 |
| 17 | `endo_tao_qty` | numeric | — | 10 | 0 | 否 | 否 | — | 甲状腺功能障碍性突眼出院患者例数 |
| 18 | `endo_tao_img_coll_qty` | numeric | — | 10 | 0 | 否 | 否 | — | 甲状腺功能障碍性突眼标准化眼征图像采集例数 |
| 19 | `endo_thca_qty` | numeric | — | 10 | 0 | 否 | 否 | — | 甲状腺癌出院患者例数 |
| 20 | `endo_thca_cyto_test_qty` | numeric | — | 10 | 0 | 否 | 否 | — | 甲状腺癌术前细胞学基因检查例数 |
| 21 | `endo_rh_qty` | numeric | — | 10 | 0 | 否 | 否 | — | 难治性高血压出院患者例数 |
| 22 | `endo_rh_arr_test_qty` | numeric | — | 10 | 0 | 否 | 否 | — | 上述难治性高血压出院患者中接受肾素醛固酮比值检测例数 |
| 23 | `endo_acro_qty` | numeric | — | 10 | 0 | 否 | 否 | — | 肢端肥大症患者出院患者例数 |
| 24 | `endo_acro_igf1_test_qty` | numeric | — | 10 | 0 | 否 | 否 | — | 肢端肥大症患者出院患者中IGF-1检测完成的例数 |
| 25 | `endo_cs_qty` | numeric | — | 10 | 0 | 否 | 否 | — | 库欣综合征出院患者例数 |
| 26 | `endo_cs_dex_test_qty` | numeric | — | 10 | 0 | 否 | 否 | — | 上述库欣综合征出院患者中完成地塞米松试验的例数 |
| 27 | `endo_op_qty` | numeric | — | 10 | 0 | 否 | 否 | — | 骨质疏松症出院患者例数 |
| 28 | `endo_op_frax_eval_qty` | numeric | — | 10 | 0 | 否 | 否 | — | 上述骨质疏松症出院患者中完成骨折风险评估的例数 |
| 29 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 抽取时间 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；29 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
