# dws_od_outp_settlement_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_od_outp_settlement_d` |
| 对象类型 | TABLE |
| 表注释 | dws_运营决策(od)_门急诊结算宽表 |
| 字段数 | 75 |
| 主键 | `hosp_scope_soid`, `sys_soid`, `settlement_id` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `settlement_id` | character varying | 64 | — | — | 是 | 是 | — | 结算单标识；数据库主键；粒度：一行一笔结算 |
| 2 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院机构SOID；数据库主键；粒度：一行一笔结算 |
| 3 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID；数据库主键；粒度：一行一笔结算 |
| 4 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键；数据库实际字段 |
| 5 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码；数据库实际字段 |
| 6 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID；数据库实际字段 |
| 7 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 8 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源；数据库实际字段 |
| 9 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除；数据库实际字段 |
| 10 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间；数据库实际字段 |
| 11 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改日期时间；数据库实际字段 |
| 12 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间；数据库实际字段 |
| 13 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码；数据库实际字段 |
| 14 | `charge_id` | character varying | 64 | — | — | 否 | 否 | — | 收款标识；数据库实际字段 |
| 15 | `statement_id` | character varying | 64 | — | — | 否 | 否 | — | 结账单标识；数据库实际字段 |
| 16 | `bill_id` | character varying | 64 | — | — | 否 | 否 | — | 账单标识；数据库实际字段 |
| 17 | `settlement_seq_no` | character varying | 64 | — | — | 否 | 否 | — | 结算单流水号；数据库实际字段 |
| 18 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 个人信息标识；数据库实际字段 |
| 19 | `personal_identity_id` | character varying | 64 | — | — | 否 | 否 | — | 身份标识信息标识；数据库实际字段 |
| 20 | `identity_no` | character varying | 64 | — | — | 否 | 否 | — | 身份标识号码；数据库实际字段 |
| 21 | `biz_role_id` | character varying | 64 | — | — | 否 | 否 | — | 角色标识；数据库实际字段 |
| 22 | `gender_key` | numeric | — | 19 | 0 | 否 | 否 | — | 性别代理键；数据库实际字段 |
| 23 | `gender_no` | character varying | 32 | — | — | 否 | 否 | — | 性别编码；数据库实际字段 |
| 24 | `gender_name` | character varying | 64 | — | — | 否 | 否 | — | 性别名称；数据库实际字段 |
| 25 | `full_name` | character varying | 128 | — | — | 否 | 否 | — | 患者姓名；数据库实际字段 |
| 26 | `birth_date` | timestamp without time zone | — | — | — | 否 | 否 | — | 出生日期；数据库实际字段 |
| 27 | `age` | character varying | 32 | — | — | 否 | 否 | — | 年龄；数据库实际字段 |
| 28 | `medinsur_reimburse_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医保报销类型代理键；数据库实际字段 |
| 29 | `medinsur_reimburse_type_no` | character varying | 64 | — | — | 否 | 否 | — | 医保报销类型编码；数据库实际字段 |
| 30 | `medinsur_reimburse_type_name` | character varying | 64 | — | — | 否 | 否 | — | 医保报销类型名称；数据库实际字段 |
| 31 | `settlement_status_key` | numeric | — | 19 | 0 | 否 | 否 | — | 结算单结算状态代理键；数据库实际字段 |
| 32 | `settlement_status_no` | character varying | 64 | — | — | 否 | 否 | — | 结算单结算状态编码；数据库实际字段 |
| 33 | `settlement_status_name` | character varying | 64 | — | — | 否 | 否 | — | 结算单结算状态名称；数据库实际字段 |
| 34 | `settlement_account_status` | character varying | 64 | — | — | 否 | 否 | — | 结算单会计状态；数据库实际字段 |
| 35 | `settlement_account_status_no` | character varying | 64 | — | — | 否 | 否 | — | 结算单会计状态编码；数据库实际字段 |
| 36 | `settlement_account_status_name` | character varying | 64 | — | — | 否 | 否 | — | 结算单会计状态名称；数据库实际字段 |
| 37 | `settlement_standard_amount` | numeric | — | 16 | 6 | 否 | 否 | — | 结算单标准金额；数据库实际字段 |
| 38 | `settlement_retail_amount` | numeric | — | 16 | 6 | 否 | 否 | — | 结算单零售金额；数据库实际字段 |
| 39 | `settlement_discount_amount` | numeric | — | 16 | 6 | 否 | 否 | — | 结算单优惠金额；数据库实际字段 |
| 40 | `settlement_insur_reim_amount` | numeric | — | 16 | 6 | 否 | 否 | — | 结算单医保报销金额；数据库实际字段 |
| 41 | `settlement_self_paying_amount` | numeric | — | 16 | 6 | 否 | 否 | — | 结算单自负金额；数据库实际字段 |
| 42 | `settlement_rounding_amount` | numeric | — | 16 | 6 | 否 | 否 | — | 结算单舍入金额；数据库实际字段 |
| 43 | `refund_settlement_id` | character varying | 64 | — | — | 否 | 否 | — | 退费结算单标识；数据库实际字段 |
| 44 | `created_by` | character varying | 64 | — | — | 否 | 否 | — | 创建人员标识；数据库实际字段 |
| 45 | `create_employee_no` | character varying | 64 | — | — | 否 | 否 | — | 创建人员编码；数据库实际字段 |
| 46 | `payment_settled_by` | character varying | 64 | — | — | 否 | 否 | — | 支付结算人员标识；数据库实际字段 |
| 47 | `payment_settled_employee_no` | character varying | 64 | — | — | 否 | 否 | — | 支付结算人员编码；数据库实际字段 |
| 48 | `settled_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 结算日期时间；数据库实际字段 |
| 49 | `chrg_win_id` | character varying | 64 | — | — | 否 | 否 | — | 收费窗口标识；数据库实际字段 |
| 50 | `pos_code` | character varying | 64 | — | — | 否 | 否 | — | 业务操作点代码；数据库实际字段 |
| 51 | `valid_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 有效标志；1:是,0:否 |
| 52 | `bill_type_id` | character varying | 64 | — | — | 否 | 否 | — | 账单类型代码；数据库实际字段 |
| 53 | `bill_type_no` | character varying | 64 | — | — | 否 | 否 | — | 账单类型编码；数据库实际字段 |
| 54 | `bill_type_name` | character varying | 128 | — | — | 否 | 否 | — | 账单类型名称；数据库实际字段 |
| 55 | `insu_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 是否医保项目标志；1:是,0:否 |
| 56 | `cash_payamt_fee` | numeric | — | 19 | 6 | 否 | 否 | — | 现金支付；数据库实际字段 |
| 57 | `fund_payamt_fee` | numeric | — | 19 | 6 | 否 | 否 | — | 医保支付金额（基金支付）；数据库实际字段 |
| 58 | `inscp_fee` | numeric | — | 19 | 6 | 否 | 否 | — | 医保范围内费用；数据库实际字段 |
| 59 | `burden_fee` | numeric | — | 19 | 6 | 否 | 否 | — | 减负总费用；数据库实际字段 |
| 60 | `fulamt_ownpay_fee` | numeric | — | 19 | 6 | 否 | 否 | — | 自费费用；数据库实际字段 |
| 61 | `hifp_fee` | numeric | — | 19 | 6 | 否 | 否 | — | 医保统筹支付；数据库实际字段 |
| 62 | `hifmi_fee` | numeric | — | 19 | 6 | 否 | 否 | — | 大病支付；数据库实际字段 |
| 63 | `acct_fee` | numeric | — | 19 | 6 | 否 | 否 | — | 个帐支付；数据库实际字段 |
| 64 | `psn_fee` | numeric | — | 19 | 6 | 否 | 否 | — | 个人支付；数据库实际字段 |
| 65 | `medinsur_category_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医保分类代理键；数据库实际字段 |
| 66 | `medinsur_category_no` | character varying | 64 | — | — | 否 | 否 | — | 医保分类编码；数据库实际字段 |
| 67 | `total_fee` | numeric | — | 25 | 6 | 否 | 否 | — | 总费用；数据库实际字段 |
| 68 | `medinsur_category_name` | character varying | 64 | — | — | 否 | 否 | — | 医保分类名称；数据库实际字段 |
| 69 | `settlement_qty` | numeric | — | 16 | 0 | 否 | 否 | — | 结帐次数；数据库实际字段 |
| 70 | `drug_fee` | numeric | — | 25 | 6 | 否 | 否 | — | 药品费用；数据库实际字段 |
| 71 | `load_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 载入时间；数据库实际字段 |
| 72 | `statistic_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 统计标志；1:是,0:否 |
| 73 | `pos_no` | character varying | 64 | — | — | 否 | 否 | — | 业务操作点编码；数据库实际字段 |
| 74 | `pos_name` | character varying | 128 | — | — | 否 | 否 | — | 业务操作点名称；数据库实际字段 |
| 75 | `source_encounter_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识；数据库实际字段 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；75 列，主键 hosp_scope_soid, sys_soid, settlement_id。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
