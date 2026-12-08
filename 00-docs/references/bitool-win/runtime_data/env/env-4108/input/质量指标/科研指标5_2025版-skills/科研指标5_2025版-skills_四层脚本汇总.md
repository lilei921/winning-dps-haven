# 科研指标5_2025版-skills 四层脚本汇总

- 画布名称：科研指标5（2025年版）-skills
- screen_id：500060398682179585
- 画布 ID：500060398682179595
- 可生成口径数量（原子/派生）：3
- 四层全部生成指标数量：0
- 生成时间：2026-12-08 00:00:20

## HSI03034323_1 卫生技术人员数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=未生成，ODS=未生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034323_1 (卫生技术人员数)
-- 表名：ads_hrp_empl_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(empl_id)) molecule_value from ads_hrp_empl_d a WHERE time_key between @kssj and @jssj AND hygienic_personnel_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034323_1 (卫生技术人员数)
-- 表名：DWS_HRP_EMPL_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_HRP_EMPL_D.EMPL_ID)) DWS_VALUE
FROM DWS_HRP_EMPL_D DWS_HRP_EMPL_D
WHERE DWS_HRP_EMPL_D.IS_DEL = 0
  AND DWS_HRP_EMPL_D.HYGIENIC_PERSONNEL_FLAG in (1)
  AND DWS_HRP_EMPL_D.TIME_KEY BETWEEN @kssj AND @jssj;
```

### 未生成说明

HDW: HDW 生成失败：dws层时间字段TIME_KEY给的是CURRENT_DATE-1，HDW层不可追溯。; ODS: 生成函数未返回 ODS SQL

## HSI03034368_1 科技成果转化金额

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=中间库、不生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034368_1 (科技成果转化金额)
-- 表名：ads_edu_tech_transfer_d
-- 生成方式：使用 sql_middle 原始口径

select sum(tech_conv_amt) molecule_value from ads_edu_tech_transfer_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034368_1 (科技成果转化金额)
-- 表名：DWS_EDU_TECH_TRANSFER_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_EDU_TECH_TRANSFER_D.TECH_CONV_FLAG = 1 THEN COALESCE(DWS_EDU_TECH_TRANSFER_D.TRANSFER_AMOUNT, 0) ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_EDU_TECH_TRANSFER_D DWS_EDU_TECH_TRANSFER_D
  WHERE DWS_EDU_TECH_TRANSFER_D.CONTRACT_DATE BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034368_1 (科技成果转化金额)
-- 数据来源：从 DWS 表 DWS_EDU_TECH_TRANSFER_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN SSR_QCTAG_PROJ_TRANS.TECH_CONV_FLAG = '98175' THEN COALESCE(SSR_QCTAG_PROJ_TRANS.TRANS_AMOUNT, 0) ELSE 0 END) HDW_VALUE
FROM SSR_QCTAG_PROJ_TRANS SSR_QCTAG_PROJ_TRANS
  WHERE SSR_QCTAG_PROJ_TRANS.CONTRACT_DATE BETWEEN @kssj AND @jssj
```

### 未生成说明

ODS: 中间库、不生成

## HSI03034323_1 卫生技术人员数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=未生成，ODS=未生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034323_1 (卫生技术人员数)
-- 表名：ads_hrp_empl_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(empl_id)) molecule_value from ads_hrp_empl_d a WHERE time_key between @kssj and @jssj AND hygienic_personnel_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034323_1 (卫生技术人员数)
-- 表名：DWS_HRP_EMPL_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_HRP_EMPL_D.EMPL_ID)) DWS_VALUE
FROM DWS_HRP_EMPL_D DWS_HRP_EMPL_D
WHERE DWS_HRP_EMPL_D.IS_DEL = 0
  AND DWS_HRP_EMPL_D.HYGIENIC_PERSONNEL_FLAG in (1)
  AND DWS_HRP_EMPL_D.TIME_KEY BETWEEN @kssj AND @jssj;
```

### 未生成说明

HDW: HDW 生成失败：dws层时间字段TIME_KEY给的是CURRENT_DATE-1，HDW层不可追溯。; ODS: 生成函数未返回 ODS SQL
