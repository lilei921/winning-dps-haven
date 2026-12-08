# 部分科室资源配置3_2025版-skills 四层脚本汇总

- 画布名称：部分科室资源配置3（2025年版）-skills
- screen_id：500044964717201409
- 画布 ID：500044964717201419
- 可生成口径数量（原子/派生）：35
- 四层全部生成指标数量：0
- 生成时间：2026-12-08 00:00:21

## HSI03034328_1 儿科在岗医师数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=未生成，ODS=未生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034328_1 (儿科在岗医师数)
-- 表名：ads_hrp_empl_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(empl_id)) molecule_value from ads_hrp_empl_d a WHERE time_key between @kssj and @jssj AND dept_pedc_doctor_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034328_1 (儿科在岗医师数)
-- 表名：DWS_HRP_EMPL_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_HRP_EMPL_D.EMPL_ID)) DWS_VALUE
FROM DWS_HRP_EMPL_D DWS_HRP_EMPL_D
WHERE DWS_HRP_EMPL_D.IS_DEL = 0
  AND DWS_HRP_EMPL_D.DEPT_PEDC_DOCTOR_FLAG in (1)
  AND DWS_HRP_EMPL_D.TIME_KEY BETWEEN @kssj AND @jssj;
```

### 未生成说明

HDW: HDW 生成失败：dws层时间字段TIME_KEY给的是CURRENT_DATE-1，HDW层不可追溯。; ODS: 生成函数未返回 ODS SQL

## HSI03034330_1 精神科在岗医师数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=未生成，ODS=未生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034330_1 (精神科在岗医师数)
-- 表名：ads_hrp_empl_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(empl_id)) molecule_value from ads_hrp_empl_d a WHERE time_key between @kssj and @jssj AND psychiatrist_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034330_1 (精神科在岗医师数)
-- 表名：DWS_HRP_EMPL_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_HRP_EMPL_D.EMPL_ID)) DWS_VALUE
FROM DWS_HRP_EMPL_D DWS_HRP_EMPL_D
WHERE DWS_HRP_EMPL_D.IS_DEL = 0
  AND DWS_HRP_EMPL_D.PSYCHIATRIST_FLAG in (1)
  AND DWS_HRP_EMPL_D.TIME_KEY BETWEEN @kssj AND @jssj;
```

### 未生成说明

HDW: HDW 生成失败：dws层时间字段TIME_KEY给的是CURRENT_DATE-1，HDW层不可追溯。; ODS: 生成函数未返回 ODS SQL

## HSI03034335_1 重症医学科开放床位数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=未生成，ODS=未生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034335_1 (重症医学科开放床位数)
-- 表名：ads_inp_bed_service_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(bed_service_id)) molecule_value from ads_inp_bed_service_d a WHERE time_key between @kssj and @jssj AND intensive_medicine_bed_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034335_1 (重症医学科开放床位数)
-- 表名：DWS_INP_BED_SERVICE_NEW_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_INP_BED_SERVICE_NEW_D.BED_SERVICE_ID)) DWS_VALUE
FROM DWS_INP_BED_SERVICE_NEW_D DWS_INP_BED_SERVICE_NEW_D
WHERE DWS_INP_BED_SERVICE_NEW_D.IS_DEL = 0
  AND DWS_INP_BED_SERVICE_NEW_D.INTENSIVE_MEDICINE_BED_FLAG in (1)
  AND DWS_INP_BED_SERVICE_NEW_D.SNAPSHOT_AT BETWEEN @kssj AND @jssj;
```

### 未生成说明

HDW: dws层时间字段SNAPSHOT_AT给的是CURRENT_DATE - 1，HDW层不可追溯。; ODS: 生成函数未返回 ODS SQL

## HSI03034344_1 中医科开放床位数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=未生成，ODS=未生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034344_1 (中医科开放床位数)
-- 表名：ads_inp_bed_service_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(bed_service_id)) molecule_value from ads_inp_bed_service_d a WHERE time_key between @kssj and @jssj AND tcm_bed_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034344_1 (中医科开放床位数)
-- 表名：DWS_INP_BED_SERVICE_NEW_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_INP_BED_SERVICE_NEW_D.BED_SERVICE_ID)) DWS_VALUE
FROM DWS_INP_BED_SERVICE_NEW_D DWS_INP_BED_SERVICE_NEW_D
WHERE DWS_INP_BED_SERVICE_NEW_D.IS_DEL = 0
  AND DWS_INP_BED_SERVICE_NEW_D.TCM_BED_FLAG in (1)
  AND DWS_INP_BED_SERVICE_NEW_D.SNAPSHOT_AT BETWEEN @kssj AND @jssj;
```

### 未生成说明

HDW: dws层时间字段SNAPSHOT_AT给的是CURRENT_DATE - 1，HDW层不可追溯。; ODS: 生成函数未返回 ODS SQL

## HSI03034328_1 儿科在岗医师数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=未生成，ODS=未生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034328_1 (儿科在岗医师数)
-- 表名：ads_hrp_empl_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(empl_id)) molecule_value from ads_hrp_empl_d a WHERE time_key between @kssj and @jssj AND dept_pedc_doctor_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034328_1 (儿科在岗医师数)
-- 表名：DWS_HRP_EMPL_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_HRP_EMPL_D.EMPL_ID)) DWS_VALUE
FROM DWS_HRP_EMPL_D DWS_HRP_EMPL_D
WHERE DWS_HRP_EMPL_D.IS_DEL = 0
  AND DWS_HRP_EMPL_D.DEPT_PEDC_DOCTOR_FLAG in (1)
  AND DWS_HRP_EMPL_D.TIME_KEY BETWEEN @kssj AND @jssj;
```

### 未生成说明

HDW: HDW 生成失败：dws层时间字段TIME_KEY给的是CURRENT_DATE-1，HDW层不可追溯。; ODS: 生成函数未返回 ODS SQL

## HSI03034329_1 执业医师数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=未生成，ODS=未生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034329_1 (执业医师数)
-- 表名：ads_hrp_empl_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(empl_id)) molecule_value from ads_hrp_empl_d a WHERE time_key between @kssj and @jssj AND registered_doctor_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034329_1 (执业医师数)
-- 表名：DWS_HRP_EMPL_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_HRP_EMPL_D.EMPL_ID)) DWS_VALUE
FROM DWS_HRP_EMPL_D DWS_HRP_EMPL_D
WHERE DWS_HRP_EMPL_D.IS_DEL = 0
  AND DWS_HRP_EMPL_D.REGISTERED_DOCTOR_FLAG in (1)
  AND DWS_HRP_EMPL_D.TIME_KEY BETWEEN @kssj AND @jssj;
```

### 未生成说明

HDW: HDW 生成失败：dws层时间字段TIME_KEY给的是CURRENT_DATE-1，HDW层不可追溯。; ODS: 生成函数未返回 ODS SQL

## HSI03034330_1 精神科在岗医师数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=未生成，ODS=未生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034330_1 (精神科在岗医师数)
-- 表名：ads_hrp_empl_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(empl_id)) molecule_value from ads_hrp_empl_d a WHERE time_key between @kssj and @jssj AND psychiatrist_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034330_1 (精神科在岗医师数)
-- 表名：DWS_HRP_EMPL_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_HRP_EMPL_D.EMPL_ID)) DWS_VALUE
FROM DWS_HRP_EMPL_D DWS_HRP_EMPL_D
WHERE DWS_HRP_EMPL_D.IS_DEL = 0
  AND DWS_HRP_EMPL_D.PSYCHIATRIST_FLAG in (1)
  AND DWS_HRP_EMPL_D.TIME_KEY BETWEEN @kssj AND @jssj;
```

### 未生成说明

HDW: HDW 生成失败：dws层时间字段TIME_KEY给的是CURRENT_DATE-1，HDW层不可追溯。; ODS: 生成函数未返回 ODS SQL

## HSI03034329_1 执业医师数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=未生成，ODS=未生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034329_1 (执业医师数)
-- 表名：ads_hrp_empl_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(empl_id)) molecule_value from ads_hrp_empl_d a WHERE time_key between @kssj and @jssj AND registered_doctor_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034329_1 (执业医师数)
-- 表名：DWS_HRP_EMPL_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_HRP_EMPL_D.EMPL_ID)) DWS_VALUE
FROM DWS_HRP_EMPL_D DWS_HRP_EMPL_D
WHERE DWS_HRP_EMPL_D.IS_DEL = 0
  AND DWS_HRP_EMPL_D.REGISTERED_DOCTOR_FLAG in (1)
  AND DWS_HRP_EMPL_D.TIME_KEY BETWEEN @kssj AND @jssj;
```

### 未生成说明

HDW: HDW 生成失败：dws层时间字段TIME_KEY给的是CURRENT_DATE-1，HDW层不可追溯。; ODS: 生成函数未返回 ODS SQL

## HSI03034331_1 固定急诊医师数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=未生成，ODS=未生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034331_1 (固定急诊医师数)
-- 表名：ads_hrp_empl_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(empl_id)) molecule_value from ads_hrp_empl_d a WHERE time_key between @kssj and @jssj AND emergency_fixation_doctor_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034331_1 (固定急诊医师数)
-- 表名：DWS_HRP_EMPL_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_HRP_EMPL_D.EMPL_ID)) DWS_VALUE
FROM DWS_HRP_EMPL_D DWS_HRP_EMPL_D
WHERE DWS_HRP_EMPL_D.IS_DEL = 0
  AND DWS_HRP_EMPL_D.EMERGENCY_FIXATION_DOCTOR_FLAG in (1)
  AND DWS_HRP_EMPL_D.TIME_KEY BETWEEN @kssj AND @jssj;
```

### 未生成说明

HDW: HDW 生成失败：dws层时间字段TIME_KEY给的是CURRENT_DATE-1，HDW层不可追溯。; ODS: 生成函数未返回 ODS SQL

## HSI03034332_1 急诊在岗医师数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=未生成，ODS=未生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034332_1 (急诊在岗医师数)
-- 表名：ads_hrp_empl_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(empl_id)) molecule_value from ads_hrp_empl_d a WHERE time_key between @kssj and @jssj AND emergency_on_duty_doctor_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034332_1 (急诊在岗医师数)
-- 表名：DWS_HRP_EMPL_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_HRP_EMPL_D.EMPL_ID)) DWS_VALUE
FROM DWS_HRP_EMPL_D DWS_HRP_EMPL_D
WHERE DWS_HRP_EMPL_D.IS_DEL = 0
  AND DWS_HRP_EMPL_D.EMERGENCY_ON_DUTY_DOCTOR_FLAG in (1)
  AND DWS_HRP_EMPL_D.TIME_KEY BETWEEN @kssj AND @jssj;
```

### 未生成说明

HDW: HDW 生成失败：dws层时间字段TIME_KEY给的是CURRENT_DATE-1，HDW层不可追溯。; ODS: 生成函数未返回 ODS SQL

## HSI03034333_1 固定急诊护士数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=未生成，ODS=未生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034333_1 (固定急诊护士数)
-- 表名：ads_hrp_empl_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(empl_id)) molecule_value from ads_hrp_empl_d a WHERE time_key between @kssj and @jssj AND emergency_fixation_nurse_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034333_1 (固定急诊护士数)
-- 表名：DWS_HRP_EMPL_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_HRP_EMPL_D.EMPL_ID)) DWS_VALUE
FROM DWS_HRP_EMPL_D DWS_HRP_EMPL_D
WHERE DWS_HRP_EMPL_D.IS_DEL = 0
  AND DWS_HRP_EMPL_D.EMERGENCY_FIXATION_NURSE_FLAG in (1)
  AND DWS_HRP_EMPL_D.TIME_KEY BETWEEN @kssj AND @jssj;
```

### 未生成说明

HDW: HDW 生成失败：dws层时间字段TIME_KEY给的是CURRENT_DATE-1，HDW层不可追溯。; ODS: 生成函数未返回 ODS SQL

## HSI03034334_1 急诊在岗护士数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=未生成，ODS=未生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034334_1 (急诊在岗护士数)
-- 表名：ads_hrp_empl_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(empl_id)) molecule_value from ads_hrp_empl_d a WHERE time_key between @kssj and @jssj AND emergency_on_duty_nurse_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034334_1 (急诊在岗护士数)
-- 表名：DWS_HRP_EMPL_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_HRP_EMPL_D.EMPL_ID)) DWS_VALUE
FROM DWS_HRP_EMPL_D DWS_HRP_EMPL_D
WHERE DWS_HRP_EMPL_D.IS_DEL = 0
  AND DWS_HRP_EMPL_D.EMERGENCY_ON_DUTY_NURSE_FLAG in (1)
  AND DWS_HRP_EMPL_D.TIME_KEY BETWEEN @kssj AND @jssj;
```

### 未生成说明

HDW: HDW 生成失败：dws层时间字段TIME_KEY给的是CURRENT_DATE-1，HDW层不可追溯。; ODS: 生成函数未返回 ODS SQL

## HSI03034335_1 重症医学科开放床位数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=未生成，ODS=未生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034335_1 (重症医学科开放床位数)
-- 表名：ads_inp_bed_service_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(bed_service_id)) molecule_value from ads_inp_bed_service_d a WHERE time_key between @kssj and @jssj AND intensive_medicine_bed_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034335_1 (重症医学科开放床位数)
-- 表名：DWS_INP_BED_SERVICE_NEW_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_INP_BED_SERVICE_NEW_D.BED_SERVICE_ID)) DWS_VALUE
FROM DWS_INP_BED_SERVICE_NEW_D DWS_INP_BED_SERVICE_NEW_D
WHERE DWS_INP_BED_SERVICE_NEW_D.IS_DEL = 0
  AND DWS_INP_BED_SERVICE_NEW_D.INTENSIVE_MEDICINE_BED_FLAG in (1)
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

SELECT COUNT(DISTINCT DWS_INP_BED_SERVICE_NEW_D.BED_SERVICE_ID) DWS_VALUE
FROM DWS_INP_BED_SERVICE_NEW_D DWS_INP_BED_SERVICE_NEW_D
WHERE DWS_INP_BED_SERVICE_NEW_D.IS_DEL = 0
  AND DWS_INP_BED_SERVICE_NEW_D.OPEN_BED_FLAG in (1)
  AND DWS_INP_BED_SERVICE_NEW_D.SNAPSHOT_AT BETWEEN @kssj AND @jssj;
```

### 未生成说明

HDW: dws层时间字段SNAPSHOT_AT给的是CURRENT_DATE - 1，HDW层不可追溯。; ODS: 生成函数未返回 ODS SQL

## HSI03034336_1 重症医学科在岗医师数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=未生成，ODS=未生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034336_1 (重症医学科在岗医师数)
-- 表名：ads_hrp_empl_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(empl_id)) molecule_value from ads_hrp_empl_d a WHERE time_key between @kssj and @jssj AND dept_critical_medic_doctor_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034336_1 (重症医学科在岗医师数)
-- 表名：DWS_HRP_EMPL_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_HRP_EMPL_D.EMPL_ID)) DWS_VALUE
FROM DWS_HRP_EMPL_D DWS_HRP_EMPL_D
WHERE DWS_HRP_EMPL_D.IS_DEL = 0
  AND DWS_HRP_EMPL_D.DEPT_CRITICAL_MEDIC_DOCTOR_FLAG in (1)
  AND DWS_HRP_EMPL_D.TIME_KEY BETWEEN @kssj AND @jssj;
```

### 未生成说明

HDW: HDW 生成失败：dws层时间字段TIME_KEY给的是CURRENT_DATE-1，HDW层不可追溯。; ODS: 生成函数未返回 ODS SQL

## HSI03034335_1 重症医学科开放床位数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=未生成，ODS=未生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034335_1 (重症医学科开放床位数)
-- 表名：ads_inp_bed_service_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(bed_service_id)) molecule_value from ads_inp_bed_service_d a WHERE time_key between @kssj and @jssj AND intensive_medicine_bed_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034335_1 (重症医学科开放床位数)
-- 表名：DWS_INP_BED_SERVICE_NEW_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_INP_BED_SERVICE_NEW_D.BED_SERVICE_ID)) DWS_VALUE
FROM DWS_INP_BED_SERVICE_NEW_D DWS_INP_BED_SERVICE_NEW_D
WHERE DWS_INP_BED_SERVICE_NEW_D.IS_DEL = 0
  AND DWS_INP_BED_SERVICE_NEW_D.INTENSIVE_MEDICINE_BED_FLAG in (1)
  AND DWS_INP_BED_SERVICE_NEW_D.SNAPSHOT_AT BETWEEN @kssj AND @jssj;
```

### 未生成说明

HDW: dws层时间字段SNAPSHOT_AT给的是CURRENT_DATE - 1，HDW层不可追溯。; ODS: 生成函数未返回 ODS SQL

## HSI03034337_1 重症医学科在岗护士数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=未生成，ODS=未生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034337_1 (重症医学科在岗护士数)
-- 表名：ads_hrp_empl_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(empl_id)) molecule_value from ads_hrp_empl_d a WHERE time_key between @kssj and @jssj AND dept_critical_medici_nurse_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034337_1 (重症医学科在岗护士数)
-- 表名：DWS_HRP_EMPL_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_HRP_EMPL_D.EMPL_ID)) DWS_VALUE
FROM DWS_HRP_EMPL_D DWS_HRP_EMPL_D
WHERE DWS_HRP_EMPL_D.IS_DEL = 0
  AND DWS_HRP_EMPL_D.DEPT_CRITICAL_MEDICI_NURSE_FLAG in (1)
  AND DWS_HRP_EMPL_D.TIME_KEY BETWEEN @kssj AND @jssj;
```

### 未生成说明

HDW: HDW 生成失败：dws层时间字段TIME_KEY给的是CURRENT_DATE-1，HDW层不可追溯。; ODS: 生成函数未返回 ODS SQL

## HSI03034335_1 重症医学科开放床位数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=未生成，ODS=未生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034335_1 (重症医学科开放床位数)
-- 表名：ads_inp_bed_service_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(bed_service_id)) molecule_value from ads_inp_bed_service_d a WHERE time_key between @kssj and @jssj AND intensive_medicine_bed_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034335_1 (重症医学科开放床位数)
-- 表名：DWS_INP_BED_SERVICE_NEW_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_INP_BED_SERVICE_NEW_D.BED_SERVICE_ID)) DWS_VALUE
FROM DWS_INP_BED_SERVICE_NEW_D DWS_INP_BED_SERVICE_NEW_D
WHERE DWS_INP_BED_SERVICE_NEW_D.IS_DEL = 0
  AND DWS_INP_BED_SERVICE_NEW_D.INTENSIVE_MEDICINE_BED_FLAG in (1)
  AND DWS_INP_BED_SERVICE_NEW_D.SNAPSHOT_AT BETWEEN @kssj AND @jssj;
```

### 未生成说明

HDW: dws层时间字段SNAPSHOT_AT给的是CURRENT_DATE - 1，HDW层不可追溯。; ODS: 生成函数未返回 ODS SQL

## HSI03034338_1 麻醉科在岗医师数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=未生成，ODS=未生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034338_1 (麻醉科在岗医师数)
-- 表名：ads_hrp_empl_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(empl_id)) molecule_value from ads_hrp_empl_d a WHERE time_key between @kssj and @jssj AND dept_anesthesiology_doctor_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034338_1 (麻醉科在岗医师数)
-- 表名：DWS_HRP_EMPL_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_HRP_EMPL_D.EMPL_ID)) DWS_VALUE
FROM DWS_HRP_EMPL_D DWS_HRP_EMPL_D
WHERE DWS_HRP_EMPL_D.IS_DEL = 0
  AND DWS_HRP_EMPL_D.DEPT_ANESTHESIOLOGY_DOCTOR_FLAG in (1)
  AND DWS_HRP_EMPL_D.TIME_KEY BETWEEN @kssj AND @jssj;
```

### 未生成说明

HDW: HDW 生成失败：dws层时间字段TIME_KEY给的是CURRENT_DATE-1，HDW层不可追溯。; ODS: 生成函数未返回 ODS SQL

## HSI03034339_1 手术室间数

- 是否补录类：否
- 指标类型：原子指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=未生成，ODS=未生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034339_1 (手术室间数)
-- 表名：ads_oper_surg_room_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(surg_room_id)) molecule_value from ads_oper_surg_room_d a WHERE time_key between @kssj and @jssj AND open_surg_room_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034339_1 (手术室间数)
-- 表名：DWS_OPER_SURG_ROOM_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_OPER_SURG_ROOM_D.SURG_ROOM_ID)) DWS_VALUE
FROM DWS_OPER_SURG_ROOM_D DWS_OPER_SURG_ROOM_D
WHERE DWS_OPER_SURG_ROOM_D.IS_DEL = 0
  AND DWS_OPER_SURG_ROOM_D.OPEN_SURG_ROOM_FLAG in (1)
  AND DWS_OPER_SURG_ROOM_D.SNAPSHOT_AT BETWEEN @kssj AND @jssj;
```

### 未生成说明

HDW: HDW 生成失败：dws层时间字段SNAPSHOT_AT给的是CURRENT_DATE-1，HDW层不可追溯。; ODS: 生成函数未返回 ODS SQL

## HSI03034338_1 麻醉科在岗医师数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=未生成，ODS=未生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034338_1 (麻醉科在岗医师数)
-- 表名：ads_hrp_empl_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(empl_id)) molecule_value from ads_hrp_empl_d a WHERE time_key between @kssj and @jssj AND dept_anesthesiology_doctor_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034338_1 (麻醉科在岗医师数)
-- 表名：DWS_HRP_EMPL_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_HRP_EMPL_D.EMPL_ID)) DWS_VALUE
FROM DWS_HRP_EMPL_D DWS_HRP_EMPL_D
WHERE DWS_HRP_EMPL_D.IS_DEL = 0
  AND DWS_HRP_EMPL_D.DEPT_ANESTHESIOLOGY_DOCTOR_FLAG in (1)
  AND DWS_HRP_EMPL_D.TIME_KEY BETWEEN @kssj AND @jssj;
```

### 未生成说明

HDW: HDW 生成失败：dws层时间字段TIME_KEY给的是CURRENT_DATE-1，HDW层不可追溯。; ODS: 生成函数未返回 ODS SQL

## HSI03034341_1 麻醉科固定在岗医师数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=未生成，ODS=未生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034341_1 (麻醉科固定在岗医师数)
-- 表名：ads_hrp_empl_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(empl_id)) molecule_value from ads_hrp_empl_d a WHERE time_key between @kssj and @jssj AND dept_anesthesiology_doctor_flag in (1) AND fixed_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034341_1 (麻醉科固定在岗医师数)
-- 表名：DWS_HRP_EMPL_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_HRP_EMPL_D.EMPL_ID)) DWS_VALUE
FROM DWS_HRP_EMPL_D DWS_HRP_EMPL_D
WHERE DWS_HRP_EMPL_D.IS_DEL = 0
  AND DWS_HRP_EMPL_D.DEPT_ANESTHESIOLOGY_DOCTOR_FLAG in (1)
  AND DWS_HRP_EMPL_D.FIXED_FLAG in (1)
  AND DWS_HRP_EMPL_D.TIME_KEY BETWEEN @kssj AND @jssj;
```

### 未生成说明

HDW: HDW 生成失败：dws层时间字段TIME_KEY给的是CURRENT_DATE-1，HDW层不可追溯。; ODS: 生成函数未返回 ODS SQL

## HSI03034342_1 手术科室固定在岗医师数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=未生成，ODS=未生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034342_1 (手术科室固定在岗医师数)
-- 表名：ads_hrp_empl_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(empl_id)) molecule_value from ads_hrp_empl_d a WHERE time_key between @kssj and @jssj AND operating_room_doctor_flag in (1) AND fixed_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034342_1 (手术科室固定在岗医师数)
-- 表名：DWS_HRP_EMPL_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_HRP_EMPL_D.EMPL_ID)) DWS_VALUE
FROM DWS_HRP_EMPL_D DWS_HRP_EMPL_D
WHERE DWS_HRP_EMPL_D.IS_DEL = 0
  AND DWS_HRP_EMPL_D.OPERATING_ROOM_DOCTOR_FLAG in (1)
  AND DWS_HRP_EMPL_D.FIXED_FLAG in (1)
  AND DWS_HRP_EMPL_D.TIME_KEY BETWEEN @kssj AND @jssj;
```

### 未生成说明

HDW: HDW 生成失败：dws层时间字段TIME_KEY给的是CURRENT_DATE-1，HDW层不可追溯。; ODS: 生成函数未返回 ODS SQL

## HSI03034343_1 手术间麻醉护士数

- 是否补录类：否
- 指标类型：原子指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=未生成，ODS=未生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034343_1 (手术间麻醉护士数)
-- 表名：ads_hrp_empl_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(empl_id)) molecule_value from ads_hrp_empl_d a WHERE time_key between @kssj and @jssj AND operating_anesthesiology_nurse_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034343_1 (手术间麻醉护士数)
-- 表名：DWS_HRP_EMPL_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT count(distinct DWS_HRP_EMPL_D.EMPL_ID) DWS_VALUE
FROM DWS_HRP_EMPL_D DWS_HRP_EMPL_D
WHERE DWS_HRP_EMPL_D.IS_DEL = 0
  AND DWS_HRP_EMPL_D.OPERATING_ANESTHESIOLOGY_NURSE_FLAG in (1)
  AND DWS_HRP_EMPL_D.TIME_KEY BETWEEN @kssj AND @jssj;
```

### 未生成说明

HDW: HDW 生成失败：dws层时间字段TIME_KEY给的是CURRENT_DATE-1，HDW层不可追溯。; ODS: 生成函数未返回 ODS SQL

## HSI03034339_1 手术室间数

- 是否补录类：否
- 指标类型：原子指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=未生成，ODS=未生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034339_1 (手术室间数)
-- 表名：ads_oper_surg_room_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(surg_room_id)) molecule_value from ads_oper_surg_room_d a WHERE time_key between @kssj and @jssj AND open_surg_room_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034339_1 (手术室间数)
-- 表名：DWS_OPER_SURG_ROOM_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_OPER_SURG_ROOM_D.SURG_ROOM_ID)) DWS_VALUE
FROM DWS_OPER_SURG_ROOM_D DWS_OPER_SURG_ROOM_D
WHERE DWS_OPER_SURG_ROOM_D.IS_DEL = 0
  AND DWS_OPER_SURG_ROOM_D.OPEN_SURG_ROOM_FLAG in (1)
  AND DWS_OPER_SURG_ROOM_D.SNAPSHOT_AT BETWEEN @kssj AND @jssj;
```

### 未生成说明

HDW: HDW 生成失败：dws层时间字段SNAPSHOT_AT给的是CURRENT_DATE-1，HDW层不可追溯。; ODS: 生成函数未返回 ODS SQL

## HSI03034345_1 中医科中医类别医师数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=未生成，ODS=未生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034345_1 (中医科中医类别医师数)
-- 表名：ads_hrp_empl_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(empl_id)) molecule_value from ads_hrp_empl_d a WHERE time_key between @kssj and @jssj AND chinese_medicine_doctor_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034345_1 (中医科中医类别医师数)
-- 表名：DWS_HRP_EMPL_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_HRP_EMPL_D.EMPL_ID)) DWS_VALUE
FROM DWS_HRP_EMPL_D DWS_HRP_EMPL_D
WHERE DWS_HRP_EMPL_D.IS_DEL = 0
  AND DWS_HRP_EMPL_D.CHINESE_MEDICINE_DOCTOR_FLAG in (1)
  AND DWS_HRP_EMPL_D.TIME_KEY BETWEEN @kssj AND @jssj;
```

### 未生成说明

HDW: HDW 生成失败：dws层时间字段TIME_KEY给的是CURRENT_DATE-1，HDW层不可追溯。; ODS: 生成函数未返回 ODS SQL

## HSI03034344_1 中医科开放床位数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=未生成，ODS=未生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034344_1 (中医科开放床位数)
-- 表名：ads_inp_bed_service_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(bed_service_id)) molecule_value from ads_inp_bed_service_d a WHERE time_key between @kssj and @jssj AND tcm_bed_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034344_1 (中医科开放床位数)
-- 表名：DWS_INP_BED_SERVICE_NEW_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_INP_BED_SERVICE_NEW_D.BED_SERVICE_ID)) DWS_VALUE
FROM DWS_INP_BED_SERVICE_NEW_D DWS_INP_BED_SERVICE_NEW_D
WHERE DWS_INP_BED_SERVICE_NEW_D.IS_DEL = 0
  AND DWS_INP_BED_SERVICE_NEW_D.TCM_BED_FLAG in (1)
  AND DWS_INP_BED_SERVICE_NEW_D.SNAPSHOT_AT BETWEEN @kssj AND @jssj;
```

### 未生成说明

HDW: dws层时间字段SNAPSHOT_AT给的是CURRENT_DATE - 1，HDW层不可追溯。; ODS: 生成函数未返回 ODS SQL

## HSI03034346_1 中医科在岗护士数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=未生成，ODS=未生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034346_1 (中医科在岗护士数)
-- 表名：ads_hrp_empl_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(empl_id)) molecule_value from ads_hrp_empl_d a WHERE time_key between @kssj and @jssj AND chinese_medicine_nurse_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034346_1 (中医科在岗护士数)
-- 表名：DWS_HRP_EMPL_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_HRP_EMPL_D.EMPL_ID)) DWS_VALUE
FROM DWS_HRP_EMPL_D DWS_HRP_EMPL_D
WHERE DWS_HRP_EMPL_D.IS_DEL = 0
  AND DWS_HRP_EMPL_D.CHINESE_MEDICINE_NURSE_FLAG in (1)
  AND DWS_HRP_EMPL_D.TIME_KEY BETWEEN @kssj AND @jssj;
```

### 未生成说明

HDW: HDW 生成失败：dws层时间字段TIME_KEY给的是CURRENT_DATE-1，HDW层不可追溯。; ODS: 生成函数未返回 ODS SQL

## HSI03034344_1 中医科开放床位数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=未生成，ODS=未生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034344_1 (中医科开放床位数)
-- 表名：ads_inp_bed_service_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(bed_service_id)) molecule_value from ads_inp_bed_service_d a WHERE time_key between @kssj and @jssj AND tcm_bed_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034344_1 (中医科开放床位数)
-- 表名：DWS_INP_BED_SERVICE_NEW_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_INP_BED_SERVICE_NEW_D.BED_SERVICE_ID)) DWS_VALUE
FROM DWS_INP_BED_SERVICE_NEW_D DWS_INP_BED_SERVICE_NEW_D
WHERE DWS_INP_BED_SERVICE_NEW_D.IS_DEL = 0
  AND DWS_INP_BED_SERVICE_NEW_D.TCM_BED_FLAG in (1)
  AND DWS_INP_BED_SERVICE_NEW_D.SNAPSHOT_AT BETWEEN @kssj AND @jssj;
```

### 未生成说明

HDW: dws层时间字段SNAPSHOT_AT给的是CURRENT_DATE - 1，HDW层不可追溯。; ODS: 生成函数未返回 ODS SQL

## HSI03034348_1 康复医学科在岗医师数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=未生成，ODS=未生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034348_1 (康复医学科在岗医师数)
-- 表名：ads_hrp_empl_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(empl_id)) molecule_value from ads_hrp_empl_d a WHERE time_key between @kssj and @jssj AND rehabilitation_dept_doctor_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034348_1 (康复医学科在岗医师数)
-- 表名：DWS_HRP_EMPL_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_HRP_EMPL_D.EMPL_ID)) DWS_VALUE
FROM DWS_HRP_EMPL_D DWS_HRP_EMPL_D
WHERE DWS_HRP_EMPL_D.IS_DEL = 0
  AND DWS_HRP_EMPL_D.REHABILITATION_DEPT_DOCTOR_FLAG in (1)
  AND DWS_HRP_EMPL_D.TIME_KEY BETWEEN @kssj AND @jssj;
```

### 未生成说明

HDW: HDW 生成失败：dws层时间字段TIME_KEY给的是CURRENT_DATE-1，HDW层不可追溯。; ODS: 生成函数未返回 ODS SQL

## HSI03034347_1 康复医学科开放床位数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=未生成，ODS=未生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034347_1 (康复医学科开放床位数)
-- 表名：ads_inp_bed_service_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(bed_service_id)) molecule_value from ads_inp_bed_service_d a WHERE time_key between @kssj and @jssj AND rehabilitation_bed_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034347_1 (康复医学科开放床位数)
-- 表名：DWS_INP_BED_SERVICE_NEW_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_INP_BED_SERVICE_NEW_D.BED_SERVICE_ID)) DWS_VALUE
FROM DWS_INP_BED_SERVICE_NEW_D DWS_INP_BED_SERVICE_NEW_D
WHERE DWS_INP_BED_SERVICE_NEW_D.IS_DEL = 0
  AND DWS_INP_BED_SERVICE_NEW_D.REHABILITATION_BED_FLAG in (1)
  AND DWS_INP_BED_SERVICE_NEW_D.SNAPSHOT_AT BETWEEN @kssj AND @jssj;
```

### 未生成说明

HDW: dws层时间字段SNAPSHOT_AT给的是CURRENT_DATE - 1，HDW层不可追溯。; ODS: 生成函数未返回 ODS SQL

## HSI03034355_1 感染性疾病科开放床位数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=未生成，ODS=未生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034355_1 (感染性疾病科开放床位数)
-- 表名：ads_inp_bed_service_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(bed_service_id)) molecule_value from ads_inp_bed_service_d a WHERE time_key between @kssj and @jssj AND infectious_diseases_bed_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034355_1 (感染性疾病科开放床位数)
-- 表名：DWS_INP_BED_SERVICE_NEW_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_INP_BED_SERVICE_NEW_D.BED_SERVICE_ID)) DWS_VALUE
FROM DWS_INP_BED_SERVICE_NEW_D DWS_INP_BED_SERVICE_NEW_D
WHERE DWS_INP_BED_SERVICE_NEW_D.IS_DEL = 0
  AND DWS_INP_BED_SERVICE_NEW_D.INFECTIOUS_DISEASES_BED_FLAG in (1)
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

SELECT COUNT(DISTINCT DWS_INP_BED_SERVICE_NEW_D.BED_SERVICE_ID) DWS_VALUE
FROM DWS_INP_BED_SERVICE_NEW_D DWS_INP_BED_SERVICE_NEW_D
WHERE DWS_INP_BED_SERVICE_NEW_D.IS_DEL = 0
  AND DWS_INP_BED_SERVICE_NEW_D.OPEN_BED_FLAG in (1)
  AND DWS_INP_BED_SERVICE_NEW_D.SNAPSHOT_AT BETWEEN @kssj AND @jssj;
```

### 未生成说明

HDW: dws层时间字段SNAPSHOT_AT给的是CURRENT_DATE - 1，HDW层不可追溯。; ODS: 生成函数未返回 ODS SQL

## HSI03034356_1 可转换感染性疾病床位数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=未生成，ODS=未生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034356_1 (可转换感染性疾病床位数)
-- 表名：ads_inp_bed_service_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(bed_service_id)) molecule_value from ads_inp_bed_service_d a WHERE time_key between @kssj and @jssj AND convert_infect_disease_bed_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034356_1 (可转换感染性疾病床位数)
-- 表名：DWS_INP_BED_SERVICE_NEW_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_INP_BED_SERVICE_NEW_D.BED_SERVICE_ID)) DWS_VALUE
FROM DWS_INP_BED_SERVICE_NEW_D DWS_INP_BED_SERVICE_NEW_D
WHERE DWS_INP_BED_SERVICE_NEW_D.IS_DEL = 0
  AND DWS_INP_BED_SERVICE_NEW_D.CONVERT_INFECT_DISEASE_BED_FLAG in (1)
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

SELECT COUNT(DISTINCT DWS_INP_BED_SERVICE_NEW_D.BED_SERVICE_ID) DWS_VALUE
FROM DWS_INP_BED_SERVICE_NEW_D DWS_INP_BED_SERVICE_NEW_D
WHERE DWS_INP_BED_SERVICE_NEW_D.IS_DEL = 0
  AND DWS_INP_BED_SERVICE_NEW_D.OPEN_BED_FLAG in (1)
  AND DWS_INP_BED_SERVICE_NEW_D.SNAPSHOT_AT BETWEEN @kssj AND @jssj;
```

### 未生成说明

HDW: dws层时间字段SNAPSHOT_AT给的是CURRENT_DATE - 1，HDW层不可追溯。; ODS: 生成函数未返回 ODS SQL
