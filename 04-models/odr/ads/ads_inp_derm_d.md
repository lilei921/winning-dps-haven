# ads_inp_derm_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_inp_derm_d` |
| 对象类型 | TABLE |
| 表注释 | ADS_皮肤性病(derm)_皮肤和性传播疾病住院出院汇总表 |
| 字段数 | 19 |
| 主键 | `time_key`, `hospital_key`, `dept_key` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 2 | `hospital_key` | numeric | — | 19 | 0 | 是 | 是 | — | 机构维度键 |
| 3 | `time_key` | timestamp without time zone | — | — | — | 是 | 是 | — | 时间维度键 (YYYYMMDD, discharge_time) |
| 4 | `dept_key` | numeric | — | 19 | 0 | 是 | 是 | — | 科室维度键 (exec_dept_key) |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 机构SOID |
| 6 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统SOID |
| 7 | `inp_pat_cnt_qty` | numeric | — | 20 | 0 | 否 | 否 | — | 出院人次 |
| 8 | `inp_pat_dcnt_qty` | numeric | — | 20 | 0 | 否 | 否 | — | 出院人数 |
| 9 | `derm_sle_qty` | numeric | — | 20 | 0 | 否 | 否 | — | 住院系统性红斑狼疮患者人数 |
| 10 | `derm_le_isa2_qty` | numeric | — | 20 | 0 | 否 | 否 | — | 住院SLE使用两种及以上免疫抑制剂人数 |
| 11 | `derm_le_bio_qty` | numeric | — | 20 | 0 | 否 | 否 | — | 住院SLE使用生物制剂人数 |
| 12 | `derm_dle_qty` | numeric | — | 20 | 0 | 否 | 否 | — | 住院盘状红斑狼疮患者人数 |
| 13 | `derm_dle_bio_qty` | numeric | — | 20 | 0 | 否 | 否 | — | 住院DLE使用生物制剂人数 |
| 14 | `derm_psor_qty` | numeric | — | 20 | 0 | 否 | 否 | — | 住院银屑病患者人数 |
| 15 | `derm_psor_bio_qty` | numeric | — | 20 | 0 | 否 | 否 | — | 住院银屑病使用生物制剂治疗人数 |
| 16 | `derm_psor_trad_qty` | numeric | — | 20 | 0 | 否 | 否 | — | 住院银屑病使用传统系统治疗人数 |
| 17 | `derm_psor_uv_qty` | numeric | — | 20 | 0 | 否 | 否 | — | 住院银屑病使用紫外线治疗人数 |
| 18 | `derm_syph_l_qty` | numeric | — | 20 | 0 | 否 | 否 | — | 住院一期二期隐性梅毒患者人数 |
| 19 | `derm_syph_l_bpg_qty` | numeric | — | 20 | 0 | 否 | 否 | — | 住院一期二期隐性梅毒使用苄星青霉素治疗人数 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；19 列，主键 time_key, hospital_key, dept_key。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
