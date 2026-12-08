# 临床检验质控标签校验修复复用规则

来源文件：

- `C:\Users\Administrator\Desktop\MEDTECH_LIS_QCTAG_SAMPLE_FLAG规则.md`
- `C:\Users\Administrator\Desktop\MEDTECH_LIS_QCTAG_RPT_FLAG规则.md`

生成时间：`2026-06-14`

## 用途

本知识库沉淀自 `public.medtech_lis_qctag_sample` 和 `public.medtech_lis_qctag_rpt` 两张临床检验质控标签表的校验修复过程，用于后续其他专业做 DF/HDW 抽取作业校验、FLAG 逻辑修复、硬编码 `98176` 识别、ODS 依赖链定位和上线后复核。

它的重点不是只服务这两张 LIS 表，而是提炼可复用的方法：先证明目标标签为什么没命中，再用源系统字段和 ODS 实际落地情况决定是否能自动修复；不能证明的规则必须沉淀为知识库缺口。

## 通用取值标准

所有 `*_FLAG` 字段统一使用：

| 值 | 含义 | 使用要求 |
|---|---|---|
| `98175` | 是、符合、有、命中 | 必须由真实源字段、关联明细或已确认字典规则支撑 |
| `98176` | 否、不符合、无、未命中 | 不能直接解释为业务真实为否；也可能是源字段缺失、规则未确认、ODS 未落地或作业未执行 |

## 通用校验修复流程

1. 确认目标表、源表和 ODS schema，不允许沿用历史默认 schema。
2. 对目标表所有 `*_FLAG` 统计 `98175`、`98176`、NULL、异常值数量。
3. 将 FLAG 分为四类：已有可靠逻辑、明显错误逻辑、硬编码暂不可算、依赖上游或字典缺口。
4. 对每个可疑 FLAG 追溯源字段：目标字段含义 -> 源系统字段 -> ODS 表字段 -> 实际样本分布 -> 目标结果。
5. 有一对多明细依赖时，优先用 `EXISTS` 或预聚合结果判断，避免 JOIN 放大行数。
6. 修复 SQL 后必须检查 `INSERT` 列表和 `SELECT` 表达式列数完全一致。
7. 修复后做静态校验、必要的数据库回滚执行校验、DF 回写后脚本回读校验。
8. 作业重新运行后，复核目标表刷新时间和 FLAG 命中分布；脚本保存成功不等于 HDW 结果修复完成。

## 可复用 SQL 修复模式

### 1. 缺失字段不要硬猜，改查真实明细表

当主表没有目标含义字段时，优先查找同业务主键下的明细表或结果表。

RPT 案例：原 SQL 使用不存在的 `t.resultstatus` 判断异常结果，实际应从 `ods_wn_lis.lis_result.highlowflag` 判断。

```sql
CASE WHEN EXISTS (
    SELECT 1
    FROM ods_wn_lis.lis_result lr
    WHERE lr.applyno = t.applyno
      AND lr.hospitalcode = t.hospitalcode
      AND lr.highlowflag IN ('H', 'L', 'HH', 'LL', 'A')
) THEN '98175' ELSE '98176' END AS abnormal_flag
```

复用要点：

- 不存在的列必须视为校验错误，不能用同名猜测字段替代。
- 明细表关联键要同时包含业务单号和机构/院区字段，常见为 `applyno + hospitalcode`。
- 一对多明细判断存在性时用 `EXISTS`，只判断是否命中，不引入重复行。

### 2. 状态标志不要只判断单一值，先确认全量取值语义

RPT 案例：报告回收标志 `recycleflag` 原逻辑只判断 `= 1`，实际数据存在 `-1` 也表示回收记录，因此应改为非零命中。

```sql
CASE WHEN COALESCE(t.recycleflag, 0) != 0
     THEN '98175' ELSE '98176' END AS incorrect_rpt_flag
```

复用要点：

- 对状态类字段先做取值分布抽样，不能只按字典中的单一示例值写死。
- `NULL` 要通过 `COALESCE` 明确归类，避免三值逻辑导致漏命中。
- 当字段语义是“存在任意非默认状态”时，优先使用 `!= 0`、`IS NOT NULL` 或明确枚举，而不是只写 `= 1`。

### 3. 分类编码用前缀规则时必须沉淀编码含义

SAMPLE 案例：不合格标本原因 `qt_reason_type` 用前缀区分三级分类。

```sql
CASE WHEN t.qt_reason_type LIKE '02%' THEN '98175' ELSE '98176' END AS speci_type_error_flag,
CASE WHEN t.qt_reason_type LIKE '03%' THEN '98175' ELSE '98176' END AS container_error_flag,
CASE WHEN t.qt_reason_type LIKE '04%' THEN '98175' ELSE '98176' END AS volumn_error_flag
```

复用要点：

- 前缀规则必须有字典或业务文档支撑。
- 同一源字段可派生多个 FLAG，但每个 FLAG 的编码范围要明确。
- 如果编码字典未确认，只能列为知识库缺口，不能扩大匹配范围。

### 4. 复合 FLAG 要拆成基础条件再组合

SAMPLE 案例：血培养失败 = 血培养标本 + 不合格标本。

```sql
CASE WHEN t.hisordername LIKE '%血培养%'
      AND COALESCE(t.qt_sample_flag, 0) = -1
     THEN '98175' ELSE '98176' END AS hemoculture_fail_flag
```

复用要点：

- 复合标签应先验证每个基础条件的命中数量，再验证交集数量。
- 文本关键字只能作为结构化字段不足时的低等级证据；可获取项目分类或字典时，应优先使用结构化编码。
- 复合条件要报告依赖链，便于定位是上游基础 FLAG 未命中，还是组合逻辑错误。

### 5. 硬编码 `98176` 要分类输出，不要静默保留

两份规则中都有暂未实现的 FLAG。处理方式：

- 能找到源字段和业务规则：进入修复候选。
- 有源字段但字典/编码含义未确认：列为知识库缺口。
- 业务含义需要跨表计算但缺少关联链：列为依赖链缺口。
- 完全没有可执行来源：保留 `98176`，但必须在报告中列出原因和待补材料。

## RPT 标签表规则沉淀

目标表：`public.medtech_lis_qctag_rpt`  
主源表：`ods_wn_lis.dv_qt_report_list`

相关源表：

| 表 | 用途 | 关键关联 |
|---|---|---|
| `ods_wn_lis.dv_qt_report_list` | 报告主表，大部分报告级 FLAG 来源 | 主表别名 `t` |
| `ods_wn_lis.lis_result` | 检验结果明细，用于异常结果、结果层危急值 | `applyno + hospitalcode` |
| `ods_wn_lis.dv_qt_panic_list` | 危急值通知，用于已通报/发布时间 | `t.applyno = reportno`，`hospitalcode` |
| `ods_wn_lis.slave` | 字典转换，如就诊类型 | 需确认字典项 |
| `public.basedata_organization` | 组织机构和 `hosp_scope_soid` | 机构映射 |

已确认可复用逻辑：

| FLAG | 来源 | 规则 |
|---|---|---|
| `BABY_FLAG` | `babyflag` | `babyflag = 1` |
| `RECOVERY_FLAG` | `recycleflag` | `recycleflag != 0` |
| `AUTO_VERIFY_FLAG` | `autoverifyflag` | `autoverifyflag = '1'` |
| `ABNORMAL_FLAG` | `lis_result.highlowflag` | 存在 `H/L/HH/LL/A` 结果 |
| `CRITICAL_FLAG` | `panicflag` | `panicflag = 1` |
| `INCORRECT_RPT_FLAG` | `recycleflag` | `recycleflag != 0` |
| `CORRECT_FLAG` | `recycleflag,status` | 未回收且报告状态达到已发布/完成标准 |
| `CRITICAL_CIRCULATE_FLAG` | `dv_qt_panic_list.pubdate` | 发布时间不为空 |
| `URGENT_FLAG` | `mjzbz` | `mjzbz = 1` |
| `BIOHAZARD_FLAG` | `biohazardflag` | `biohazardflag = 1` |
| `QT_PRINT_ACCESS_STATUS` | `qt_printaccess_status` | `qt_printaccess_status = 1` |

RPT 待补知识库：

- `CV_REPORT_ONTIME_ITEM_FLAG`：需要室内质控 CV 表、CV 要求阈值和检测项目维度。
- `CBC_FLAG`、`ABG_FLAG`、`BLOOD_CULTURE_FLAG`：需要检验项目分类字典。
- `E_EXAM_FLAG`：需要报告类型或电子检查字段。
- `SUBMI_T_RPT_45M_FLAG`：需要报告提交时间、规则起点和 45 分钟计算口径。
- `LAB_DEPT_FLAG`：需要实验室科室主数据或科室类型字典。
- `STATISTIC_FLAG`：需要纳入统计范围的业务规则。
- `CRITICAL_NEED_CIRCULATE_FLAG`：需要危急值“需要通报”的判定规则，不应简单等同于 `CRITICAL_FLAG`。

## SAMPLE 标签表规则沉淀

目标表：`public.medtech_lis_qctag_sample`  
主源表：`ods_wn_lis.dv_qt_sample_list`

相关源表：

| 表 | 用途 | 关键关联 |
|---|---|---|
| `ods_wn_lis.dv_qt_sample_list` | 标本主表，大部分标本级 FLAG 来源 | 主表别名 `t` |
| `ods_wn_lis.dv_qt_report_list` | 获取标本关联报告发布时间 | `applyno + hospitalcode` |

已确认可复用逻辑：

| FLAG | 来源 | 规则 |
|---|---|---|
| `BABY_FLAG` | `yexh` | 新生儿号非空 |
| `UNBIND_FLAG` | `qt_sample_status` | `qt_sample_status = -1` |
| `SAMPLE_MOD_FLAG` | `hasupdatedrawdate` | `hasupdatedrawdate = 1` |
| `UNQUAL_SPC_FLAG` | `qt_sample_flag` | `qt_sample_flag = -1` |
| `SPECI_TYPE_ERROR_FLAG` | `qt_reason_type` | 编码前缀 `02` |
| `CONTAINER_ERROR_FLAG` | `qt_reason_type` | 编码前缀 `03` |
| `VOLUMN_ERROR_FLAG` | `qt_reason_type` | 编码前缀 `04` |
| `ANTICOAGULANT_FLAG` | `needantifreezing` | `needantifreezing = 1` |
| `HEMOCULTURE_FLAG` | `hisordername` | 名称包含“血培养” |
| `HEMOCULTURE_FAIL_FLAG` | `hisordername + qt_sample_flag` | 血培养且不合格 |
| `URGENT_FLAG` | `mjzbz` | `mjzbz = 1` |
| `INFECT_DISEASE_FLAG` | `biohazardflag` | `biohazardflag = 1` |
| `MULTI_FLAG` | `multiflag` | `multiflag != 0` |

SAMPLE 待补知识库：

- `IV_SPEC_COLLECT_FLAG`：需要采集方式字段和静脉采血编码，候选字段包括 `collecttype`、`collectsource`。
- `SPEC_ERROR_FLAG`：需要采血过程差错业务规则，不能简单等同于所有不合格原因。
- `ANTICOAGULANT_FAIL_FLAG`：需要抗凝失败或抗凝异常字段/编码。
- `LAB_DEPT_FLAG`：需要实验室科室类型字典。

## 性能与安全规则

- 避免不必要的宽表 JOIN；只为取单个标志时优先考虑 `EXISTS` 或预聚合子查询。
- 跨明细表判断时，先确认明细表存在索引或可用关联键；必要时为临时表补索引。
- 增量条件应从主源表 `lake_modified_at >= ${TIMESTAMP}` 捕获主增量；不要用 `OR` 拼多个大表增量条件造成全表扫描。
- 使用子查询获取少量关联属性时，要防止一对多返回多行；必要时加聚合或明确排序。
- 修复 DF 前必须备份线上脚本、dry-run、用户确认、保存后回读；修复后必须重新运行作业并核对 HDW 结果。

## 其他专业复用提示

- 先做“目标 FLAG 分布 -> 源表候选分布 -> 关联后命中分布”的漏斗统计，不要直接改 SQL。
- 对状态类、回收类、作废类字段，先查实际取值分布，再决定 `= 1`、`!= 0`、`IN (...)` 或 `IS NOT NULL`。
- 对分类类字段，优先沉淀编码字典；没有字典时只列缺口，不扩大模糊匹配。
- 对文本匹配类规则，标为较低证据等级；后续一旦有结构化分类字段，应替换文本关键字。
- 对硬编码 `98176`，必须说明是“业务真实否”还是“当前不可计算”；后者要输出待补知识库。
- 对修复完成的 SQL，不以“脚本保存成功”为结束点，必须以目标表刷新和 FLAG 分布复核为结束点。
