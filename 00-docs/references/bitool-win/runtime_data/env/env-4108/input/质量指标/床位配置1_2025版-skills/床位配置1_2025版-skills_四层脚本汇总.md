# 床位配置1_2025版-skills 四层脚本汇总

- 画布名称：床位配置1（2025年版）-skills
- screen_id：500047962604374016
- 画布 ID：500047962604374026
- 可生成口径数量（原子/派生）：4
- 四层全部生成指标数量：0
- 生成时间：2026-12-08 00:00:19

## HSI03032595_1 实际开放床位数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=未生成，ODS=未生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03032595_1 (实际开放床位数)
-- 表名：ads_inp_bed_service_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(bed_service_id)) molecule_value from ads_inp_bed_service_d a WHERE time_key between @kssj and @jssj AND open_bed_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03032595_1 (实际开放床位数)
-- 表名：DWS_INP_BED_SERVICE_NEW_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_INP_BED_SERVICE_NEW_D.BED_SERVICE_ID)) DWS_VALUE
FROM DWS_INP_BED_SERVICE_NEW_D DWS_INP_BED_SERVICE_NEW_D
WHERE DWS_INP_BED_SERVICE_NEW_D.IS_DEL = 0
  AND DWS_INP_BED_SERVICE_NEW_D.OPEN_BED_FLAG in (1)
  AND DWS_INP_BED_SERVICE_NEW_D.SNAPSHOT_AT BETWEEN @kssj AND @jssj;
```

### 未生成说明

HDW: dws层时间字段SNAPSHOT_AT给的是CURRENT_DATE - 1，HDW层不可追溯。; ODS: 生成函数未返回 ODS SQL

## HSI03033165_1 开放床位数

- 是否补录类：否
- 指标类型：原子指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=未生成，ODS=未生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033165_1 (开放床位数)
-- 表名：ads_inp_bed_service_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT bed_service_id) molecule_value from ads_inp_bed_service_d a WHERE time_key between @kssj and @jssj AND open_bed_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033165_1 (开放床位数)
-- 表名：DWS_INP_BED_SERVICE_NEW_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT count(distinct DWS_INP_BED_SERVICE_NEW_D.BED_SERVICE_ID) DWS_VALUE
FROM DWS_INP_BED_SERVICE_NEW_D DWS_INP_BED_SERVICE_NEW_D
WHERE DWS_INP_BED_SERVICE_NEW_D.IS_DEL = 0
  AND DWS_INP_BED_SERVICE_NEW_D.OPEN_BED_FLAG in (1)
  AND DWS_INP_BED_SERVICE_NEW_D.SNAPSHOT_AT BETWEEN @kssj AND @jssj;
```

### 未生成说明

HDW: dws层时间字段SNAPSHOT_AT给的是CURRENT_DATE - 1，HDW层不可追溯。; ODS: 生成函数未返回 ODS SQL

## HSI03034318_1 核定床位数

- 是否补录类：否
- 指标类型：原子指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=未生成，ODS=未生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034318_1 (核定床位数)
-- 表名：ads_inp_bed_service_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(bed_service_id)) molecule_value from ads_inp_bed_service_d a WHERE time_key between @kssj and @jssj AND verify_bed_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034318_1 (核定床位数)
-- 表名：DWS_INP_BED_SERVICE_NEW_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_INP_BED_SERVICE_NEW_D.BED_SERVICE_ID)) DWS_VALUE
FROM DWS_INP_BED_SERVICE_NEW_D DWS_INP_BED_SERVICE_NEW_D
WHERE DWS_INP_BED_SERVICE_NEW_D.IS_DEL = 0
  AND DWS_INP_BED_SERVICE_NEW_D.VERIFY_BED_FLAG in (1)
  AND DWS_INP_BED_SERVICE_NEW_D.SNAPSHOT_AT BETWEEN @kssj AND @jssj;
```

### 未生成说明

HDW: dws层时间字段SNAPSHOT_AT给的是CURRENT_DATE - 1，HDW层不可追溯。; ODS: 生成函数未返回 ODS SQL

## HSI03034322_1 评审周期床位新增量

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=未生成，ODS=未生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034322_1 (评审周期床位新增量)
-- 表名：ads_inp_bed_service_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(bed_service_id)) molecule_value from ads_inp_bed_service_d a WHERE time_key between @kssj and @jssj AND open_bed_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034322_1 (评审周期床位新增量)
-- 表名：DWS_INP_BED_SERVICE_NEW_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_INP_BED_SERVICE_NEW_D.BED_SERVICE_ID)) DWS_VALUE
FROM DWS_INP_BED_SERVICE_NEW_D DWS_INP_BED_SERVICE_NEW_D
WHERE DWS_INP_BED_SERVICE_NEW_D.IS_DEL = 0
  AND DWS_INP_BED_SERVICE_NEW_D.OPEN_BED_FLAG in (1)
  AND DWS_INP_BED_SERVICE_NEW_D.SNAPSHOT_AT BETWEEN @kssj AND @jssj;
```

### 未生成说明

HDW: dws层时间字段SNAPSHOT_AT给的是CURRENT_DATE - 1，HDW层不可追溯。; ODS: 生成函数未返回 ODS SQL
