# WiNEX 模块清单（模型设计器一级节点）核验记录

> - 建立日期：2026-12-07（首版）、2026-12-07 反查补齐
> - 依据：用户提供的模型设计器「模型列表」截图 2 张（项目集 `WiNEX`）+ wxp-mcp 实测
> - 性质：**核验记录**。模块清单以平台 UI 目录树为准，本文记录"MCP 侧能否对上"及命名差异
> - 适用范围：用 `moduleName` 做模型设计器检索时，判断某个名字是否真实可用

## 1. 结论摘要

| 项 | 数量 |
|---|---|
| 截图中的一级节点（moduleName 候选） | 34 |
| MCP 侧 `moduleName` **精确匹配**确认 | **29** |
| 有实体证据、但 `moduleName` 与 UI 显示名不一致 | 3（`WiNEX医务管理`→`医务管理`；`WiNEX闭环管理`→`WiNEX闭环`；`WiNEX Polaris`→`医务科质量监管`） |
| 用户确认无表、MCP 无法验证（视为空容器） | 2（`WiNEX门诊护士站`、`中台服务管理平台`） |
| MCP 侧存在、UI 未列出 | 0（原判定已被推翻，见 3.2） |

**关键结论：模型设计器里有三套标识，必须分清。**

| 标识 | 例子 | 从哪拿 |
|---|---|---|
| 目录树节点显示名 | `WiNEX医务管理` | `model_query_canvas_info` 返回的 `path` 第二段 |
| API 存储的 `moduleName` | `医务管理` | `model_analyze.context.moduleName` |
| 产品线 `productName` | `WiNEX基础业务` | 数据血缘 `swimlaneName` / `entityProductName` |

三者**互不相等**，用错就查不到或得出错误结论。

## 2. 核验方法（三道工具）

### 方法 A：`model_query_class_id` 精确匹配（轻量，最省）

```
model_query_class_id(projectName="WiNEX", tableName=<已知表>, moduleName=<待验证 moduleName>)
```

- 返回 `["<classId>"]` → 该表确实属于这个 moduleName，**字面值正确**
- 返回 `[]` → 该表不在该模块名下（名称错，或表选错）

输出只有一行，不受大结果限制。**注意它比对的是 API 存储值，不是 UI 显示名**：
`WiNEX医务管理` 返回 `[]`，`医务管理` 才命中。

### 方法 B：`model_analyze(classId).context.moduleName`（权威，但重）

唯一能"从表反推模块"的手段。结果 10 万～100 万字符，自动落盘：

```bash
grep -m1 -o '"moduleName": "[^"]*"' <落盘文件>
grep -m1 -o '"component": "[^"]*"' <落盘文件>
```

### 方法 C：`model_query_canvas_info(canvasName=...)` 读 path（发现树节点名）

画布名在多个模块重复时，返回逐级路径：

```
WiNEX>>WiNEX医务管理>>MDM_医务管理>>基础设置
项目集>>模块(显示名)>>文件夹>>画布
```

只有**多命中**才返回 path，单命中只给 canvasId。这是唯一能拿到"树节点显示名"的接口。

## 3. 已确认的模块（21 个）

### 3.1 `moduleName` 与 UI 完全一致（20 个）

| # | UI 名称 | 证据实体（表 / classId） |
|---|---|---|
| 1 | WiNEX HIS | `PERSON` / `2174AFB3-556B-412C-BB99-A19E4C95E668`；`ACCOUNT` / `60A7D599-CF91-4B62-964A-881A940022B3` |
| 2 | WiNEX MY | `MY_ROLE_PERMISSION` / `0788ac15-1e66-4d97-cde7-da5830b44ba4` |
| 3 | WiNEX专科 | `ORAL_DIAG_PER_FAV_TAG_DEPT`、`OPHTH_EXAM_TEMPLATE`、`GYN_EMR_AUXILIARY_EXAM` |
| 4 | WiNEX住院医生站 | `INP_CLI_ORDER_ITEM_EXT` / `03964925-f4e1-1431-db34-c1f0f0a476e3`；`INP_SURGICAL_ANESTHESIA_PLAN`（component：医嘱流程跟踪） |
| 5 | WiNEX健康体检 | `PE_APP_CHANNEL` / `0355dd36-853f-4f50-b79e-e9b5dfa71976` |
| 6 | WiNEX分诊 | `TRIAGE_RECEPTION_SERVICE` / `08e892df-1a4b-7dee-fe04-a9911ae6eca2` |
| 7 | WiNEX护理文书 | `NIS_DATA_POOL`、`CHART_MAIN_ENCOUNTER_HISTORY` |
| 8 | WiNEX治疗 | `TMIS_TREAT_GROUP_THERAPIST` / `08af8f68-c8e7-6260-8494-08435b710095`（component：基础管理） |
| 9 | WiNEX电子病历 | `EMR_QC_RHB_RECORD`、`INP_EMR_TASK_TRIGGER_CONDITION` |
| 10 | WiNEX病区护士站 | `INPATIENT_ENCOUNTER` / `A6012FC0-D751-4877-972F-32FC1C9D8194` |
| 11 | WiNEX病理 | `PIS_SECTION_HQ_STD` / `01312765-d7e9-f521-440e-225220b0cfaf` |
| 12 | WiNEX知识中台 | `MKD_CHECK_RECORD_DRUG` / `03630cb8-e4e6-7dfd-e27a-e23a640d3286` |
| 13 | WiNEX移动护理 | `CYCLE_EXEC_SETTING` / `d25c7c56-ffe0-5e9f-647e-e1412c456d9b` |
| 14 | WiNEX门诊医生站 | `CLINICAL_ORDER_SPEC_DIS` / `d8b070cb-5ab2-03cf-f777-c25c0f928d7d` |
| 15 | WiNEX集成应用 | `EXAM_CV_DETAIL`、`DRUG_TRACE_RECON_DETAIL` |
| 16 | 执行域 | `EXEC_INTERFACE_DLL` / `85842F0E-6ED9-4224-9644-A2BB84F951D1`（component：待定 - 执行接口配置） |
| 17 | 病案管理 | `MAHP_DATABASE_CONFIG`、`OUTP_MA_TRTIP_ALLERGY`、`PL_BIZ_SYSTEM_CLASS`、`PL_ARCHIVE_BUSINESS_UNIT`、`QC_PROBLEM_APPLY`、`SURGERY_SELF_BLOOD`；[14 个画布统计](winex-medical-records-canvas-table-count.md) |
| 18 | WiNEX费用管理 | `IMIS_MDS_INPATIENT_FEE_DETAIL` / `f26dbdba-f3e4-b823-1860-0e231c086fd7`；`BSP_PARAM_VALUES`（component：BSP_参数） |
| 19 | WiNEX药品管理 | `MED_PURCHASE_SMPAA_ORD` / `072d966d-ff71-9e3c-ebbb-b8000fc54fd0` |
| 20 | WiNEX技术中台 | `CDP_MRT_CLASS` / `0eafc21c-1638-bf18-6aea-ed3b277c1c08`（component：病历模板） |
| 21 | PACS | `EXAM_APPOINT_CHARGE_ITEM` / `b1826526-6bbc-f7a6-eb87-3c8e2c34c692`；`DOC_SCHEDULE_DIC` / `0c30efc5-9f1d-9ab5-9531-7b95fec8f7f3`（用户指定的样本表，2026-12-07 实测命中） |
| 22 | WiNEX急诊护士 | `ENIS_ORDER_CHECK_DETAILS` / `21e6b9ad-d049-4461-0bb8-0eb22e7c97ac`；`ENIS_TRIAGE_DETAILS` / `b63db1fd-fb55-8e59-5df3-cf65b392eff3` |
| 23 | WiNEX手术 | `SAMS_COST_DTL` / `eb7db986-e18f-b287-2298-cc27689664d9`；`SAMS_OBS_DATA` / `0c794e44-78ce-4754-9f35-eaa675ff8001` |
| 24 | WiNEX病历质控 | `EMR_QC_PARAMETER` / `743f0874-9125-5052-a7f4-bd8532cb5a5a` |
| 25 | 临床域 | `MID_CLINIC_PATH_MAIN` / `9e474f98-3d79-fd49-be73-68e8fefdf000`；`MID_CPR_PATTERN_DETAIL_CY` / `1b1d7a35-5258-957d-922d-fd11406c0bea` |
| 26 | WiNEX_Cloud | `SAAS_BASE_ROLE` / `7bc99bbc-2328-454d-88fd-58da74b00cb1` |
| 27 | WiNEX业务中台 | `CLI_DIAG` / `b87f0231-7ddc-4b3c-8f4f-05414e8dab1a` |
| 28 | WiNEX患者权益 | `PINTS_PACKAGE` / `56553699-d991-c267-91f7-7248d2d47f78` |
| 29 | WiNEX归档 | `MATERNITY_DIAGNOSIS_INFO` / `88C08BEF-CA04-47E8-9DAE-D89810168614`；`TCM_DIAGNOSIS_INFO` / `DFD89BEB-F6DF-441E-A57E-9030257EC386`；`PATIENT_ENCOUNTER_DIAGNOSIS` / `D306A717-FB83-4511-A8C9-9DE7888C57CB` |

### 3.2 名称不一致（3 个）

| UI 显示名 | 实际 `moduleName` | 证据 |
|---|---|---|
| `WiNEX医务管理` | **`医务管理`**（无 `WiNEX ` 前缀） | `MED_TEAM_MEMBER_LEVEL` / `db543a05-121a-d2f7-eb1e-22a7f8ef145a`；`CLI_SURG_CLASS_AUTH_IMPORT` / `4384c39b-c261-b1b6-b825-ff6a656073e2`；`MRAS_RECTIFY` / `f5c91116-0118-0ddf-3395-0eae05542d95`；`MRAS_CONSUL_QUALITY` / `2dc63f50-9415-507a-cee4-0e372d8cbf5c` |
| `WiNEX闭环管理` | **`WiNEX闭环`**（去掉"管理"） | `CYCLE_SETTING_ROLE_BASE` / `11cc8c2d-a0c0-7922-0264-f56810205b97`（component：业务闭环）；`CYCLE_SETTING_ROLE` / `f4e78af1-b85b-49e7-9e67-47aa5552302e`；`CYCLE_QC_RULE_CONDITION` / `6bc5b495-382f-4b4e-9e0e-a0458d8362b2` |
| `WiNEX Polaris` | **`医务科质量监管`**（完全不同名） | `POL_PORTAL` / `3e8d17ad-c604-8552-bd70-9fdc99fb262b`；`POL_RULEWARN_MESREC` / `b23a66f9-2f9e-87a1-3ed6-90d48eece254`；`POL_PATIENT_RUN` / `d77e14ea-b722-3bf7-e5ad-31b4b507c911`；`POL_SCENE_MSG_CONFIG` / `e65d0c1b-f12c-0196-4bc6-fabc28b9470d`；`POL_MSI_GROUP` / `b860c813-b1ec-3130-a96a-927036bc2322` |

#### `WiNEX Polaris` ↔ `医务科质量监管` 的证据链（重要）

```
model_query_canvas_info(tableName="POL_PORTAL")
  → canvasId 039d2f21-2ff3-439c-8f48-fabdeeacfedc

model_query_canvas_info(canvasName="MDM_设置管理")   # 多命中，返回 path
  → WiNEX>>WiNEX Polaris>>MDM_定义态>>MDM_设置管理
    canvasId=039d2f21-...   ← 与上面同一画布

model_analyze(classId="3e8d17ad-...")   # POL_PORTAL 所在画布
  → moduleName = "医务科质量监管"
```

同一画布，两个接口给出两个名字：**树节点显示 `WiNEX Polaris`，`moduleName` 存储 `医务科质量监管`**。
所以 `医务科质量监管` 不是"截图之外的额外模块"，它就是 `WiNEX Polaris` 节点的存储名。

复现：

```
model_query_class_id(WiNEX, MED_TEAM_MEMBER_LEVEL, "WiNEX医务管理") → []
model_query_class_id(WiNEX, MED_TEAM_MEMBER_LEVEL, "医务管理")     → ["db543a05-..."]
```

同一现象在目录树 path 里也得到印证：`model_query_canvas_info(canvasName="基础设置")` 返回
`WiNEX>>WiNEX医务管理>>MDM_医务管理>>基础设置`——**树节点显示名带前缀，存储值不带**。

## 4. 关于 `医务科质量监管`（已归并）

早期版本把 `医务科质量监管` 当作"MCP 有、截图没有"的额外模块。**该结论已推翻**：它是 `WiNEX Polaris` 节点在 API 中的存储名（证据链见 3.2 末）。

后续用 `moduleName` 检索 `POL_*` 系列表（质量预警、核心制度运行、MDM 设置管理、场景消息、MSI 分组）时，应使用 `医务科质量监管`，而不是 `WiNEX Polaris`。

实测对照（同一批表，只换 moduleName）：

| 表 | `moduleName="医务科质量监管"` | `moduleName="WiNEX Polaris"` |
|---|---|---|
| `POL_SCENE_MSG_CONFIG` | `["e65d0c1b-..."]` | `[]` |
| `POL_MSI_GROUP` | `["b860c813-..."]` | `[]` |

→ 业务上它们确实是 Polaris 模块的表；技术上是 `moduleName` 用了另一个名字。**两者不矛盾，是同一条数据的两个字段。**

## 5. 用户确认无表、MCP 无法验证的节点（2 个）

| UI 节点 | 状态 | 说明 |
|---|---|---|
| `WiNEX门诊护士站` | 用户确认无表 | 尝试过 `OUTP_MA_ELEMENT_MAPPING`、`INJECTION_INFO`、`INFUSION_INSPECTION` 均未命中；该节点可能为空容器，或其实体挂在其他模块下 |
| `中台服务管理平台` | 用户确认无表 | 尝试过 `PLATFORM_STRUC_RESULT` 未命中；`moduleName` 字面值无法通过实体反查 |

两者作为目录树节点真实存在，但没有实体可供 `module_class_id` 精确匹配验证。**如果要确认它们的 `moduleName` 字面值**，只能在设计器里保存一次该节点下的画布提交评审，或向平台方索取模块字典。

## 5.1 已完成的排除记录（供复查）

| 表 | 曾误判的模块 | 实测归属 |
|---|---|---|
| `PL_ARCHIVE_BUSINESS_UNIT` | `WiNEX归档` | 病案管理 |
| `QC_PROBLEM_APPLY`、`QC_PROBLEM`、`NQC_REPOSITORY` | `WiNEX病历质控` | 病案管理 |
| `BSP_PARAM_VALUES` | `WiNEX业务中台` | WiNEX费用管理 |
| `SURGERY_SELF_BLOOD`、`INP_SURGICAL_ANESTHESIA_PLAN` | `WiNEX手术` | 病案管理 / WiNEX住院医生站 |
| `SAAS_INFO_EMERGENCY_DATA` | `WiNEX急诊护士` | 未命中（`ENIS_*` 才是） |
| `CDP_MRT_CLASS` | `临床域` | WiNEX技术中台 |
| `POL_RULEWARN_MESREC`、`POL_PATIENT_RUN`、`POL_MSI_PLAN` | `WiNEX Polaris` | 医务科质量监管（即 Polaris 的存储名） |
| `WiNEX闭环管理` | `CYCLE_QCB_RULE` | 未能确认（`CYCLE_EXEC_SETTING` 属 WiNEX移动护理） |

判读：**大量业务表集中在 病案管理 / WiNEX电子病历 / WiNEX住院医生站 / 医务管理 这几个大模块**，上述 13 个节点很可能是**空容器或仅含少量画布**（如 PACS、Cloud、归档这类集成/平台类节点）。

**补全方法**：在模型设计器里点开该节点，任选一个画布 → `model_query_canvas_info(canvasName=<画布名>)` 多命中即可读到 path；或对画布内任一表 `model_analyze` 读 `moduleName`。

## 6. 命名空间反例（不要混用三套标识）

| 表 | 血缘 `swimlaneName` / `entityProductName` | 真实 `moduleName` |
|---|---|---|
| `CLINICAL_ORDER_SPEC_DIS` | WiNEX门诊医生 | **WiNEX门诊医生站** |
| `INPATIENT_ENCOUNTER` | WiNEX大临床 | **WiNEX病区护士站** |
| `ACCOUNT` | WiNEX基础业务 | **WiNEX HIS** |
| `MED_TEAM_MEMBER_LEVEL` | — | **医务管理**（UI 显示 `WiNEX医务管理`） |
| `BSP_PARAM_VALUES` | — | **WiNEX费用管理**（`BSP` 前缀不代表业务中台） |
| `CDP_MRT_CLASS` | — | **WiNEX技术中台**（`CDP` 前缀不代表临床域） |
| `PL_ARCHIVE_BUSINESS_UNIT` | — | **病案管理**（`PL` 前缀不代表归档） |
| `SAMS_COST_DTL` / `SAMS_OBS_DATA` | — | **WiNEX手术**（`SAMS`=手术麻醉系统，非"服务"） |
| `MID_CLINIC_PATH_MAIN` / `MID_CPR_PATTERN_DETAIL_CY` | — | **临床域**（`MID` 前缀，且 `_CY` 后缀不代表草药） |
| `ENIS_ORDER_CHECK_DETAILS` / `ENIS_TRIAGE_DETAILS` | — | **WiNEX急诊护士**（`ENIS` 前缀不专属患者域） |
| `EXAM_APPOINT_CHARGE_ITEM` / `DOC_SCHEDULE_DIC` | — | **PACS**（`EXAM`/`DOC` 前缀不代表集成应用） |
| `SAAS_BASE_ROLE` | — | **WiNEX_Cloud**（`SAAS` 前缀不代表 SaaS 平台） |
| `CLI_DIAG` | — | **WiNEX业务中台**（`CLI` 前缀不代表临床/手术） |
| `CYCLE_SETTING_ROLE_BASE` | — | **WiNEX闭环**（UI 显示 `WiNEX闭环管理`） |
| `POL_PORTAL` / `POL_RULEWARN_*` / `POL_PATIENT_RUN` | — | **医务科质量监管**（UI 显示 `WiNEX Polaris`） |
| `MRAS_RECTIFY` / `MRAS_CONSUL_QUALITY` | — | **医务管理**（`MRAS` 前缀不专属病案，同前缀表也散落在病案管理） |
| `MATERNITY_DIAGNOSIS_INFO` / `TCM_DIAGNOSIS_INFO` / `PATIENT_ENCOUNTER_DIAGNOSIS` | — | **WiNEX归档**（产科/中医/就诊诊断表的归档副本，不代表专科模块） |

教训：**表名前缀不能推断模块归属**，**UI 显示名也不能当查询值**。`BSP`→费用管理、`CDP`→技术中台、`PL`→病案管理、`SAMS`→手术、`MID`→临床域、`SAAS`→WiNEX_Cloud、`CLI`→业务中台；而 `POL` 系列表在 UI 上挂在 `WiNEX Polaris` 节点下。

## 7. 复现命令清单

```bash
# 1) 取表 classId
model_query_table_info(tableName="PERSON")

# 2) 读真实模块（结果自动落盘，再 grep）
model_analyze(classId="2174AFB3-556B-412C-BB99-A19E4C95E668")
grep -m1 -o '"moduleName": "[^"]*"' <落盘文件>

# 3) 校验 moduleName 字面值（轻量）
model_query_class_id(projectName="WiNEX", tableName="PERSON", moduleName="WiNEX HIS")   # → ["2174AFB3-..."]
model_query_class_id(projectName="WiNEX", tableName="PERSON", moduleName="病案管理")     # → []

# 4) 读目录树显示名（多命中才有 path）
model_query_canvas_info(projectName="WiNEX", canvasName="基础设置")
```

## 8. 未核实事项

- 2 个节点用户确认无表（`WiNEX门诊护士站`、`中台服务管理平台`），其 `moduleName` 字面值无法通过实体反查。
- 截图是否包含全部模块（滚动截断 / 角色过滤）未确认。
- 树节点显示名与 `moduleName` 存储值的映射规则未总结出规律——已出现三种差异：去前缀（`WiNEX医务管理`→`医务管理`）、减词（`WiNEX闭环管理`→`WiNEX闭环`）、完全不同（`WiNEX Polaris`→`医务科质量监管`）。
- 各模块的命中依赖用户指定的样本表，未穷举模块下的全部画布。
