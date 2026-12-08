# 卫生技术人员配备2-skills 四层脚本汇总

- 画布名称：卫生技术人员配备2-skills
- screen_id：500050202429818881
- 画布 ID：500050202429818891
- 可生成口径数量（原子/派生）：13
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

## HSI03034323_1 卫生技术人员数

- 是否补录类：否
- 指标类型：原子指标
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

SELECT count(distinct DWS_HRP_EMPL_D.EMPL_ID) DWS_VALUE
FROM DWS_HRP_EMPL_D DWS_HRP_EMPL_D
WHERE DWS_HRP_EMPL_D.IS_DEL = 0
  AND DWS_HRP_EMPL_D.HYGIENIC_PERSONNEL_FLAG in (1)
  AND DWS_HRP_EMPL_D.TIME_KEY BETWEEN @kssj AND @jssj;
```

### 未生成说明

HDW: HDW 生成失败：dws层时间字段TIME_KEY给的是CURRENT_DATE-1，HDW层不可追溯。; ODS: 生成函数未返回 ODS SQL

## HSI03034324_1 注册护士数

- 是否补录类：否
- 指标类型：原子指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=未生成，ODS=未生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034324_1 (注册护士数)
-- 表名：ads_hrp_empl_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT empl_id) molecule_value from ads_hrp_empl_d a WHERE time_key between @kssj and @jssj AND nurse_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034324_1 (注册护士数)
-- 表名：DWS_HRP_EMPL_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT DWS_HRP_EMPL_D.EMPL_ID) DWS_VALUE
FROM DWS_HRP_EMPL_D DWS_HRP_EMPL_D
WHERE DWS_HRP_EMPL_D.IS_DEL = 0
  AND DWS_HRP_EMPL_D.NURSE_FLAG in (1)
  AND DWS_HRP_EMPL_D.TIME_KEY BETWEEN @kssj AND @jssj;
```

### 未生成说明

HDW: HDW 生成失败：dws层时间字段TIME_KEY给的是CURRENT_DATE-1，HDW层不可追溯。; ODS: 生成函数未返回 ODS SQL

## HSI03034324_1 注册护士数

- 是否补录类：否
- 指标类型：原子指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=未生成，ODS=未生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034324_1 (注册护士数)
-- 表名：ads_hrp_empl_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT empl_id) molecule_value from ads_hrp_empl_d a WHERE time_key between @kssj and @jssj AND nurse_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034324_1 (注册护士数)
-- 表名：DWS_HRP_EMPL_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT DWS_HRP_EMPL_D.EMPL_ID) DWS_VALUE
FROM DWS_HRP_EMPL_D DWS_HRP_EMPL_D
WHERE DWS_HRP_EMPL_D.IS_DEL = 0
  AND DWS_HRP_EMPL_D.NURSE_FLAG in (1)
  AND DWS_HRP_EMPL_D.TIME_KEY BETWEEN @kssj AND @jssj;
```

### 未生成说明

HDW: HDW 生成失败：dws层时间字段TIME_KEY给的是CURRENT_DATE-1，HDW层不可追溯。; ODS: 生成函数未返回 ODS SQL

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

SELECT COUNT(DISTINCT DWS_INP_BED_SERVICE_NEW_D.BED_SERVICE_ID) DWS_VALUE
FROM DWS_INP_BED_SERVICE_NEW_D DWS_INP_BED_SERVICE_NEW_D
WHERE DWS_INP_BED_SERVICE_NEW_D.IS_DEL = 0
  AND DWS_INP_BED_SERVICE_NEW_D.OPEN_BED_FLAG in (1)
  AND DWS_INP_BED_SERVICE_NEW_D.SNAPSHOT_AT BETWEEN @kssj AND @jssj;
```

### 未生成说明

HDW: dws层时间字段SNAPSHOT_AT给的是CURRENT_DATE - 1，HDW层不可追溯。; ODS: 生成函数未返回 ODS SQL

## HSI03034325_1 病区护士数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=未生成，ODS=未生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034325_1 (病区护士数)
-- 表名：ads_hrp_empl_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(empl_id)) molecule_value from ads_hrp_empl_d a WHERE time_key between @kssj and @jssj AND ward_nurse_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034325_1 (病区护士数)
-- 表名：DWS_HRP_EMPL_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_HRP_EMPL_D.EMPL_ID)) DWS_VALUE
FROM DWS_HRP_EMPL_D DWS_HRP_EMPL_D
WHERE DWS_HRP_EMPL_D.IS_DEL = 0
  AND DWS_HRP_EMPL_D.WARD_NURSE_FLAG in (1)
  AND DWS_HRP_EMPL_D.TIME_KEY BETWEEN @kssj AND @jssj;
```

### 未生成说明

HDW: HDW 生成失败：dws层时间字段TIME_KEY给的是CURRENT_DATE-1，HDW层不可追溯。; ODS: 生成函数未返回 ODS SQL

## HSI03033165_1 开放床位数

- 是否补录类：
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

SELECT COUNT(DISTINCT DWS_INP_BED_SERVICE_NEW_D.BED_SERVICE_ID) DWS_VALUE
FROM DWS_INP_BED_SERVICE_NEW_D DWS_INP_BED_SERVICE_NEW_D
WHERE DWS_INP_BED_SERVICE_NEW_D.IS_DEL = 0
  AND DWS_INP_BED_SERVICE_NEW_D.OPEN_BED_FLAG in (1)
  AND DWS_INP_BED_SERVICE_NEW_D.SNAPSHOT_AT BETWEEN @kssj AND @jssj;
```

### 未生成说明

HDW: dws层时间字段SNAPSHOT_AT给的是CURRENT_DATE - 1，HDW层不可追溯。; ODS: 生成函数未返回 ODS SQL

## HSI03034326_1 感染管理专职人员数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=未生成，ODS=未生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034326_1 (感染管理专职人员数)
-- 表名：ads_hrp_empl_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(empl_id)) molecule_value from ads_hrp_empl_d a WHERE time_key between @kssj and @jssj AND hos_infection_management_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034326_1 (感染管理专职人员数)
-- 表名：DWS_HRP_EMPL_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_HRP_EMPL_D.EMPL_ID)) DWS_VALUE
FROM DWS_HRP_EMPL_D DWS_HRP_EMPL_D
WHERE DWS_HRP_EMPL_D.IS_DEL = 0
  AND DWS_HRP_EMPL_D.HOS_INFECTION_MANAGEMENT_FLAG in (1)
  AND DWS_HRP_EMPL_D.TIME_KEY BETWEEN @kssj AND @jssj;
```

### 未生成说明

HDW: HDW 生成失败：dws层时间字段TIME_KEY给的是CURRENT_DATE-1，HDW层不可追溯。; ODS: 生成函数未返回 ODS SQL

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

SELECT COUNT(DISTINCT DWS_INP_BED_SERVICE_NEW_D.BED_SERVICE_ID) DWS_VALUE
FROM DWS_INP_BED_SERVICE_NEW_D DWS_INP_BED_SERVICE_NEW_D
WHERE DWS_INP_BED_SERVICE_NEW_D.IS_DEL = 0
  AND DWS_INP_BED_SERVICE_NEW_D.OPEN_BED_FLAG in (1)
  AND DWS_INP_BED_SERVICE_NEW_D.SNAPSHOT_AT BETWEEN @kssj AND @jssj;
```

### 未生成说明

HDW: dws层时间字段SNAPSHOT_AT给的是CURRENT_DATE - 1，HDW层不可追溯。; ODS: 生成函数未返回 ODS SQL

## HSI03034327_1 药学专业技术人员数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=未生成，ODS=未生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034327_1 (药学专业技术人员数)
-- 表名：ads_hrp_empl_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(empl_id)) molecule_value from ads_hrp_empl_d a WHERE time_key between @kssj and @jssj AND pharmacy_technical_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034327_1 (药学专业技术人员数)
-- 表名：DWS_HRP_EMPL_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_HRP_EMPL_D.EMPL_ID)) DWS_VALUE
FROM DWS_HRP_EMPL_D DWS_HRP_EMPL_D
WHERE DWS_HRP_EMPL_D.IS_DEL = 0
  AND DWS_HRP_EMPL_D.PHARMACY_TECHNICAL_FLAG in (1)
  AND DWS_HRP_EMPL_D.TIME_KEY BETWEEN @kssj AND @jssj;
```

### 未生成说明

HDW: HDW 生成失败：dws层时间字段TIME_KEY给的是CURRENT_DATE-1，HDW层不可追溯。; ODS: 生成函数未返回 ODS SQL

## HSI03034323_1 卫生技术人员数

- 是否补录类：否
- 指标类型：原子指标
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

SELECT count(distinct DWS_HRP_EMPL_D.EMPL_ID) DWS_VALUE
FROM DWS_HRP_EMPL_D DWS_HRP_EMPL_D
WHERE DWS_HRP_EMPL_D.IS_DEL = 0
  AND DWS_HRP_EMPL_D.HYGIENIC_PERSONNEL_FLAG in (1)
  AND DWS_HRP_EMPL_D.TIME_KEY BETWEEN @kssj AND @jssj;
```

### 未生成说明

HDW: HDW 生成失败：dws层时间字段TIME_KEY给的是CURRENT_DATE-1，HDW层不可追溯。; ODS: 生成函数未返回 ODS SQL

## HSI03034323_1 卫生技术人员数

- 是否补录类：否
- 指标类型：原子指标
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

SELECT count(distinct DWS_HRP_EMPL_D.EMPL_ID) DWS_VALUE
FROM DWS_HRP_EMPL_D DWS_HRP_EMPL_D
WHERE DWS_HRP_EMPL_D.IS_DEL = 0
  AND DWS_HRP_EMPL_D.HYGIENIC_PERSONNEL_FLAG in (1)
  AND DWS_HRP_EMPL_D.TIME_KEY BETWEEN @kssj AND @jssj;
```

### 未生成说明

HDW: HDW 生成失败：dws层时间字段TIME_KEY给的是CURRENT_DATE-1，HDW层不可追溯。; ODS: 生成函数未返回 ODS SQL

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

SELECT COUNT(DISTINCT DWS_INP_BED_SERVICE_NEW_D.BED_SERVICE_ID) DWS_VALUE
FROM DWS_INP_BED_SERVICE_NEW_D DWS_INP_BED_SERVICE_NEW_D
WHERE DWS_INP_BED_SERVICE_NEW_D.IS_DEL = 0
  AND DWS_INP_BED_SERVICE_NEW_D.OPEN_BED_FLAG in (1)
  AND DWS_INP_BED_SERVICE_NEW_D.SNAPSHOT_AT BETWEEN @kssj AND @jssj;
```

### 未生成说明

HDW: dws层时间字段SNAPSHOT_AT给的是CURRENT_DATE - 1，HDW层不可追溯。; ODS: 生成函数未返回 ODS SQL
