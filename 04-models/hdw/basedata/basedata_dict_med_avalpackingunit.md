# basedata_dict_med_avalpackingunit

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `basedata_dict_med_avalpackingunit` |
| 对象类型 | TABLE |
| 表注释 | — |
| 字段数 | 6 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `medicine_oid` | character varying(255) | 255 | — | — | 否 | 否 | — | 主表药品商品标识 |
| 2 | `pack_unit_code` | character varying(255) | 255 | — | — | 否 | 否 | — | 包装单位代码 |
| 3 | `convert_factor_denominator` | character varying(255) | 255 | — | — | 否 | 否 | — | 换算系数分母 |
| 4 | `convert_factor_numerator` | character varying(255) | 255 | — | — | 否 | 否 | — | 换算系数分子 |
| 5 | `seq_no` | character varying(255) | 255 | — | — | 否 | 否 | — | 排序序号 |
| 6 | `enabled_flag` | character varying(64) | 64 | — | — | 否 | 否 | — | 启用标志 |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；6 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
