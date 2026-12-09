# 3、RIS5.3常用表结构

> 文档转换自: 3、RIS5.3常用表结构.docx


## RIS5.3数据库常用表结构说明

T_R_DICT_COLUMN
表说明：系统列定义字典表
T_R_DICT_OEM
其他应用定义表
T_R_DICT_PATSOURCE
病人来源字典表
T_R_DICT_STATION
站点注册表
T_R_DICT_WORD
字典表
T_R_LOG_INFO
日志表
T_R_PATIENT
PATIENT表
T_R_QUERY_UI
查询UI表
T_R_QUERY_UI_DEFINE
查询项配置表
T_R_STUDY
STUDY表
T_R_USER
用户表


## 表格_1

| 列名 | 类型 | 说明 |
| --- | --- | --- |
| F_COL_ID | NUMBER(10) | 系统列ID |
| F_TAB_ID | NUMBER(10) | 系统表定义ID对应T_R_DICT_TABEL |
| F_COL_NAME | VARCHAR2(32 CHAR) | 系统列名 |
| F_COL_TITLE | VARCHAR2(32 CHAR) | 系统列名称（用于界面显示） |
| F_COL_TYPE | VARCHAR2(16 CHAR) | 系统列类型 |
| F_COL_LEN | NUMBER(10) | 系统列长度 |
| F_COL_FLAG | NUMBER(10) | 系统列标志 |
| F_COL_PRINT_TITLE | VARCHAR2(50 CHAR) | 系统列名称（用于打印模板） |

**共 8 个字段**


## 表格_1（续）

| 列名 | 类型 | 说明 |
| --- | --- | --- |
| F_OEM_ID | NUMBER(10) | 列ID |
| F_STATION_ID | NUMBER(10) | 站点ID。设置应用在某一台站点使用。值为-1表示不限制站点。站点ID对应RIS系统维护中工作站注册工具中ID。 |
| F_OBJ_ID | NUMBER(10) | 模块ID。设置应用在某一模块中使用，见T_R_OBJ_MODULE。值为-1表示不限制模块。 |
| F_OEM_FUNC_ID | NUMBER(10) | 权限ID。见T_R_DICT_FUNC。-1表示用户不需要授权即可使用。 |
| F_EXE_PATH | VARCHAR2(100 CHAR) | 应用的路径 |
| F_EXE_NAME | VARCHAR2(50 CHAR) | 应用显示在菜单中的名称 |
| F_EXE_PARAM | VARCHAR2(100 CHAR) | 传输参数 |
| F_EXE_WAIT_FLAG | NUMBER(10) | 调用方式 |

**共 8 个字段**


## 表格_1（续）

| 列名 | 类型 | 说明 |
| --- | --- | --- |
| F_PSOURCE_ID | NUMBER(10) | ID |
| F_PSOURCE_NAME | VARCHAR2(50 CHAR) | 病人来源名称 |
| F_PSOURCE_FLAG | NUMBER(10) | 标志 |
| F_PSOURCE_CODE | VARCHAR2(50 CHAR) | 编码 |

**共 4 个字段**


## 表格_1（续）

| 列名 | 类型 | 说明 |
| --- | --- | --- |
| F_STATION_ID | NUMBER(10) | 站点ID |
| F_STATION_NAME | VARCHAR2(50 CHAR) | 站点名称 |
| F_STATION_IP | VARCHAR2(20 CHAR) | 站点IP |
| F_STYPE_ID | NUMBER(10) | 站点类型ID。100代表服务器。同一个系统只能有1个服务器。 |

**共 4 个字段**


## 表格_1（续）

| 列名 | 类型 | 说明 |
| --- | --- | --- |
| F_COL_ID | NUMBER(10) | 系统列ID，对应T_R_DICT_COLUMN的F_COL_ID。 |
| F_WORD_ID | NUMBER(10) | 同一系统列ID的字典项目序号。 |
| F_WORD_CODE | VARCHAR2(20 CHAR) | 字典项目简写。 |
| F_WORD_NAME | VARCHAR2(200 CHAR) | 字典项目内容。 |

**共 4 个字段**


## 表格_1（续）

| 列名 | 类型 | 说明 |
| --- | --- | --- |
| F_LOG_ID | NUMBER(10) | 列ID |
| F_STATION_ID | NUMBER(10) | 站点ID |
| F_USER_ID | NUMBER(10) | 用户ID |
| F_OBJ_ID | NUMBER(10) | 模块ID |
| F_FUNC_ID | NUMBER(10) | 所用模块权限 |
| F_STU_ID | NUMBER(10) | 检查ID |
| F_LOG_INFO | VARCHAR2(500 CHAR) | 日志记载内容 |
| F_LOG_TIME | VARCHAR2(50 CHAR) | 日志记载时间 |

**共 8 个字段**


## 表格_1（续）

| 列名 | 类型 | 说明 |
| --- | --- | --- |
| F_PAT_ID | NUMBER(10) | 病人ID |
| F_PAT_NAME | VARCHAR2(32 CHAR) | 病人姓名 |
| F_PAT_UID | VARCHAR2(64 CHAR) | 病人UID |
| F_PAT_NO | VARCHAR2(32 CHAR) | 病人编号 |
| F_SEX_ID | NUMBER(10) | 性别ID |
| F_PAT_BIRTH | VARCHAR2(50 CHAR) | 生日 |
| F_PAT_ID_CARD | VARCHAR2(20 CHAR) | 身份证号 |
| F_PAT_NAME1 | VARCHAR2(30 CHAR) | 保留列 |
| F_PAT_NAME2 | VARCHAR2(30 CHAR) | 保留列 |
| F_PAT_NAME3 | VARCHAR2(30 CHAR) | 保留列 |
| F_PAT_NAME4 | VARCHAR2(30 CHAR) | 保留列 |
| F_PAT_NAME5 | VARCHAR2(30 CHAR) | 保留列 |
| F_PAT_SPARE1 | VARCHAR2(50 CHAR) | 保留列 |
| F_PAT_SPARE2 | VARCHAR2(50 CHAR) | 保留列 |
| F_PAT_SPARE3 | VARCHAR2(50 CHAR) | 保留列 |
| F_PAT_SPARE4 | VARCHAR2(50 CHAR) | 保留列 |
| F_PAT_SPARE5 | VARCHAR2(50 CHAR) | 保留列 |
| F_PAT_SPARE6 | VARCHAR2(50 CHAR) | 保留列 |
| F_PAT_SPARE7 | VARCHAR2(50 CHAR) | 保留列 |
| F_PAT_SPARE8 | VARCHAR2(50 CHAR) | 保留列 |
| F_PAT_SPARE9 | VARCHAR2(50 CHAR) | 保留列 |
| F_PAT_SPARE10 | VARCHAR2(50 CHAR) | 保留列 |
| F_PAT_SPARE11 | VARCHAR2(50 CHAR) | 保留列 |
| F_PAT_SPARE12 | VARCHAR2(50 CHAR) | 保留列 |
| F_PAT_SPARE13 | VARCHAR2(50 CHAR) | 保留列 |
| F_PAT_SPARE14 | VARCHAR2(50 CHAR) | 保留列 |
| F_PAT_SPARE15 | VARCHAR2(50 CHAR) | 保留列 |
| F_PAT_SPARE16 | VARCHAR2(100 CHAR) | 保留列 |
| F_PAT_SPARE17 | VARCHAR2(100 CHAR) | 保留列 |
| F_PAT_SPARE18 | VARCHAR2(100 CHAR) | 保留列 |
| F_PAT_SPARE19 | VARCHAR2(100 CHAR) | 保留列 |
| F_PAT_SPARE20 | VARCHAR2(100 CHAR) | 保留列 |
| F_PAT_PHYS_ID | NUMBER(10) |  |
| F_PAT_PRAC_ID | NUMBER(10) |  |

**共 34 个字段**


## 表格_1（续）

| 列名 | 类型 | 说明 |
| --- | --- | --- |
| F_QUI_ID | NUMBER(10) | QUI_ID |
| F_QUI_NAME | VARCHAR2(50 CHAR) | 查询名称 |
| F_QDATE_TYPE_ID | NUMBER(10) | 日期类型 |
| F_QDATE_INTERVAL_ID | NUMBER(10) |  |

**共 4 个字段**


## 表格_1（续）

| 列名 | 类型 | 说明 |
| --- | --- | --- |
| F_QUI_ID | NUMBER(10) | QUI_ID |
| F_QCOL_ID | NUMBER(10) | 列ID，对应T_R_DICT_COLUMN。 |
| F_QITEM_INDEX | NUMBER(10) | 排列顺序 |
| F_QITEM_TYPE | NUMBER(10) | 查询内容类型：编辑框、下拉框、日期框等。 |
| F_QITEM_FLAG | NUMBER(10) | 查询项标志 |
| F_QITEM_CONTEXT | VARCHAR2(50 CHAR) | 查询项名称 |
| F_QVALUES_SQL | VARCHAR2(200 CHAR) | 下拉框所含内容的SQL语句 |
| F_QDATE_FORMAT | VARCHAR2(20 CHAR) | 日期格式 |
| F_QFILTER_FORMAT | VARCHAR2(200 CHAR) | 数据库列与查询内容的关系 |

**共 9 个字段**


## 表格_1（续）

| 列名 | 类型 | 说明 |
| --- | --- | --- |
| F_VST_ID | NUMBER(10) | 就诊ID |
| F_STU_ID | NUMBER(10) | 检查ID |
| F_STU_UID | VARCHAR2(64 CHAR) | 检查UID |
| F_STU_NO | VARCHAR2(32 CHAR) | 检查号 |
| F_AGE | VARCHAR2(6 CHAR) | 年龄 |
| F_AGE_ID | NUMBER(10) | 年龄单位ID |
| F_STATUS_ID | NUMBER(10) | 状态ID |
| F_CM_STATUS_ID | NUMBER(10) |  |
| F_OT_STATUS_ID | NUMBER(10) | 其他状态ID |
| F_OT_STATUSEX_ID | NUMBER(10) |  |
| F_STU_PLACE | VARCHAR2(250 CHAR) | 检查项目 |
| F_MACHINE_ID | NUMBER(10) | 检查设备ID |
| F_STU_TYPE_ID | NUMBER(10) | 就诊类型ID |
| F_CLASS_ID | NUMBER(10) |  |
| F_STU_LOCK_STATION_ID | NUMBER(10) | 锁定站点ID |
| F_STU_LOCK_USER_ID | NUMBER(10) | 锁定用户ID |
| F_STU_LOCK_TIME | VARCHAR2(30 CHAR) | 锁定时间 |
| F_STU_DATE | VARCHAR2(10 CHAR) | 登记日期 |
| F_STU_TIME | VARCHAR2(8 CHAR) | 登记时间 |
| F_STU_REG_DATE | VARCHAR2(20 CHAR) |  |
| F_STU_PRICE | NUMBER | 费用 |
| F_STU_EX_PRICE | NUMBER |  |
| F_FILM_COUNT | NUMBER(10) | 胶片数量 |
| F_STU_IMG_COUNT | NUMBER(10) | 图像数量 |
| F_STU_IMG_DATE | VARCHAR2(10 CHAR) | 接收图像日期 |
| F_STU_IMG_TIME | VARCHAR2(8 CHAR) | 接收图像时间 |
| F_PHYS_ID | NUMBER(10) |  |
| F_PRAC_ID | NUMBER(10) |  |
| F_WFLOW_ID | NUMBER(10) |  |
| F_STU_SPARE1 | VARCHAR2(50 CHAR) | 保留列 |
| F_STU_SPARE2 | VARCHAR2(50 CHAR) | 保留列 |
| F_STU_SPARE3 | VARCHAR2(50 CHAR) | 保留列 |
| F_STU_SPARE4 | VARCHAR2(50 CHAR) | 保留列 |
| F_STU_SPARE5 | VARCHAR2(50 CHAR) | 保留列 |
| F_MACHINE_ID_LIST | VARCHAR2(50 CHAR) | 设备列表ID |
| F_MACHINE_NAME_LIST | VARCHAR2(200 CHAR) | 设备名称ID |
| F_STU_EXAM_DATE | VARCHAR2(10 CHAR) | 检查日期 |
| F_STU_EXAM_TIME | VARCHAR2(8 CHAR) | 检查时间 |
| F_RPT_COUNT | NUMBER(10) | 报告数量 |
| F_COMMENT_COUNT | NUMBER(10) |  |
| F_COMMENT_FLAG | NUMBER(10) |  |
| F_STU_DSP_FLAG | NUMBER(10) |  |
| F_STU_SER_NO | VARCHAR2(4 CHAR) | 序号 |
| F_STU_DEL_FLAG | NUMBER(10) | 删除标志 |
| F_STU_SER_NO_EX | NUMBER(10) |  |

**共 45 个字段**


## 表格_1（续）

| 列名 | 类型 | 说明 |
| --- | --- | --- |
| F_USER_ID | NUMBER(10) | 用户ID |
| F_USER_NAME | VARCHAR2(16 CHAR) | 用户登录名 |
| F_USER_TITLE | VARCHAR2(32 CHAR) | 用户全名 |
| F_PASSWORD | VARCHAR2(16 CHAR) | 用户密码 |
| F_USER_FLAG | NUMBER(10) | 类别标志。1为用户，2为用户组。 |
| F_USER_DESC | VARCHAR2(100 CHAR) | 用户描述 |
| F_OBJ_ID | NUMBER(10) | 默认模块ID |
| F_MUSER_SYS | VARCHAR2(50 CHAR) |  |
| F_DEPT_ID | NUMBER(10) | 所属科室ID |
| F_PUBLIC_KEY | VARCHAR2(300 CHAR) |  |
| F_PRIVATE_KEY | VARCHAR2(300 CHAR) |  |
| F_MIRC_ADMIN_FLAG | VARCHAR2(20 CHAR) |  |
| F_ENABLED | NUMBER(10) |  |
| F_SIGNATURE_IMG | VARCHAR2(2000 CHAR) |  |

**共 14 个字段**
