# dim_hai_dict_resis_mechan

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DIM |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dim_hai_dict_resis_mechan` |
| 对象类型 | TABLE |
| 表注释 | dim_医院感染(hai)_院感多重耐药机制 |
| 字段数 | 10 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键 |
| 2 | `hospital_no` | character varying | 32 | — | — | 否 | 否 | — | 医院代码 |
| 3 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 4 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 5 | `resis_mechan_key` | numeric | — | 19 | 0 | 否 | 否 | — | 耐药机制代理键 |
| 6 | `resis_mechan_code` | character varying | 32 | — | — | 否 | 否 | — | 耐药机制编码 |
| 7 | `resis_mechan_name` | character varying | 256 | — | — | 否 | 否 | — | 耐药机制名称 01：耐甲氧西林金黄色葡萄球菌（MRSA）02：耐万古霉菌肠球菌（VRE）03：耐碳青霉烯类抗菌药物大肠埃希菌（CRE）04：耐碳青霉烯类抗菌药物肺炎克雷伯菌(CRE) 05：耐碳青霉烯类抗菌药物鲍曼不动杆菌（CR-AB）06：耐碳青霉烯类抗菌药铜绿假单胞菌（CR-PA）07：多重耐药/泛耐药铜绿假单胞菌(MDRPA) 08：多重耐药/泛耐药鲍曼不动杆菌(MDRAB) 09：其他多重... [chars 0..200; next cell_char_offset=200] |
| 8 | `sys_soid` | character varying | 32 | — | — | 否 | 否 | — | 系统ID |
| 9 | `is_current` | numeric | — | 4 | 0 | 否 | 否 | 1 | 是否有效 |
| 10 | `hosp_scope_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院机构SOID |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；10 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
