# 接口索引

共 607 个 HTTP 操作、604 个路径；按 Swagger 标签列出。

以 `HTTP 方法 + 路径` 定位接口；operationId 用于检索。

## APP客户端登录（6）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| GET | [`/api/v1/mobile/auth/getMobileCaptchaImage`](domains/app-5a74e371.md#op-fc0c1ed54f95) | getMobileCaptchaImageUsingGET | 获取验证码 |
| GET | [`/api/v1/mobile/auth/getUserInfos`](domains/app-5a74e371.md#op-d18c75259208) | getUserInfoUsingGET | 获取用户详情 |
| POST | [`/api/v1/mobile/auth/handleLogin`](domains/app-5a74e371.md#op-91be25f56be3) | handleLoginUsingPOST | 移动端登录 |
| GET | [`/api/v1/mobile/auth/handleLogout`](domains/app-5a74e371.md#op-cd16f686e65d) | handleLogoutUsingGET | 退出登录 |
| POST | [`/api/v1/mobile/setting/getIndicatorSettingList/{userSerialNumber}`](domains/app-5a74e371.md#op-8bec679c7601) | getIndicatorSettingListUsingPOST | 获取指标设置列表 |
| POST | [`/api/v1/mobile/setting/saveIndicatorSetting/{userSerialNumber}/{reportId}`](domains/app-5a74e371.md#op-ee6bce4bfac6) | saveIndicatorSettingUsingPOST | 保存指标设置 |

## DVE回调接口（1）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/dve/dveChangeNotice`](domains/dve-1a787423.md#op-b23a8291cb49) | queryMobileMenuUsingPOST | DVE回调接口 |

## Demo存储（13）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/dvDemoProcedure/delete/{ids}`](domains/demo-24eeeb80.md#op-2b39dbbc49a4) | deleteUsingPOST_9 | 删除 |
| POST | [`/api/v1/dvDemoProcedure/exportDemoProcedure`](domains/demo-24eeeb80.md#op-230ea1144ef2) | exportDemoProcedureUsingPOST | 导出demo存储过程 |
| POST | [`/api/v1/dvDemoProcedure/geneProcedure`](domains/demo-24eeeb80.md#op-f82fb29ae215) | geneProcedureUsingPOST | 生成存储过程 |
| GET | [`/api/v1/dvDemoProcedure/get/{id}`](domains/demo-24eeeb80.md#op-35eca7d5f64d) | getByIdUsingGET_9 | 获取单个信息 |
| GET | [`/api/v1/dvDemoProcedure/getProcedureName/{screenName}`](domains/demo-24eeeb80.md#op-6041b1745113) | getProcedureNameUsingGET | 生成存储过程编码 |
| POST | [`/api/v1/dvDemoProcedure/list`](domains/demo-24eeeb80.md#op-65732916e454) | pageListUsingPOST_11 | 分页查询 |
| POST | [`/api/v1/dvDemoProcedure/listAll`](domains/demo-24eeeb80.md#op-08133c232950) | listAllUsingPOST_3 | 查所有数据 |
| POST | [`/api/v1/dvDemoProcedure/save`](domains/demo-24eeeb80.md#op-2d190d64c692) | saveUsingPOST_10 | 保存 |
| POST | [`/api/v1/dvDemoProcedureData/delete/{ids}`](domains/demo-24eeeb80.md#op-6be03263b4c6) | deleteUsingPOST_8 | 删除 |
| GET | [`/api/v1/dvDemoProcedureData/get/{id}`](domains/demo-24eeeb80.md#op-834026e1266f) | getByIdUsingGET_8 | 获取单个信息 |
| GET | [`/api/v1/dvDemoProcedureData/getCodeList/{id}`](domains/demo-24eeeb80.md#op-eff7bd7caa5e) | getCodeListUsingGET | 获取列表 |
| POST | [`/api/v1/dvDemoProcedureData/list`](domains/demo-24eeeb80.md#op-d9a22131a2bc) | pageListUsingPOST_10 | 分页查询 |
| POST | [`/api/v1/dvDemoProcedureData/save`](domains/demo-24eeeb80.md#op-8d9144336ed5) | saveUsingPOST_9 | 保存 |

## GPT（2）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/gpt/analysisReportByChartData`](domains/gpt-bacef3aa.md#op-9a94f58d5ebc) | analysisReportByTemplateUsingPOST | 分析报告-通过模板 |
| POST | [`/api/v1/gpt/ask`](domains/gpt-bacef3aa.md#op-11a145b96121) | askUsingPOST | 给gpt提问题 |

## X（4）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/delete/{ids}`](domains/x-c032adc1.md#op-dac9c4ca0595) | dv_19 | dv:删除 |
| GET | [`/api/v1/appIndicator/get/{id}`](domains/x-c032adc1.md#op-191279051bbc) | dv_20 | dv:获取单个信息 |
| POST | [`/api/v1/appIndicator/list`](domains/x-c032adc1.md#op-a10eda202964) | dv_21 | dv:分页查询 |
| POST | [`/api/v1/appIndicator/save`](domains/x-c032adc1.md#op-4643a9bf3a2a) | dv_22 | dv:保存 |

## auth工具（2）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/auth/tools/accessToken`](domains/auth-e31df8c2.md#op-da40fb919f5a) | accessTokenUsingPOST | 获取accessToken |
| POST | [`/api/v1/auth/tools/mobile/accessToken`](domains/auth-e31df8c2.md#op-56441d010106) | mobileAccessTokenUsingPOST | 获取mobile accessToken |

## dwp主题计算（9）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/dwp/indicator/exportData`](domains/dwp-3903087c.md#op-2c971fc06950) | exportDataUsingPOST_1 | 指标数据导出 |
| POST | [`/api/v1/dwp/indicator/exportOriginData`](domains/dwp-3903087c.md#op-f5910c970aff) | exportDataUsingPOST | 指标原始数据导出 |
| POST | [`/api/v1/dwp/indicator/gatherPagelist`](domains/dwp-3903087c.md#op-fcf154912d71) | gatherPagelistUsingPOST | 分页查询 |
| POST | [`/api/v1/dwp/indicator/getAllIndicators`](domains/dwp-3903087c.md#op-24f9c9005bc3) | getAllIndicatorsUsingPOST | 查询所有指标 |
| POST | [`/api/v1/dwp/indicator/getData`](domains/dwp-3903087c.md#op-16a09f2e9ad5) | getDataUsingPOST | 主题计算 |
| POST | [`/api/v1/dwp/indicator/getDataDetail`](domains/dwp-3903087c.md#op-8698decc3efb) | getDataDetailUsingPOST | 主题下钻 |
| GET | [`/api/v1/dwp/indicator/getIndicatorGatherDetail`](domains/dwp-3903087c.md#op-46d5e73857b8) | getIndicatorGatherDetailUsingGET | 主题指标详情 |
| GET | [`/api/v1/dwp/indicator/getIndicatorGatherList`](domains/dwp-3903087c.md#op-4ee944166b49) | getIndicatorGatherListUsingGET | 主题指标详情列表 |
| POST | [`/api/v1/dwp/indicator/pagelist`](domains/dwp-3903087c.md#op-f62c3ad9425b) | pageListUsingPOST_26 | 分页查询 |

## nginx server 配置-wxp部署-接口自动获取（1）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/framework/service/nginx/listenPort/queryAll`](domains/nginx-server-wxp-c67edb2e.md#op-cc0dc8839b7a) | getNginxConfigUsingPOST | WXP监听接口获取前端 nginx 配置 |

## 三方免密授权管理（6）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/thirdFreeAuth/add`](domains/tag-17a59ca4.md#op-a4525c8a11ce) | addUsingPOST_4 | 新增授权配置 |
| GET | [`/api/v1/thirdFreeAuth/delete/{id}`](domains/tag-17a59ca4.md#op-62a15fd365ba) | deleteUsingGET | 删除授权配置 |
| GET | [`/api/v1/thirdFreeAuth/list`](domains/tag-17a59ca4.md#op-ecf35802c1c0) | listUsingGET_1 | 分页查询授权配置 |
| GET | [`/api/v1/thirdFreeAuth/toggleStatus/{id}`](domains/tag-17a59ca4.md#op-310dbd916922) | toggleStatusUsingGET | 启用/禁用切换 |
| POST | [`/api/v1/thirdFreeAuth/update`](domains/tag-17a59ca4.md#op-faeb50322b7d) | updateUsingPOST_2 | 编辑授权配置 |
| GET | [`/api/v1/thirdFreeAuth/{id}`](domains/tag-17a59ca4.md#op-6cf447008e1f) | getByIdUsingGET_25 | 查询单条配置 |

## 三方免密登录（1）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| GET | [`/api/v1/mobile_fuxin/ddqv/thirdFree/thirdFreeLogin`](domains/tag-cf8a12fe.md#op-ad8bff3978b9) | thirdFreeLoginUsingGET | 三方免密登录 |

## 下钻明细-DF转发使用（2）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/drillDown/detail`](domains/df-46d75096.md#op-e6bf5a2f789a) | drillDownDetailUsingPOST | 获取下钻明细 |
| POST | [`/api/v1/drillDown/simplifyDrillDownSave`](domains/df-46d75096.md#op-2921e7db7b51) | simplifyDrillDownSaveUsingPOST | 简化指标明细保存-server |

## 主题资源（6）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/resources/theme/delete/{ids}`](domains/tag-57583083.md#op-078bdf1550d2) | deleteUsingPOST_25 | 删除 |
| POST | [`/api/v1/resources/theme/export/{ids}`](domains/tag-57583083.md#op-07a2ba380783) | exportUsingPOST_4 | 导出 |
| POST | [`/api/v1/resources/theme/get/{id}`](domains/tag-57583083.md#op-54963edd2951) | getByIdUsingPOST_6 | 获取单个信息 |
| POST | [`/api/v1/resources/theme/import`](domains/tag-57583083.md#op-4fa4aa3d2685) | uploadResourceZipUsingPOST_5 | 导入 |
| POST | [`/api/v1/resources/theme/list`](domains/tag-57583083.md#op-168810693933) | pageListUsingPOST_25 | 分页查询 |
| POST | [`/api/v1/resources/theme/save`](domains/tag-57583083.md#op-be4f4034d76b) | saveUsingPOST_26 | 保存 |

## 交付工具（4）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| GET | [`/api/v1/deliver/getConfirmUserList`](domains/tag-cf774870.md#op-b0dba9c3203e) | dv_1 | dv:获取全部用户信息 |
| GET | [`/api/v1/deliver/getCurrentUser`](domains/tag-cf774870.md#op-b108f984b7e1) | dv_2 | dv:获取当前用户信息 |
| POST | [`/api/v1/deliver/indicator/listAll`](domains/tag-cf774870.md#op-92e5685b1b74) | dv_3 | dv:获取交付工具指标调研列表 |
| GET | [`/api/v1/deliver/menu/listAll`](domains/tag-cf774870.md#op-0c6f1effbfee) | dv_4 | dv:获取搜索菜单 |

## 交付管理-权限菜单解析（13）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/deliver/appDeliverPlatMenu/delete/{ids}`](domains/tag-24e644a9.md#op-fcd9ec2aca30) | dv_5 | dv:删除 |
| GET | [`/api/v1/deliver/appDeliverPlatMenu/fullFlowControl`](domains/tag-24e644a9.md#op-71e9cb7c89ec) | fullFlowControlUsingGET | 全流程控制 |
| GET | [`/api/v1/deliver/appDeliverPlatMenu/get/{id}`](domains/tag-24e644a9.md#op-a36acbcd1c42) | dv_6 | dv:获取单个信息 |
| GET | [`/api/v1/deliver/appDeliverPlatMenu/initSystemCode`](domains/tag-24e644a9.md#op-aa9d53f057a5) | initSystemCodeUsingGET | 初始化系统代码 |
| POST | [`/api/v1/deliver/appDeliverPlatMenu/list`](domains/tag-24e644a9.md#op-2b3f3f707495) | dv_7 | dv:分页查询 |
| GET | [`/api/v1/deliver/appDeliverPlatMenu/parseScreenIndicator`](domains/tag-24e644a9.md#op-71ba44f0fae5) | parseScreenIndicatorUsingGET | 解析画布指标 |
| GET | [`/api/v1/deliver/appDeliverPlatMenu/pushDataToOdr`](domains/tag-24e644a9.md#op-4ad0e0a88917) | pushDataToOdrUsingGET | 推送数据到ODR |
| GET | [`/api/v1/deliver/appDeliverPlatMenu/queryDeliverMenuTree`](domains/tag-24e644a9.md#op-d0a397713c32) | dv_8 | dv:根据系统查询交付菜单树 |
| POST | [`/api/v1/deliver/appDeliverPlatMenu/refreshMenuState`](domains/tag-24e644a9.md#op-f6c4f3c315aa) | dv_9 | dv:菜单状态刷新（dryRun 默认 true 只预览；false 执行） |
| GET | [`/api/v1/deliver/appDeliverPlatMenu/runChainConfirmFlow`](domains/tag-24e644a9.md#op-158d8a00952b) | runChainConfirmFlowUsingGET | 链路确认-链路更新 |
| POST | [`/api/v1/deliver/appDeliverPlatMenu/save`](domains/tag-24e644a9.md#op-93dff7e0c0df) | dv_10 | dv:保存 |
| GET | [`/api/v1/deliver/appDeliverPlatMenu/singleReportFlowControl`](domains/tag-24e644a9.md#op-0aebbf9bb1a6) | singleReportFlowControlUsingGET | 解析单个报表画布指标 |
| GET | [`/api/v1/deliver/appDeliverPlatMenu/singleReportRunData`](domains/tag-24e644a9.md#op-3eac1d15b164) | singleReportRunDataUsingGET | 单个报表数据重跑 |

## 交付管理-画布指标关联关系（4）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/deliver/appDeliverScreenIndicatorRelation/delete/{ids}`](domains/tag-b736b28d.md#op-eb2bea3d809d) | dv_11 | dv:删除 |
| GET | [`/api/v1/deliver/appDeliverScreenIndicatorRelation/get/{id}`](domains/tag-b736b28d.md#op-f90108827416) | dv_12 | dv:获取单个信息 |
| POST | [`/api/v1/deliver/appDeliverScreenIndicatorRelation/list`](domains/tag-b736b28d.md#op-2e098e87eaee) | dv_13 | dv:分页查询 |
| POST | [`/api/v1/deliver/appDeliverScreenIndicatorRelation/save`](domains/tag-b736b28d.md#op-fd8a03728856) | dv_14 | dv:保存 |

## 交付管理-系统总览配置（4）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/deliver/appDeliverSysOverviewConfig/delete/{ids}`](domains/tag-61ff88bf.md#op-efff26fddd0a) | dv_15 | dv:删除 |
| GET | [`/api/v1/deliver/appDeliverSysOverviewConfig/get/{id}`](domains/tag-61ff88bf.md#op-6ebebaa48822) | dv_16 | dv:获取单个信息 |
| POST | [`/api/v1/deliver/appDeliverSysOverviewConfig/list`](domains/tag-61ff88bf.md#op-47a96f31df8e) | dv_17 | dv:分页查询 |
| POST | [`/api/v1/deliver/appDeliverSysOverviewConfig/save`](domains/tag-61ff88bf.md#op-e283475959df) | dv_18 | dv:保存 |

## 任务（6）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/sys/job/add`](domains/tag-3172b317.md#op-3608934e2051) | addUsingPOST | add |
| POST | [`/api/v1/sys/job/changesStatus/{jobId}/{stop}`](domains/tag-3172b317.md#op-269b3875722b) | changesStatusUsingPOST | changesStatus |
| POST | [`/api/v1/sys/job/del/{jobId}`](domains/tag-3172b317.md#op-6cbe8b0732ed) | delUsingPOST | del |
| POST | [`/api/v1/sys/job/get/{jobId}`](domains/tag-3172b317.md#op-53da04b6005d) | getUsingPOST | get |
| GET | [`/api/v1/sys/job/reload`](domains/tag-3172b317.md#op-c419e3e9f476) | reloadUsingGET | reload |
| POST | [`/api/v1/sys/job/update`](domains/tag-3172b317.md#op-cc084e586a35) | updateUsingPOST | update |

## 关注信息（5）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/mobile/attention/deleteAttention`](domains/tag-13fa404b.md#op-053e3556d12f) | deleteAttentionUsingPOST | 删除关注 |
| POST | [`/api/v1/mobile/attention/deleteAttentionFolder`](domains/tag-13fa404b.md#op-d1e1093c4f69) | deleteAttentionFolderUsingPOST | 删除关注文件夹 |
| POST | [`/api/v1/mobile/attention/getAttentionList/{userName}`](domains/tag-13fa404b.md#op-6e807ed3f944) | getAttentionListUsingPOST | 获取关注列表 |
| POST | [`/api/v1/mobile/attention/saveAttention`](domains/tag-13fa404b.md#op-32a2a2dc8896) | saveAttentionUsingPOST | 保存关注信息 |
| POST | [`/api/v1/mobile/attention/saveAttentionFolder`](domains/tag-13fa404b.md#op-34c1f18e6e33) | saveAttentionFolderUsingPOST | 保存关注文件夹 |

## 北大报表口径日志（4）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/sysBdReportLog/delete/{ids}`](domains/tag-32825620.md#op-99089c12c0ec) | dv_46 | dv:删除 |
| GET | [`/api/v1/sysBdReportLog/get/{id}`](domains/tag-32825620.md#op-849a1883c9ba) | dv_47 | dv:获取单个信息 |
| POST | [`/api/v1/sysBdReportLog/list`](domains/tag-32825620.md#op-4813514a823f) | dv_48 | dv:分页查询 |
| POST | [`/api/v1/sysBdReportLog/save`](domains/tag-32825620.md#op-ccd04aa6591d) | dv_49 | dv:保存 |

## 北大报表口径配置（4）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/sysBdReportConfig/delete/{ids}`](domains/tag-94014feb.md#op-1f0df44ba567) | dv_42 | dv:删除 |
| GET | [`/api/v1/sysBdReportConfig/get/{id}`](domains/tag-94014feb.md#op-30cb764f23e1) | dv_43 | dv:获取单个信息 |
| GET | [`/api/v1/sysBdReportConfig/queryMenuList`](domains/tag-94014feb.md#op-651c05837963) | dv_44 | dv:分页查询 |
| POST | [`/api/v1/sysBdReportConfig/save`](domains/tag-94014feb.md#op-aec4c070722a) | dv_45 | dv:保存 |

## 即时分析-sql模型（3）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/dataView/ga/sql/data`](domains/sql-741105f4.md#op-db1cca296c8b) | getSqlModelResultUsingPOST | 获取sql模型-计算结果 |
| POST | [`/api/v1/dataView/ga/sql/detail`](domains/sql-741105f4.md#op-f50a3a658d02) | getSqlModelDetailUsingPOST | 获取sql模型-字段详情 |
| POST | [`/api/v1/dataView/ga/sql/list`](domains/sql-741105f4.md#op-5abfc8b19a14) | getSqlModelListUsingPOST | 获取sql模型-list(分页) |

## 即时分析-助手（1）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/dataView/ga/helper/getUnit`](domains/tag-e4c276b1.md#op-4865fa3d1617) | getUnitUsingPOST | 获取计算单位配置 |

## 地图管理（7）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/resources/map/delete/{ids}`](domains/tag-bd4d4c75.md#op-d48dec8db9d5) | deleteUsingPOST_19 | 删除 |
| POST | [`/api/v1/resources/map/export/{id}`](domains/tag-bd4d4c75.md#op-011f30159956) | exportUsingPOST_2 | 导出 |
| POST | [`/api/v1/resources/map/get/{id}`](domains/tag-bd4d4c75.md#op-c0b59b13e560) | getByIdUsingPOST_3 | 获取单个信息 |
| POST | [`/api/v1/resources/map/import`](domains/tag-bd4d4c75.md#op-c3c2437ed21c) | importDataUsingPOST | 导入 |
| POST | [`/api/v1/resources/map/list`](domains/tag-bd4d4c75.md#op-7e5479adb681) | pageListUsingPOST_20 | pageList |
| POST | [`/api/v1/resources/map/listAll`](domains/tag-bd4d4c75.md#op-1508cd3ea634) | listAllUsingPOST_7 | 查所有数据 |
| POST | [`/api/v1/resources/map/save`](domains/tag-bd4d4c75.md#op-c37b654e86db) | saveUsingPOST_20 | 保存 |

## 多语言知识库（5）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/sysMultilingualDict/batchSave`](domains/tag-888a5e21.md#op-f9d29bf520e6) | dv_50 | dv:批量保存 |
| POST | [`/api/v1/sysMultilingualDict/deleteByCode`](domains/tag-888a5e21.md#op-a9c9667d66c3) | dv_51 | dv:根据code删除 |
| GET | [`/api/v1/sysMultilingualDict/get/{id}`](domains/tag-888a5e21.md#op-a4f83f0196bd) | dv_52 | dv:获取单个信息 |
| POST | [`/api/v1/sysMultilingualDict/list`](domains/tag-888a5e21.md#op-818b509458ff) | dv_53 | dv:分页查询 |
| POST | [`/api/v1/sysMultilingualDict/save`](domains/tag-888a5e21.md#op-5e5b4af9a34e) | dv_54 | dv:保存 |

## 字典数据信息（10）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/dict/data/delete/{ids}`](domains/tag-60df14df.md#op-37c7f4ca84f9) | deleteUsingPOST_11 | 删除字典项 |
| GET | [`/api/v1/dict/data/get/{id}`](domains/tag-60df14df.md#op-263afa8b4743) | getByIdUsingGET_11 | 获取单个信息 |
| POST | [`/api/v1/dict/data/list`](domains/tag-60df14df.md#op-0091a49732ba) | pageListUsingPOST_13 | 分页获取字典数据项 |
| POST | [`/api/v1/dict/data/save`](domains/tag-60df14df.md#op-35454ae6a664) | saveUsingPOST_12 | 保存字典项 |
| GET | [`/api/v1/dict/data/type/{categoryCode}`](domains/tag-60df14df.md#op-dba3af656677) | getDictInfoByCategoryCodeUsingGET | 通过字典分类Code获取数据 |
| POST | [`/api/v1/mobile_fuxin/dict/data/delete/{ids}`](domains/tag-60df14df.md#op-6e5c311ec8d3) | 字典项 | 字典项:删除字典项 |
| GET | [`/api/v1/mobile_fuxin/dict/data/get/{id}`](domains/tag-60df14df.md#op-7781f0126af7) | 获取单个信息_2 | 获取单个信息:获取单个信息 |
| POST | [`/api/v1/mobile_fuxin/dict/data/list`](domains/tag-60df14df.md#op-0128caab4c4f) | 字典项_2 | 字典项:分页获取字典数据项 |
| POST | [`/api/v1/mobile_fuxin/dict/data/save`](domains/tag-60df14df.md#op-f3aa0646c936) | 字典项_3 | 字典项:保存字典项 |
| GET | [`/api/v1/mobile_fuxin/dict/data/type/{categoryCode}`](domains/tag-60df14df.md#op-7e2a6c86b5de) | 字典项_1 | 字典项:通过字典分类Code获取数据 |

## 字典数据分类信息（12）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/dict/category/delete/{ids}`](domains/tag-71bd3e83.md#op-3ba4dcc1de60) | deleteUsingPOST_10 | 删除字典数据分类 |
| GET | [`/api/v1/dict/category/get/{id}`](domains/tag-71bd3e83.md#op-1f794e64cc82) | getByIdUsingGET_10 | 获取单个信息 |
| GET | [`/api/v1/dict/category/getByCode/{categoryCode}`](domains/tag-71bd3e83.md#op-2ff502fa0877) | getByCategoryCodeUsingGET | 获取单个信息 |
| POST | [`/api/v1/dict/category/list`](domains/tag-71bd3e83.md#op-3b6368964d32) | pageListUsingPOST_12 | 分页获取字典数据分类 |
| POST | [`/api/v1/dict/category/listAll`](domains/tag-71bd3e83.md#op-17cfbe5c688b) | listAllUsingPOST_4 | 分页获取字典数据分类 |
| POST | [`/api/v1/dict/category/save`](domains/tag-71bd3e83.md#op-3a49375ae295) | saveUsingPOST_11 | 保存字典数据分类 |
| POST | [`/api/v1/mobile_fuxin/dict/category/delete/{ids}`](domains/tag-71bd3e83.md#op-7cebc4042ad1) | 字典分类 | 字典分类:删除字典数据分类 |
| GET | [`/api/v1/mobile_fuxin/dict/category/get/{id}`](domains/tag-71bd3e83.md#op-56a948139d37) | 获取单个信息_1 | 获取单个信息:获取单个信息 |
| GET | [`/api/v1/mobile_fuxin/dict/category/getByCode/{categoryCode}`](domains/tag-71bd3e83.md#op-5c6a5fe70c96) | 获取单个信息 | 获取单个信息:获取单个信息 |
| POST | [`/api/v1/mobile_fuxin/dict/category/list`](domains/tag-71bd3e83.md#op-163f61ffa355) | 字典分类_2 | 字典分类:分页获取字典数据分类 |
| POST | [`/api/v1/mobile_fuxin/dict/category/listAll`](domains/tag-71bd3e83.md#op-1c148dfe345a) | 字典分类_1 | 字典分类:分页获取字典数据分类 |
| POST | [`/api/v1/mobile_fuxin/dict/category/save`](domains/tag-71bd3e83.md#op-0652c1762403) | 字典分类_3 | 字典分类:保存字典数据分类 |

## 定制化单点登录（4）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/ssoCustom/getApiToken`](domains/tag-7c01ab02.md#op-e9b8bbf8ce35) | getApiTokenUsingPOST | 获取第三方token |
| POST | [`/api/v1/ssoCustom/registerKingsoft`](domains/tag-7c01ab02.md#op-c3ae3801fd2d) | registerKingsoftUsingPOST | 创建第三方用户 |
| POST | [`/api/v1/ssoCustom/ssoLoginFanweiOA`](domains/tag-7c01ab02.md#op-f454584e0c24) | ssoLoginFanweiOAUsingPOST | 泛微OA 标识为手机号 |
| POST | [`/api/v1/ssoCustom/ssoLoginThird`](domains/tag-7c01ab02.md#op-61d8b8704c8b) | ssoLoginThirdUsingPOST | 第三方单点登录回调 |

## 对外接口-合理用药接口（1）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| GET | [`/api/v1/openapi/usemed/getMedInstruct/{medHisCode}`](domains/tag-5d3415b7.md#op-accd514e1397) | getMedInstructUsingGET | 获取药品说明书 |

## 屏幕信息（11）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/screen/arrangeData/{ids}/{categoryId}`](domains/tag-93e82876.md#op-62ce451eb5dd) | arrangeDataUsingPOST | 批量归档 |
| POST | [`/api/v1/screen/delete/{ids}`](domains/tag-93e82876.md#op-b1869c438541) | deleteUsingPOST_23 | 删除 |
| GET | [`/api/v1/screen/export/{ids}`](domains/tag-93e82876.md#op-7eaa7a4778a5) | exportUsingGET | 导出 |
| GET | [`/api/v1/screen/get/{id}`](domains/tag-93e82876.md#op-fc00ae13119f) | getByIdUsingGET_18 | 获取单个信息 |
| POST | [`/api/v1/screen/import`](domains/tag-93e82876.md#op-c55368d58ed9) | importScreenUsingPOST_1 | 导入 |
| POST | [`/api/v1/screen/list`](domains/tag-93e82876.md#op-9ec6b6778825) | pageListUsingPOST_23 | 分页查询 |
| POST | [`/api/v1/screen/listAll`](domains/tag-93e82876.md#op-2c7addfe517c) | listAllUsingPOST_9 | 查所有数据 |
| POST | [`/api/v1/screen/save`](domains/tag-93e82876.md#op-982eaab9f2c5) | saveUsingPOST_24 | 保存 |
| POST | [`/api/v1/screen/saveAllInfo`](domains/tag-93e82876.md#op-55b19eeb6057) | saveAllInfoUsingPOST | 保存 |
| POST | [`/api/v1/screen/setMobileHome/{screenId}/{type}`](domains/tag-93e82876.md#op-549d0dee44dc) | setMobileHomeUsingPOST | 设置画布为移动端首屏 |
| POST | [`/api/v1/screen/setPublic/{screenId}/{type}`](domains/tag-93e82876.md#op-e9f6c7ca9254) | setPublicUsingPOST | 设置画布为公开状态 |

## 屏幕分类（5）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/screenCategory/delete/{ids}`](domains/tag-2ab012ef.md#op-2a8f047195a9) | deleteUsingPOST_22 | 删除 |
| POST | [`/api/v1/screenCategory/get/{id}`](domains/tag-2ab012ef.md#op-6f21c5c76a94) | getByIdUsingPOST_4 | 获取单个信息 |
| POST | [`/api/v1/screenCategory/list`](domains/tag-2ab012ef.md#op-684b41bf7903) | pageListUsingPOST_22 | 分页查询 |
| POST | [`/api/v1/screenCategory/listAll`](domains/tag-2ab012ef.md#op-4580b2c11f2e) | listAllUsingPOST_8 | 查所有数据 |
| POST | [`/api/v1/screenCategory/save`](domains/tag-2ab012ef.md#op-324e4736dffc) | saveUsingPOST_23 | 保存 |

## 屏幕过滤器信息（6）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/screenFilter/delete/{ids}`](domains/tag-e6f59ac6.md#op-d9b1e71634f5) | deleteUsingPOST_24 | 删除 |
| POST | [`/api/v1/screenFilter/get/{id}`](domains/tag-e6f59ac6.md#op-431e06c9ab01) | getByIdUsingPOST_5 | 获取单个信息 |
| POST | [`/api/v1/screenFilter/list`](domains/tag-e6f59ac6.md#op-ebaa141a99cb) | pageListUsingPOST_24 | 分页查询 |
| POST | [`/api/v1/screenFilter/listAll`](domains/tag-e6f59ac6.md#op-7e8c18c50a9f) | listAllUsingPOST_10 | 查所有数据 |
| POST | [`/api/v1/screenFilter/listAllByScreen`](domains/tag-e6f59ac6.md#op-ffe5b9bed051) | listAllByScreenUsingPOST | 查通用的和这个屏特有的 |
| POST | [`/api/v1/screenFilter/save`](domains/tag-e6f59ac6.md#op-613a16786947) | saveUsingPOST_25 | 保存 |

## 工具（2）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/dataView/tools/calParam`](domains/tag-a72ef18d.md#op-7c48c8a76694) | calParamUsingPOST | 获取计算接口转参 |
| POST | [`/api/v1/dataView/tools/paraCalParam`](domains/tag-a72ef18d.md#op-5763d5bcf610) | paraCalParamUsingPOST | 获取并行计算接口转参 |

## 工具服务后台日志（1）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/backlog/download`](domains/tag-8eb077af.md#op-7b911ab892d9) | downloadUsingPOST | 日志文件下载 |

## 差距分析配置（1）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| GET | [`/api/v1/dvAnalysisGapConfig/get/{indicatorId}`](domains/tag-88070c32.md#op-dbd5b0797fc9) | getByIndicatorIdUsingGET | 获取单个信息 |

## 报表信息（28）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| GET | [`/api/v1/mobile_fuxin/report/checkMobileConnectStatus/{reportId}`](domains/tag-def39632.md#op-e40d048b7a93) | 获取手机端控屏连接状态_1 | 获取手机端控屏连接状态:获取手机端控屏连接状态 |
| POST | [`/api/v1/mobile_fuxin/report/delete/{ids}`](domains/tag-def39632.md#op-053947dab6e3) | 报表信息_3 | 报表信息:删除 |
| GET | [`/api/v1/mobile_fuxin/report/dvPageConfig/children/{id}`](domains/tag-def39632.md#op-6050fb0bef0f) | getPageConfigChildrenUsingGET | 查询页面配置的子节点树 |
| GET | [`/api/v1/mobile_fuxin/report/dvPageConfig/get/{id}`](domains/tag-def39632.md#op-fa293c1828c2) | getPageConfigUsingGET | 配置详情 |
| POST | [`/api/v1/mobile_fuxin/report/export/{ids}`](domains/tag-def39632.md#op-17662f3a7f25) | 报表信息_4 | 报表信息:导出 |
| GET | [`/api/v1/mobile_fuxin/report/get/{id}`](domains/tag-def39632.md#op-a19bc3e2627e) | 获取单个信息_3 | 获取单个信息:获取单个信息 |
| POST | [`/api/v1/mobile_fuxin/report/import`](domains/tag-def39632.md#op-ae2be11e0f84) | 报表信息_11 | 报表信息:导入 |
| GET | [`/api/v1/mobile_fuxin/report/largescreen/get/{id}`](domains/tag-def39632.md#op-6ac6ff2f9821) | 获取单largescreen个大屏信息 | 获取单largescreen个大屏信息:获取单个大屏信息 |
| POST | [`/api/v1/mobile_fuxin/report/list`](domains/tag-def39632.md#op-59215f6b7299) | 报表信息_7 | 报表信息:分页查询 |
| POST | [`/api/v1/mobile_fuxin/report/listReportConfig`](domains/tag-def39632.md#op-223b2bdc819b) | listReportConfigUsingPOST_1 | 批量获取报表配置 |
| POST | [`/api/v1/mobile_fuxin/report/listTableTree`](domains/tag-def39632.md#op-ef3dd7abd828) | 报表信息_5 | 报表信息:树形结构list,该接口如果parentId为空就为首层数据 |
| POST | [`/api/v1/mobile_fuxin/report/listTree`](domains/tag-def39632.md#op-ce00004393f4) | 报表信息_6 | 报表信息:第二种树结构 这种树结构和elemnetui中的tree数据结构一致 |
| POST | [`/api/v1/mobile_fuxin/report/save`](domains/tag-def39632.md#op-41af2222726b) | 报表信息_8 | 报表信息:保存 |
| POST | [`/api/v1/mobile_fuxin/report/setIndicatorTemplate/{reportId}/{no}`](domains/tag-def39632.md#op-97da5d4c50de) | 报表信息_9 | 报表信息:设置报表为指标详情模版 |
| POST | [`/api/v1/mobile_fuxin/report/setMobileHome/{reportId}/{type}`](domains/tag-def39632.md#op-14059e1c2a34) | 报表信息_10 | 报表信息:设置报表为移动端首屏 |
| GET | [`/api/v1/report/checkMobileConnectStatus/{reportId}`](domains/tag-def39632.md#op-cf86683f4e02) | 获取手机端控屏连接状态 | 获取手机端控屏连接状态:获取手机端控屏连接状态 |
| POST | [`/api/v1/report/delete/{ids}`](domains/tag-def39632.md#op-c6a35c8190b3) | deleteUsingPOST_21 | 删除 |
| POST | [`/api/v1/report/export/{ids}`](domains/tag-def39632.md#op-8f8333815502) | exportUsingPOST_3 | 导出 |
| GET | [`/api/v1/report/get/{id}`](domains/tag-def39632.md#op-0d7c6a7f03e4) | getByIdUsingGET_17 | 获取单个信息 |
| POST | [`/api/v1/report/import`](domains/tag-def39632.md#op-a25ad22a2478) | 报表信息_2 | 报表信息:导入 |
| GET | [`/api/v1/report/largescreen/get/{id}`](domains/tag-def39632.md#op-3932b621372c) | getLargeScreenByIdUsingGET | 获取单个大屏信息 |
| POST | [`/api/v1/report/list`](domains/tag-def39632.md#op-09d9c53dc9ef) | pageListUsingPOST_21 | 分页查询 |
| POST | [`/api/v1/report/listReportConfig`](domains/tag-def39632.md#op-787b278345e3) | listReportConfigUsingPOST | 批量获取报表配置 |
| POST | [`/api/v1/report/listTableTree`](domains/tag-def39632.md#op-d31954c60dc7) | listTableTreeUsingPOST_1 | 树形结构list,该接口如果parentId为空就为首层数据 |
| POST | [`/api/v1/report/listTree`](domains/tag-def39632.md#op-07ab1ead1a48) | listTreeUsingPOST_1 | 第二种树结构 这种树结构和elemnetui中的tree数据结构一致 |
| POST | [`/api/v1/report/save`](domains/tag-def39632.md#op-3b7b2d5dfd8c) | saveUsingPOST_22 | 保存 |
| POST | [`/api/v1/report/setIndicatorTemplate/{reportId}/{no}`](domains/tag-def39632.md#op-3df20523e97a) | 报表信息 | 报表信息:设置报表为指标详情模版 |
| POST | [`/api/v1/report/setMobileHome/{reportId}/{type}`](domains/tag-def39632.md#op-29e125a842a4) | 报表信息_1 | 报表信息:设置报表为移动端首屏 |

## 指标口径表映射管理-冻结数据（2）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/frozen/caliberTableMapping/parseFromScreen`](domains/tag-78c94691.md#op-e62ff7aa44da) | parseFromScreenUsingPOST | 从画布解析映射 |
| POST | [`/api/v1/frozen/caliberTableMapping/screenCaliberCodes`](domains/tag-78c94691.md#op-88d24a35bfde) | screenCaliberCodesUsingPOST | 查询画布关联的口径编码 |

## 指标总览（8）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/overview/downloadFile`](domains/tag-3841187c.md#op-fcac7aaf7ad3) | downloadFileUsingPOST | 下载导出文件 |
| POST | [`/api/v1/overview/fullExportIndicatorOverviewData`](domains/tag-3841187c.md#op-f8c479e6e715) | fullExportIndicatorOverviewDataUsingPOST | 总览全量导出 |
| POST | [`/api/v1/overview/getIndicatorOverviewDataByParentCode`](domains/tag-3841187c.md#op-4f0a350a3398) | getIndicatorOverviewDataByParentCodeUsingPOST | 获取指标总览节点指标数据 |
| POST | [`/api/v1/overview/getIndicatorOverviewReportDataByParentCode`](domains/tag-3841187c.md#op-1d046cd8bfef) | getIndicatorOverviewReportDataByParentCodeUsingPOST | 获取指标总览节点指标上报数据 |
| GET | [`/api/v1/overview/getMenuIndicatorConfig/{menuCode}/{themeType}`](domains/tag-3841187c.md#op-cfde833e8dbe) | getMenuIndicatorConfigUsingGET | 获取菜单下指标信息 |
| GET | [`/api/v1/overview/getOverViewConfigTree/{themeType}`](domains/tag-3841187c.md#op-ac54c13e7e5a) | getOverViewConfigTreeUsingGET | 获取指标总览配置信息 |
| POST | [`/api/v1/overview/getOverviewExportLog`](domains/tag-3841187c.md#op-a8745eb54fa2) | dv_41 | dv:获取导出记录 |
| GET | [`/api/v1/overview/getPlatMenuConfigTree/{menuCode}/{themeType}/{isSaveCurrentNode}`](domains/tag-3841187c.md#op-941a04860f43) | getPlatMenuConfigTreeUsingGET | 获取权限平台菜单信息 |

## 指标总览-工具（2）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/overview/tools/indicator/{caliberCodeList}`](domains/tag-c5078d69.md#op-94ec4f688809) | indicatorUsingPOST | 指定指标 |
| POST | [`/api/v1/overview/tools/node`](domains/tag-c5078d69.md#op-7f0e41fd2f69) | nodeUsingPOST | 某个节点 |

## 指标总览归档（7）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/overviewArchive/create`](domains/tag-357ac19e.md#op-39f9f924aac0) | createUsingPOST | 创建归档 |
| POST | [`/api/v1/overviewArchive/delete/{id}`](domains/tag-357ac19e.md#op-dd3e906ff0f7) | deleteUsingPOST_29 | 删除归档 |
| GET | [`/api/v1/overviewArchive/export/{id}`](domains/tag-357ac19e.md#op-3a07ef249aa8) | exportDetailUsingGET | 导出归档详情 |
| POST | [`/api/v1/overviewArchive/getNodesByParentCode`](domains/tag-357ac19e.md#op-6cc6187fcb54) | getNodesByParentCodeUsingPOST | 获取归档节点 |
| POST | [`/api/v1/overviewArchive/list`](domains/tag-357ac19e.md#op-5c7f1e09dcaa) | listUsingPOST_4 | 归档列表 |
| GET | [`/api/v1/overviewArchive/{id}`](domains/tag-357ac19e.md#op-5f192e9063ff) | detailUsingGET_2 | 归档详情 |
| POST | [`/api/v1/overviewArchive/{id}`](domains/tag-357ac19e.md#op-4fe56cd7312a) | updateUsingPOST_1 | 更新归档 |

## 指标服务层转发接口（4）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| GET | [`/api/v1/appIndicator/**`](domains/tag-bf82344b.md#op-f0b8335cc29c) | forwardGetUsingGET | forwardGet |
| POST | [`/api/v1/appIndicator/**`](domains/tag-bf82344b.md#op-95ec128cadf4) | forwardPostUsingPOST | forwardPost |
| POST | [`/api/v1/appIndicator/**/import`](domains/tag-bf82344b.md#op-ff86c743716f) | uploadResourceZipUsingPOST | 上传文件 |
| POST | [`/api/v1/appIndicator/**/upload`](domains/tag-bf82344b.md#op-8346c887e16a) | uploadResourceZipUsingPOST_1 | 上传文件 |

## 指标相关（9）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| GET | [`/api/v1/appIndicator/getIndicatorReference/{indicatorId}`](domains/tag-90f73237.md#op-5e05aae462ee) | indicatorReferenceUsingGET | 指标引用 |
| GET | [`/api/v1/appIndicator/getIndicatorReference2/{indicatorId}`](domains/tag-90f73237.md#op-d0a7cf0ad7a7) | indicatorReference2UsingGET | 指标引用2 |
| POST | [`/api/v1/appIndicator/getVersionFilePackage`](domains/tag-90f73237.md#op-b5e96c5eef8f) | getVersionFilePackageUsingPOST | 版本发布文件打包 |
| POST | [`/api/v1/appIndicator/getVersionPackageRelation`](domains/tag-90f73237.md#op-e7a111e4e82f) | getVersionPackageRelationUsingPOST | 版本发布关联信息 |
| POST | [`/api/v1/appIndicator/releaseUpgrade/getScreenDiffInfos`](domains/tag-90f73237.md#op-9048c47fae50) | getScreenDiffInfosUsingPOST | 获取画布差异信息 |
| POST | [`/api/v1/appIndicator/releaseUpgrade/getScreenInfos`](domains/tag-90f73237.md#op-c39d3235cf36) | getScreenInfosUsingPOST | 获取画布信息 |
| POST | [`/api/v1/appIndicator/releaseUpgrade/updateScreenInfo`](domains/tag-90f73237.md#op-4135e94d5002) | updateScreenInfoUsingPOST | 更新画布数据信息 |
| POST | [`/api/v1/appIndicator/releaseUpgrade/uploadStaticFile`](domains/tag-90f73237.md#op-661bffb73ef7) | uploadStaticFileUsingPOST | 上传静态资源 |
| POST | [`/api/v1/appIndicator/versionPackageDownload`](domains/tag-90f73237.md#op-27dabc623873) | versionPackageDownloadUsingPOST | 版本发布打包下载 |

## 指标计算（19）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/indicator/caliber/getIndicatorCaliberDefinition`](domains/tag-af72a787.md#op-bc19f9bbab63) | getIndicatorCaliberDefinitionUsingPOST | 指标定义 |
| POST | [`/api/v1/indicator/downLoadIndicatorOverviewData`](domains/tag-af72a787.md#op-a582f08edd8c) | downLoadIndicatorOverviewDataUsingPOST | 下载指标总览数据表格数据 |
| GET | [`/api/v1/indicator/downloadIndicatorOverview`](domains/tag-af72a787.md#op-664823580fb3) | downloadIndicatorOverviewUsingGET | 下载指标总览表格 |
| POST | [`/api/v1/indicator/exportData`](domains/tag-af72a787.md#op-9497cd85a776) | exportDataUsingPOST_3 | 指标数据导出 |
| POST | [`/api/v1/indicator/exportOriginData`](domains/tag-af72a787.md#op-555026d5463b) | exportDataUsingPOST_2 | 指标原始数据导出 |
| POST | [`/api/v1/indicator/exportRsData`](domains/tag-af72a787.md#op-0d8800a0aceb) | exportRsDataUsingPOST | 下钻数据导出 |
| GET | [`/api/v1/indicator/fillIndicatorOverview`](domains/tag-af72a787.md#op-807c34c61a3a) | fillIndicatorOverviewUsingGET | 指标总览表格填充指标编码名称 |
| GET | [`/api/v1/indicator/generateIndicatorOverview`](domains/tag-af72a787.md#op-7888e12baf09) | generateIndicatorOverviewUsingGET | 生成指标总览表格 |
| POST | [`/api/v1/indicator/getAllIndicators`](domains/tag-af72a787.md#op-8596dce6803a) | getAllIndicatorsUsingPOST_1 | 查询所有指标 |
| POST | [`/api/v1/indicator/getData`](domains/tag-af72a787.md#op-4d645c5e91fb) | getDataUsingPOST_1 | 指标计算 |
| POST | [`/api/v1/indicator/getDataDetail`](domains/tag-af72a787.md#op-c33784d541da) | getDataDetailUsingPOST_1 | 主题下钻 |
| POST | [`/api/v1/indicator/getDataSql`](domains/tag-af72a787.md#op-f94d32bdff71) | getDataSqlUsingPOST | 指标计算获取SQL信息 |
| GET | [`/api/v1/indicator/getDimModelColumnList/{id}`](domains/tag-af72a787.md#op-ac3815b0badf) | getDimModelColumnListUsingGET | 获取维度模型列信息 |
| GET | [`/api/v1/indicator/getIndicatorGatherDetail`](domains/tag-af72a787.md#op-4543275ec94f) | getIndicatorGatherDetailUsingGET_1 | 主题指标详情 |
| GET | [`/api/v1/indicator/getIndicatorGatherList`](domains/tag-af72a787.md#op-80d00df1df0c) | getIndicatorGatherListUsingGET_1 | 主题指标详情列表 |
| GET | [`/api/v1/indicator/getIndicatorOverview`](domains/tag-af72a787.md#op-fb5e16b6716b) | getIndicatorOverviewUsingGET | 获取指标总览表格 |
| POST | [`/api/v1/indicator/getIndicatorOverviewData`](domains/tag-af72a787.md#op-dc9e3de4c622) | getIndicatorOverviewDataUsingPOST | 获取指标总览数据 |
| POST | [`/api/v1/indicator/pagelist`](domains/tag-af72a787.md#op-b565264ae1cb) | pageListUsingPOST_27 | 分页查询 |
| POST | [`/api/v1/indicator/pagelistByTheme`](domains/tag-af72a787.md#op-2f6ff9bc69b2) | pagelistByThemeUsingPOST | 分页查询 |

## 操作日志（27）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/operlog/add`](domains/tag-f4bc877c.md#op-4ebc5ea2b95f) | addUsingPOST_3 | 新增日志 |
| POST | [`/api/v1/operlog/add/redHouseLog`](domains/tag-f4bc877c.md#op-9857d4cb8626) | redHouseLogUsingPOST_1 | 红房子日志 |
| GET | [`/api/v1/operlog/checkConfidential/{id}`](domains/tag-f4bc877c.md#op-da7097b9152c) | checkConfidentialUsingGET | 密评校验 |
| POST | [`/api/v1/operlog/clean`](domains/tag-f4bc877c.md#op-b006cc7504fb) | cleanUsingPOST | clean |
| POST | [`/api/v1/operlog/delete/{ids}`](domains/tag-f4bc877c.md#op-f1663733c4e2) | deleteUsingPOST_32 | 删除 |
| POST | [`/api/v1/operlog/downLoadLoginLog`](domains/tag-f4bc877c.md#op-2a0f30c37c75) | downLoadLoginLogUsingPOST | 用户登录频次导出 |
| POST | [`/api/v1/operlog/downLoadMenuCount`](domains/tag-f4bc877c.md#op-884d52a7d8b8) | downLoadMenuCountUsingPOST | 菜单使用统计下载(按用户菜单维度) |
| POST | [`/api/v1/operlog/downLoadMenuDetail`](domains/tag-f4bc877c.md#op-dc9333d63ba9) | downLoadMenuDetailUsingPOST | 菜单明细日志导出 |
| POST | [`/api/v1/operlog/downLoadMenuSummary`](domains/tag-f4bc877c.md#op-8d1cae9cb2f9) | downLoadMenuSummaryUsingPOST | 菜单使用统计下载(汇总维度) |
| GET | [`/api/v1/operlog/get/{id}`](domains/tag-f4bc877c.md#op-917456c86810) | getByIdUsingGET_22 | 获取单个信息 |
| POST | [`/api/v1/operlog/indicatorDimlogGroupByIndicatorDim`](domains/tag-f4bc877c.md#op-2a36827f808b) | indicatorDimlogGroupByIndicatorDimUsingPOST | 维度分析日志 |
| POST | [`/api/v1/operlog/indicatorDrilllogGroupByBusinessType`](domains/tag-f4bc877c.md#op-15e8c0de659c) | indicatorDrilllogGroupByBusinessTypeUsingPOST | 指标下钻方式分析 |
| POST | [`/api/v1/operlog/indicatorlogGroupByIndicatorId`](domains/tag-f4bc877c.md#op-673303458a24) | indicatorlogGroupByIndicatorIdUsingPOST | 指标统计分析 |
| POST | [`/api/v1/operlog/list`](domains/tag-f4bc877c.md#op-7fb0df07eedf) | pageListUsingPOST_32 | 分页查询 |
| POST | [`/api/v1/operlog/loginLog`](domains/tag-f4bc877c.md#op-9d73c91bec94) | loginLogUsingPOST | 登录日志根据人员分组统计 |
| POST | [`/api/v1/operlog/loginlogTrendByOperTime`](domains/tag-f4bc877c.md#op-346f66e32854) | loginlogTrendByOperTimeUsingPOST | 登录趋势 |
| POST | [`/api/v1/operlog/menuUseRange`](domains/tag-f4bc877c.md#op-91330592ebc2) | menuUseRangeUsingPOST | 菜单使用排名 |
| POST | [`/api/v1/operlog/menuUseRangeByOperName`](domains/tag-f4bc877c.md#op-13d8630acfd9) | menuUseRangeByOperNameUsingPOST | 最常查看报表by用户名 |
| POST | [`/api/v1/operlog/menuUseRangeByUser`](domains/tag-f4bc877c.md#op-1752aa82546c) | menuUseRangeByUserUsingPOST | 菜单使用排名根据用户 |
| POST | [`/api/v1/operlog/menuUseRangeDetail`](domains/tag-f4bc877c.md#op-395d78e2c276) | menuUseRangeDetailUsingPOST | 根据菜单查询菜单详情 |
| POST | [`/api/v1/operlog/menuUseRangeDetailBySearch`](domains/tag-f4bc877c.md#op-fef0e109d4b7) | menuUseRangeDetailBySearchUsingPOST | 菜单使用明细 |
| POST | [`/api/v1/operlog/menulogGroupByUserAndMenu`](domains/tag-f4bc877c.md#op-03532e3b8fa4) | menulogGroupByUserAndMenuUsingPOST | 根据用户菜单分组分析 |
| GET | [`/api/v1/operlog/mobileCheckConfidential/{id}`](domains/tag-f4bc877c.md#op-7cb796b0453f) | mobileCheckConfidentialUsingGET | 移动端密评校验 |
| GET | [`/api/v1/operlog/mobileQueryLoginNumByUser`](domains/tag-f4bc877c.md#op-d1ad08b59b04) | findLoginLogGroupByUserNameUsingGET_1 | 按用户维度查询登录日志 |
| GET | [`/api/v1/operlog/mobileQueryUserLoginDetailLog`](domains/tag-f4bc877c.md#op-9c54b5c18d36) | findUserLoginDetailLogUsingGET_1 | 按用户查询登录日志明细 |
| POST | [`/api/v1/operlog/recentMenu`](domains/tag-f4bc877c.md#op-30e2780a4dad) | recentMenuUsingPOST | 最近访问 |
| GET | [`/api/v1/operlog/signatureEnabled`](domains/tag-f4bc877c.md#op-fe16e8ae2d53) | signatureEnabledUsingGET | 查询签名是否启用 |

## 数据库密码加解密工具（2）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/tools/decrypt`](domains/tag-3b3b02d2.md#op-8bb76c53caa2) | RSA | RSA:解密 |
| POST | [`/api/v1/tools/encrypt`](domains/tag-3b3b02d2.md#op-55dddc7f975f) | RSA_1 | RSA:加密 |

## 数据模型（37）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/dvDataModel/cal`](domains/tag-0b612125.md#op-d3d040b83eb0) | 数据模型 | 数据模型:计算 |
| POST | [`/api/v1/dvDataModel/dataCheckCal`](domains/tag-0b612125.md#op-bf92d4ca39a9) | dataCheckCalUsingPOST | 数据校验计算 |
| POST | [`/api/v1/dvDataModel/delete/{ids}`](domains/tag-0b612125.md#op-9c3f2a879dd3) | deleteUsingPOST_5 | 删除 |
| POST | [`/api/v1/dvDataModel/export/{id}`](domains/tag-0b612125.md#op-451b9d49a671) | exportUsingPOST | 导出 |
| GET | [`/api/v1/dvDataModel/exportBatch`](domains/tag-0b612125.md#op-a161c8d3bf6c) | exportBatchUsingGET | 批量导出 |
| GET | [`/api/v1/dvDataModel/get/{id}`](domains/tag-0b612125.md#op-9a6b25941b95) | getByIdUsingGET_5 | 获取单个信息 |
| GET | [`/api/v1/dvDataModel/getCheckLog`](domains/tag-0b612125.md#op-3fe5af9cd5ae) | getCheckLogUsingGET | 获取hdw校验记录 |
| GET | [`/api/v1/dvDataModel/getCheckLogDetailByLogId`](domains/tag-0b612125.md#op-4fc132ca8e43) | getCheckLogDetailByLogIdUsingGET | 获取hdw校验日志明细 |
| GET | [`/api/v1/dvDataModel/getIndicatorByCheckResultByLogId`](domains/tag-0b612125.md#op-a4fd7ac039e5) | getIndicatorByCheckResultByLogIdUsingGET | 获取hdw校验失败影响的指标 |
| GET | [`/api/v1/dvDataModel/getSqlModelDefinition`](domains/tag-0b612125.md#op-58813370e1ea) | getSqlModelDefinitionUsingGET | 获取sql模型配置定义信息 |
| POST | [`/api/v1/dvDataModel/import`](domains/tag-0b612125.md#op-48ddb2298e7d) | uploadResourceZipUsingPOST_3 | 导入 |
| POST | [`/api/v1/dvDataModel/list`](domains/tag-0b612125.md#op-96b123678f40) | pageListUsingPOST_7 | 分页查询 |
| POST | [`/api/v1/dvDataModel/multiFieldCal`](domains/tag-0b612125.md#op-c47d3b88bb59) | multiFieldCalUsingPOST | 多字段模型计算 |
| POST | [`/api/v1/dvDataModel/paraCal`](domains/tag-0b612125.md#op-2f75d6fe7d04) | paraCalUsingPOST | 并行分组计算 |
| POST | [`/api/v1/dvDataModel/queryModelListByCateId/{cateID}`](domains/tag-0b612125.md#op-0ff722554903) | queryModelListByCateIdUsingPOST | 模型列表查询 |
| POST | [`/api/v1/dvDataModel/save`](domains/tag-0b612125.md#op-926da6b1a633) | saveUsingPOST_6 | 保存 |
| POST | [`/api/v1/dvDataModel/syncSqlFields`](domains/tag-0b612125.md#op-198b3590906a) | syncSqlFieldsUsingPOST | 同步SQL字段元数据 |
| POST | [`/api/v1/dvDataModel/testModel`](domains/tag-0b612125.md#op-0bff58d6ec1f) | testModelUsingPOST | 测试 |
| POST | [`/api/v1/dvDataModelCategory/delete/{ids}`](domains/tag-0b612125.md#op-5e6e7038e9b6) | deleteUsingPOST_4 | 删除 |
| GET | [`/api/v1/dvDataModelCategory/get/{id}`](domains/tag-0b612125.md#op-8a3ed290b6c6) | getByIdUsingGET_4 | 获取单个信息 |
| POST | [`/api/v1/dvDataModelCategory/list`](domains/tag-0b612125.md#op-7ff69b850d7b) | pageListUsingPOST_6 | 分页查询 |
| POST | [`/api/v1/dvDataModelCategory/save`](domains/tag-0b612125.md#op-14e31360ce6f) | saveUsingPOST_5 | 保存 |
| POST | [`/api/v1/dvDataModelSqlConfig/delete/{ids}`](domains/tag-0b612125.md#op-cab5b5cd1da0) | deleteUsingPOST_6 | 删除 |
| GET | [`/api/v1/dvDataModelSqlConfig/get/{id}`](domains/tag-0b612125.md#op-89f668327274) | getByIdUsingGET_6 | 获取单个信息 |
| POST | [`/api/v1/dvDataModelSqlConfig/list`](domains/tag-0b612125.md#op-aac8203fb6ec) | pageListUsingPOST_8 | 分页查询 |
| POST | [`/api/v1/dvDataModelSqlConfig/save`](domains/tag-0b612125.md#op-7793cf989594) | saveUsingPOST_7 | 保存 |
| POST | [`/api/v1/mobile_fuxin/dvDataModel/cal`](domains/tag-0b612125.md#op-09a3f7d3cb34) | 数据模型_9 | 数据模型:计算 |
| POST | [`/api/v1/mobile_fuxin/dvDataModel/delete/{ids}`](domains/tag-0b612125.md#op-0848f91589b8) | 数据模型_1 | 数据模型:删除 |
| POST | [`/api/v1/mobile_fuxin/dvDataModel/export/{id}`](domains/tag-0b612125.md#op-a2c8e4bdb789) | 数据模型导出 | 数据模型导出:导出 |
| GET | [`/api/v1/mobile_fuxin/dvDataModel/get/{id}`](domains/tag-0b612125.md#op-724091548626) | 数据模型_2 | 数据模型:获取单个信息 |
| POST | [`/api/v1/mobile_fuxin/dvDataModel/import`](domains/tag-0b612125.md#op-ad22e64951e2) | 数据模型导入 | 数据模型导入:导入 |
| POST | [`/api/v1/mobile_fuxin/dvDataModel/list`](domains/tag-0b612125.md#op-f784c719d677) | 数据模型_4 | 数据模型:分页查询 |
| POST | [`/api/v1/mobile_fuxin/dvDataModel/multiFieldCal`](domains/tag-0b612125.md#op-fd1c853c95f4) | 数据模型_3 | 数据模型:多字段模型计算 |
| POST | [`/api/v1/mobile_fuxin/dvDataModel/paraCal`](domains/tag-0b612125.md#op-309f0ee31a00) | 数据模型_5 | 数据模型:并行分组计算 |
| POST | [`/api/v1/mobile_fuxin/dvDataModel/queryModelListByCateId/{cateID}`](domains/tag-0b612125.md#op-182a74f36e5b) | 数据模型_6 | 数据模型:模型列表查询 |
| POST | [`/api/v1/mobile_fuxin/dvDataModel/save`](domains/tag-0b612125.md#op-6498a100977d) | 数据模型_7 | 数据模型:保存 |
| POST | [`/api/v1/mobile_fuxin/dvDataModel/testModel`](domains/tag-0b612125.md#op-41a096d59f01) | 数据模型_8 | 数据模型:测试 |

## 数据源（7）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/dvDataSource/delete/{ids}`](domains/tag-a3ccf702.md#op-034aade9a3fe) | deleteUsingPOST_7 | 删除 |
| POST | [`/api/v1/dvDataSource/executeQuery`](domains/tag-a3ccf702.md#op-32ece2e53122) | executeQueryUsingPOST | 执行数据源SQL查询 |
| GET | [`/api/v1/dvDataSource/get/{id}`](domains/tag-a3ccf702.md#op-dfd7b9689608) | getByIdUsingGET_7 | 获取单个信息 |
| POST | [`/api/v1/dvDataSource/list`](domains/tag-a3ccf702.md#op-a2d2adedd50b) | pageListUsingPOST_9 | 分页查询 |
| POST | [`/api/v1/dvDataSource/listAll`](domains/tag-a3ccf702.md#op-1239c7666db1) | listAllUsingPOST_2 | 数据源列表 |
| POST | [`/api/v1/dvDataSource/save`](domains/tag-a3ccf702.md#op-fb2ef2fe2431) | saveUsingPOST_8 | 保存 |
| POST | [`/api/v1/dvDataSource/testConnection`](domains/tag-a3ccf702.md#op-bd07438b32bc) | testConnectionUsingPOST | 数据源连接测试 |

## 文件管理（12）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/fileManage/createFolder`](domains/tag-3f2244c9.md#op-e2b918d24816) | createFolderUsingPOST | 创建文件夹 |
| POST | [`/api/v1/fileManage/delete/{ids}`](domains/tag-3f2244c9.md#op-483d701a7b08) | deleteUsingPOST_30 | 删除 |
| POST | [`/api/v1/fileManage/deleteByPath`](domains/tag-3f2244c9.md#op-9615f5132025) | deleteByPathUsingPOST | 删除 |
| POST | [`/api/v1/fileManage/downloadZip`](domains/tag-3f2244c9.md#op-34d93a0af5f7) | downloadZipUsingPOST | 文件zip方式下载 |
| POST | [`/api/v1/fileManage/fileCopy`](domains/tag-3f2244c9.md#op-0ee834386237) | fileCopyUsingPOST | 文件复制到另外一个地方 |
| POST | [`/api/v1/fileManage/listByCategory`](domains/tag-3f2244c9.md#op-fad4aeb97d7c) | listByCategoryUsingPOST | 列出文件通过分类 |
| POST | [`/api/v1/fileManage/listFileByPath`](domains/tag-3f2244c9.md#op-a14f3c474dea) | listFileByPathUsingPOST | 文件列表通过路径 |
| POST | [`/api/v1/fileManage/reNameFolderOrFile`](domains/tag-3f2244c9.md#op-9abda56c1f3f) | reNameFolderOrFileUsingPOST | 重命名文件夹或者文件 |
| POST | [`/api/v1/fileManage/save`](domains/tag-3f2244c9.md#op-7bd8769a879b) | saveUsingPOST_30 | 保存文件 |
| POST | [`/api/v1/fileManage/saveComponentFile`](domains/tag-3f2244c9.md#op-da9895bb2785) | saveComponentFileUsingPOST | 保存组件文件 |
| POST | [`/api/v1/fileManage/upload`](domains/tag-3f2244c9.md#op-93d5e96cebae) | singleFileUploadUsingPOST | 文件上传 |
| POST | [`/api/v1/fileManage/uploadNew`](domains/tag-3f2244c9.md#op-8e21c2a979f9) | singleFileUploadNewUsingPOST | 文件上传 |

## 智能分析（6）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/analysis/boston`](domains/tag-77b200db.md#op-9bd1f33a53e5) | 智能分析_1 | 智能分析:波士顿矩阵分析 |
| POST | [`/api/v1/analysis/factor`](domains/tag-77b200db.md#op-5e4249263e21) | 智能分析_2 | 智能分析:影响因素分析 |
| POST | [`/api/v1/analysis/forecast`](domains/tag-77b200db.md#op-75a8441875b8) | 智能分析_3 | 智能分析:指标预测 |
| POST | [`/api/v1/analysis/gap`](domains/tag-77b200db.md#op-15371ddff595) | 智能分析_4 | 智能分析:差距分析 |
| POST | [`/api/v1/analysis/relativity`](domains/tag-77b200db.md#op-ff8c9c51dff1) | 智能分析_5 | 智能分析:相关性分析 |
| POST | [`/api/v1/analysis/trend`](domains/tag-77b200db.md#op-22ba083da2e5) | 智能分析 | 智能分析:趋势分析 |

## 智能分析配置（5）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/dvAnalysisConfig/delete/{ids}`](domains/tag-854e6bf9.md#op-7658c69b0e78) | 智能分析配置 | 智能分析配置:删除 |
| GET | [`/api/v1/dvAnalysisConfig/get/{id}`](domains/tag-854e6bf9.md#op-a7a12e047133) | getByIdUsingGET_3 | 获取单个信息 |
| GET | [`/api/v1/dvAnalysisConfig/getByIndicatorId/{indicatorId}`](domains/tag-854e6bf9.md#op-d9c1c8c8ef45) | 智能分析配置_1 | 智能分析配置:获取单个信息 |
| POST | [`/api/v1/dvAnalysisConfig/list`](domains/tag-854e6bf9.md#op-5d511b700f83) | pageListUsingPOST_5 | 分页查询 |
| POST | [`/api/v1/dvAnalysisConfig/save`](domains/tag-854e6bf9.md#op-1f3ad2ace910) | saveUsingPOST_4 | 保存 |

## 服务监控（1）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| GET | [`/api/v1/monitor/server`](domains/tag-16e0a818.md#op-2208ce3f554f) | getInfoUsingGET | getInfo |

## 权限平台角色（3）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| GET | [`/api/v1/plat/mobileRoles`](domains/tag-39bf9614.md#op-9216ca218bc9) | mobileRolesUsingGET | mobileRoles |
| GET | [`/api/v1/plat/mobileRolesPermission/{roleId}`](domains/tag-39bf9614.md#op-9890fd4b2019) | mobileRolesPermissionUsingGET | mobileRolesPermission |
| GET | [`/api/v1/plat/roles`](domains/tag-39bf9614.md#op-aa50f954caea) | rolesUsingGET | roles |

## 框架:akso检查（1）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/framework/service/akso/check/queryAll`](domains/akso-bed6e110.md#op-96c426cf01d1) | getAllCheckInfoUsingPOST | getAllCheckInfo |

## 框架:api信息（2）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/framework/service/apiInfo/queryAll`](domains/api-f5fb9d9a.md#op-5d1ba9e440e5) | getAllUsingPOST | getAll |
| POST | [`/framework/service/apiJar/queryAll`](domains/api-f5fb9d9a.md#op-a58402a120d4) | findAllJarFilesUsingPOST | findAllJarFiles |

## 框架:feign信息（1）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/framework/service/feign/urlOfClassMappingInfo`](domains/feign-355c1c35.md#op-a1ec6ef1cf35) | getUrlOfClassMappingInfoUsingPOST | getUrlOfClassMappingInfo |

## 框架:nginx配置（2）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/framework/service/nginx/queryAll`](domains/nginx-4811eac2.md#op-43af7579d715) | getAllNginxConfigUsingPOST | getAllNginxConfig |
| POST | [`/framework/service/nginx/upstream/queryAll`](domains/nginx-4811eac2.md#op-1f502b954adb) | getAllNginxUpstreamConfigUsingPOST | getAllNginxUpstreamConfig |

## 框架:xxl-job配置（1）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/framework/service/xxljob/queryAll`](domains/xxl-job-c99a1ecc.md#op-e1befa3f8b00) | getAllXxlJobTriggerInfoUsingPOST | getAllXxlJobTriggerInfo |

## 框架:迭代环境配置（1）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/framework/service/systemVersion/queryAll`](domains/tag-deec3827.md#op-2d9d32ae60ee) | queryAllEnvUsingPOST | queryAllEnv |

## 消息（4）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/mobile/news/getNews/{id}`](domains/tag-dc6de3fa.md#op-212df9e3c456) | getNewsUsingPOST | 获取消息 |
| POST | [`/api/v1/mobile/news/getNewsAssociationList`](domains/tag-dc6de3fa.md#op-1639c1c76a08) | getNewsAssociationListUsingPOST | 获取消息列表 |
| POST | [`/api/v1/mobile/news/getNewsList`](domains/tag-dc6de3fa.md#op-ceaf34ecf2f0) | getNewsListUsingPOST | 获取消息列表 |
| POST | [`/api/v1/mobile/news/updateNewsStatus`](domains/tag-dc6de3fa.md#op-3a9b61cb6515) | updateNewsStatusUsingPOST | 更新消息状态 |

## 用户信息（1）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| GET | [`/api/v1/mobile_fuxin/mobileUserInfo/saveDefaultSkin/{skinThemeCode}`](domains/tag-55c26aba.md#op-c6cad12afd45) | getByIdUsingGET_20 | 设置用户默认皮肤 |

## 用户关注（6）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/mobile_fuxin/mobileUserFollow/delete`](domains/tag-61a0dd10.md#op-34b4343eb669) | deleteUsingPOST_27 | 删除关注 |
| POST | [`/api/v1/mobile_fuxin/mobileUserFollow/deleteFollow`](domains/tag-61a0dd10.md#op-a643b396d6a1) | deleteFollowUsingPOST | 删除关注Follow |
| GET | [`/api/v1/mobile_fuxin/mobileUserFollow/getFollwsByUser`](domains/tag-61a0dd10.md#op-f3c23e40444c) | getFollwsByUserUsingGET | 获取关注列表by用户 |
| POST | [`/api/v1/mobile_fuxin/mobileUserFollow/list`](domains/tag-61a0dd10.md#op-1714e0ca34dd) | pageListUsingPOST_29 | 查询关注列表 |
| POST | [`/api/v1/mobile_fuxin/mobileUserFollow/save`](domains/tag-61a0dd10.md#op-86ef46a7586d) | saveUsingPOST_28 | 保存关注 |
| POST | [`/api/v1/mobile_fuxin/mobileUserFollow/saveFollow`](domains/tag-61a0dd10.md#op-b500282cc51e) | saveFollowUsingPOST | 保存关注Follow |

## 用户消息（2）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/mobile_fuxin/mobileUserMessage/queryUserMessage`](domains/tag-146671b0.md#op-76396d15d925) | queryUserMessageUsingPOST | 查询用户消息 |
| GET | [`/api/v1/mobile_fuxin/mobileUserMessage/updateUserMessageStatus`](domains/tag-146671b0.md#op-bce4ad9f9ecc) | updateUserMessageStatusUsingGET_1 | 设置用户消息为已读 |

## 用户管理（4）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/sys/user/delete/{ids}`](domains/tag-baf84751.md#op-f8d11833920b) | deleteUsingPOST_34 | 删除 |
| GET | [`/api/v1/sys/user/get/{id}`](domains/tag-baf84751.md#op-fb69ea0aca32) | getByIdUsingGET_24 | 获取单个信息 |
| POST | [`/api/v1/sys/user/list`](domains/tag-baf84751.md#op-a4eaabcecad7) | pageListUsingPOST_34 | 分页查询 |
| POST | [`/api/v1/sys/user/save`](domains/tag-baf84751.md#op-e7fae13cef9d) | saveUsingPOST_32 | 保存 |

## 画布历史版本管理（3）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/screenHistory/apply`](domains/tag-5c994321.md#op-f9ef6cd60f3a) | applyHistoryUsingPOST | 应用历史版本 |
| POST | [`/api/v1/screenHistory/detail`](domains/tag-5c994321.md#op-55ce6f861bec) | getHistoryDetailUsingPOST | 查询历史版本详情 |
| POST | [`/api/v1/screenHistory/list`](domains/tag-5c994321.md#op-ce295222fd25) | getHistoryListUsingPOST | 查询历史版本列表 |

## 登录授权（21）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/auth/60SsoLogin`](domains/tag-a392d784.md#op-f4fda18079d7) | toDo60SsoLoginUsingPOST | toDo60SsoLogin |
| POST | [`/api/v1/auth/activeBiAppLicenceCode`](domains/tag-a392d784.md#op-03d6261c8916) | activeBiAppLicenceCodeUsingPOST | activeBiAppLicenceCode |
| POST | [`/api/v1/auth/getBiAppLicenceCode`](domains/tag-a392d784.md#op-8a53361e480b) | getBiAppLicenceCodeUsingPOST | getBiAppLicenceCode |
| GET | [`/api/v1/auth/getRouters`](domains/tag-a392d784.md#op-84f0cde599d8) | getRoutersUsingGET | getRouters |
| GET | [`/api/v1/auth/getSsoToken`](domains/tag-a392d784.md#op-7b9e95a2e54e) | getSsoTokenUsingGET | getSsoToken |
| GET | [`/api/v1/auth/getUpdatePasswordVerificationCode`](domains/tag-a392d784.md#op-c51e3f04d175) | getUpdatePasswordVerificationCodeUsingGET | getUpdatePasswordVerificationCode |
| GET | [`/api/v1/auth/getUserByToken`](domains/tag-a392d784.md#op-82e77f854a27) | getUserByTokenUsingGET | getUserByToken |
| GET | [`/api/v1/auth/getUserOrgList`](domains/tag-a392d784.md#op-5d0fad219c9d) | getUserOrgListUsingGET | getUserOrgList |
| POST | [`/api/v1/auth/login`](domains/tag-a392d784.md#op-9bb462413b5d) | loginUsingPOST | login |
| POST | [`/api/v1/auth/loginRsa`](domains/tag-a392d784.md#op-92b676d16743) | loginRsaUsingPOST | loginRsa |
| POST | [`/api/v1/auth/loginUnencrypted`](domains/tag-a392d784.md#op-154db77d29b4) | loginUnencryptedUsingPOST | loginUnencrypted |
| POST | [`/api/v1/auth/logout`](domains/tag-a392d784.md#op-a8fb4487d01a) | logoutUsingPOST | logout |
| GET | [`/api/v1/auth/password-key`](domains/tag-a392d784.md#op-f7bbf7e9dbca) | getLoginPasswordKeyUsingGET | getLoginPasswordKey |
| GET | [`/api/v1/auth/session`](domains/tag-a392d784.md#op-f818de8dc2b6) | sessionUsingGET | session |
| POST | [`/api/v1/auth/switchOrg`](domains/tag-a392d784.md#op-31b1670dc0a8) | switchOrgUsingPOST | switchOrg |
| GET | [`/api/v1/auth/toDo60SecLogin`](domains/tag-a392d784.md#op-0ea782a972b7) | toDo5xSecLoginUsingGET | toDo5xSecLogin |
| GET | [`/api/v1/auth/toDoSsoLogin`](domains/tag-a392d784.md#op-3f2c7d5cf3b9) | toDoSsoLoginUsingGET | toDoSsoLogin |
| POST | [`/api/v1/auth/updatePassword`](domains/tag-a392d784.md#op-80820b77dd5a) | updatePasswordUsingPOST | updatePassword |
| GET | [`/api/v1/auth/validate60Token/{token}`](domains/tag-a392d784.md#op-6308f291260b) | token60IsRightUsingGET | token60IsRight |
| POST | [`/api/v1/auth/validateTicket`](domains/tag-a392d784.md#op-cb4e831d2457) | validateTicketUsingPOST | validateTicket |
| POST | [`/api/v1/auth/winexSsoLogin`](domains/tag-a392d784.md#op-e7e51a1d823d) | doWinexSsoLoginUsingPOST | doWinexSsoLogin |

## 登录验证码（1）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/captchaImage`](domains/tag-4911e081.md#op-37c23cd5d541) | getCodeUsingPOST | 获取验证码 |

## 短信模板（15）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/msgTemplate/auth`](domains/tag-70aa4b5b.md#op-caf35e7fafee) | authListUsingPOST | 短信权限分页查询 |
| POST | [`/api/v1/msgTemplate/delete/{ids}`](domains/tag-70aa4b5b.md#op-7bc793ebcd25) | deleteUsingPOST_28 | 删除 |
| GET | [`/api/v1/msgTemplate/get/{id}`](domains/tag-70aa4b5b.md#op-5b28706061e8) | getByIdUsingGET_21 | 获取单个信息 |
| GET | [`/api/v1/msgTemplate/getTemplateUsers`](domains/tag-70aa4b5b.md#op-50ebb6233b9b) | getTemplateUsersUsingGET | 模板的用户 |
| POST | [`/api/v1/msgTemplate/list`](domains/tag-70aa4b5b.md#op-880923059eed) | pageListUsingPOST_30 | 分页查询 |
| POST | [`/api/v1/msgTemplate/logList`](domains/tag-70aa4b5b.md#op-b07ba275dcc6) | dv_40 | dv:历史记录分页查询 |
| GET | [`/api/v1/msgTemplate/refreshUser`](domains/tag-70aa4b5b.md#op-7fcd040bfe35) | refreshUserUsingGET | 抽取用户信息 |
| GET | [`/api/v1/msgTemplate/resend/{id}/{userId}`](domains/tag-70aa4b5b.md#op-d72d8be7a132) | resendUsingGET | 短信日志查看-重发 |
| POST | [`/api/v1/msgTemplate/save`](domains/tag-70aa4b5b.md#op-beb9aa396b7b) | saveUsingPOST_29 | 保存 |
| POST | [`/api/v1/msgTemplate/sendLargeScreenMsg`](domains/tag-70aa4b5b.md#op-cb13f0e70780) | sendLargeScreenMsgUsingPOST | 大屏消息发送 |
| GET | [`/api/v1/msgTemplate/sendMsg/{id}`](domains/tag-70aa4b5b.md#op-5e8a56f57f30) | sendMsgUsingGET | 手动发送信息（短信，钉钉，企业微信,移动端消息，邮箱） |
| POST | [`/api/v1/msgTemplate/sendMsgTest`](domains/tag-70aa4b5b.md#op-076d4c7454d1) | sendMsgTestUsingPOST | 手动发送短信 |
| POST | [`/api/v1/msgTemplate/test`](domains/tag-70aa4b5b.md#op-826a2ec532fb) | testUsingPOST | 测试模板结果 |
| POST | [`/api/v1/msgTemplate/updateTemplateUser`](domains/tag-70aa4b5b.md#op-e1d278ba2047) | updateTemplateUserUsingPOST | 更新模板用户 |
| GET | [`/api/v1/msgTemplate/users`](domains/tag-70aa4b5b.md#op-eb2ecf3ed3a4) | getUsersUsingGET | 所有用户 |

## 科室设置（5）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/mobile_fuxin/mobileDeptSet/getDetailDeptList`](domains/tag-54210050.md#op-0074c8fcd9c6) | getDetailDeptListUsingPOST | 根据选择的科室查询科室明细 |
| GET | [`/api/v1/mobile_fuxin/mobileDeptSet/getFilterDeptList`](domains/tag-54210050.md#op-f4a053b4290e) | getFilterDeptListUsingGET | 获取用户科室列表 |
| GET | [`/api/v1/mobile_fuxin/mobileDeptSet/getUserHospital`](domains/tag-54210050.md#op-8ffb76ae074f) | getUserHospitalUsingGET | 获取用户有权限的院区 |
| POST | [`/api/v1/mobile_fuxin/mobileDeptSet/list`](domains/tag-54210050.md#op-7cc9667dac6d) | listUsingPOST_3 | 我的-查询科室设置数据 |
| POST | [`/api/v1/mobile_fuxin/mobileDeptSet/updateDeptSet`](domains/tag-54210050.md#op-1d20bb392a28) | updateDeptSetUsingPOST | 我的-科室设置(科室过滤or科室显示) |

## 移动客户端钉钉企微服务接口（9）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/mobile/dingding_qv/freeLogin`](domains/tag-44cc20a3.md#op-4ff2e03be34d) | freeLoginUsingPOST | 钉钉or企业微信免密登录 |
| GET | [`/api/v1/mobile/dingding_qv/getDdqvIdentifier`](domains/tag-44cc20a3.md#op-035f76875db8) | dv_24 | dv:获取ddqv识别号 |
| GET | [`/api/v1/mobile/dingding_qv/getUserIdByQv/{code}`](domains/tag-44cc20a3.md#op-47d26936200e) | dv_23 | dv:获取企业微信端的userid |
| GET | [`/api/v1/mobile/dingding_qv/getUserIdbyDd/{code}`](domains/tag-44cc20a3.md#op-0692a84fb647) | dv_25 | dv:钉钉获取userId |
| POST | [`/api/v1/mobile/dingding_qv/handleUnbind`](domains/tag-44cc20a3.md#op-bce6eb58af5f) | handleUnbindUsingPOST | 钉钉or企业微信解除注册 |
| POST | [`/api/v1/mobile_fuxin/dingding_qv/freeLogin`](domains/tag-44cc20a3.md#op-9daa9a0e366a) | freeLoginUsingPOST_1 | 钉钉or企业微信免密登录 |
| GET | [`/api/v1/mobile_fuxin/dingding_qv/getDdqvIdentifier`](domains/tag-44cc20a3.md#op-78a08d01b257) | dv_27 | dv:获取ddqv识别号 |
| GET | [`/api/v1/mobile_fuxin/dingding_qv/getUserIdByQv/{code}`](domains/tag-44cc20a3.md#op-c544256a1393) | dv_26 | dv:获取企业微信端的userid |
| GET | [`/api/v1/mobile_fuxin/dingding_qv/getUserIdbyDd/{code}`](domains/tag-44cc20a3.md#op-77686214aae7) | dv_28 | dv:钉钉获取userId |

## 移动端-主版本管理（4）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/mobile/center/major/delete/{ids}`](domains/tag-e3b3d6fa.md#op-71b08fc89273) | deleteUsingPOST | 删除 |
| POST | [`/api/v1/mobile/center/major/get/{id}`](domains/tag-e3b3d6fa.md#op-7fe323a5b217) | getByIdUsingPOST | 获取单个信息 |
| POST | [`/api/v1/mobile/center/major/list`](domains/tag-e3b3d6fa.md#op-86915d52eeae) | pageListUsingPOST | 分页查询 |
| POST | [`/api/v1/mobile/center/major/save`](domains/tag-e3b3d6fa.md#op-319eedb93db0) | saveUsingPOST | 保存 |

## 移动端-分发版本管理（8）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/mobile/center/minor/delete/{ids}`](domains/tag-080e0e93.md#op-315642fa0972) | deleteUsingPOST_1 | 删除 |
| POST | [`/api/v1/mobile/center/minor/export/{ids}`](domains/tag-080e0e93.md#op-e430c5e21e97) | dv | dv:导出 |
| GET | [`/api/v1/mobile/center/minor/get/{id}`](domains/tag-080e0e93.md#op-44068548980a) | getByIdUsingGET | 获取单个信息 |
| POST | [`/api/v1/mobile/center/minor/import`](domains/tag-080e0e93.md#op-e866bf0ac9d8) | importScreenUsingPOST | 导入 |
| POST | [`/api/v1/mobile/center/minor/list`](domains/tag-080e0e93.md#op-b2b581452687) | pageListUsingPOST_1 | 分页查询 |
| POST | [`/api/v1/mobile/center/minor/listAll`](domains/tag-080e0e93.md#op-312068bf0767) | listAllUsingPOST | 查所有数据 |
| POST | [`/api/v1/mobile/center/minor/release/{ids}`](domains/tag-080e0e93.md#op-dee4e9848c54) | releaseUsingPOST | 发布 |
| POST | [`/api/v1/mobile/center/minor/save`](domains/tag-080e0e93.md#op-d608f95a2959) | saveUsingPOST_1 | 保存 |

## 移动端-包管理（5）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/mobile/center/package/delete/{ids}`](domains/tag-5c6bc8e2.md#op-16b1b1e22f98) | deleteUsingPOST_2 | 删除 |
| POST | [`/api/v1/mobile/center/package/finishRelease`](domains/tag-5c6bc8e2.md#op-f7ef9cea3de5) | finishReleaseUsingPOST | 版本是否已经分发结束 |
| GET | [`/api/v1/mobile/center/package/get/{id}`](domains/tag-5c6bc8e2.md#op-3a2c0b35552a) | getByIdUsingGET_1 | 获取单个信息 |
| POST | [`/api/v1/mobile/center/package/list`](domains/tag-5c6bc8e2.md#op-bef769525cf2) | pageListUsingPOST_2 | 分页查询 |
| POST | [`/api/v1/mobile/center/package/save`](domains/tag-5c6bc8e2.md#op-bfb86a7651c3) | saveUsingPOST_2 | 保存 |

## 移动端-现场管理（5）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/mobile/center/site/delete/{ids}`](domains/tag-cff09dab.md#op-b3089ac9d968) | deleteUsingPOST_3 | 删除 |
| GET | [`/api/v1/mobile/center/site/get/{id}`](domains/tag-cff09dab.md#op-f25a1997eb04) | getByIdUsingGET_2 | 获取单个信息 |
| POST | [`/api/v1/mobile/center/site/list`](domains/tag-cff09dab.md#op-2f2fca5bdce2) | pageListUsingPOST_3 | 分页查询 |
| POST | [`/api/v1/mobile/center/site/listAll`](domains/tag-cff09dab.md#op-0000a1e071bd) | listAllUsingPOST_1 | 查所有数据 |
| POST | [`/api/v1/mobile/center/site/save`](domains/tag-cff09dab.md#op-e8128a692093) | saveUsingPOST_3 | 保存 |

## 移动端指标服务层转发接口（3）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| GET | [`/api/v1/mobile_fuxin/appIndicator/**`](domains/tag-640a4a06.md#op-7209dfd2fab6) | forwardGetUsingGET_1 | forwardGet |
| POST | [`/api/v1/mobile_fuxin/appIndicator/**`](domains/tag-640a4a06.md#op-9e6c86b3b1f9) | forwardPostUsingPOST_1 | forwardPost |
| POST | [`/api/v1/mobile_fuxin/appIndicator/**/import`](domains/tag-640a4a06.md#op-4056b19bf56f) | uploadResourceZipUsingPOST_2 | 上传文件 |

## 移动端指标计算（4）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| GET | [`/api/v1/mobile_fuxin/indicator/dims`](domains/tag-b32358e5.md#op-618ef5975259) | getIndicatorDrillDimUsingGET | 获取指标分析维度 |
| POST | [`/api/v1/mobile_fuxin/indicator/getData`](domains/tag-b32358e5.md#op-d0efeff3eb53) | getDataUsingPOST_2 | 统计指标计算 |
| POST | [`/api/v1/mobile_fuxin/indicator/getDataSql`](domains/tag-b32358e5.md#op-b62187cccd21) | getDataSqlUsingPOST_1 | 指标计算获取SQL信息 |
| POST | [`/api/v1/mobile_fuxin/indicator/getMobileData`](domains/tag-b32358e5.md#op-228246d21302) | getDataUsingPOST_3 | 指移动端标计算 |

## 移动端操作日志（6）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/mobile_fuxin/mobileOperateLog/add/redHouseLog`](domains/tag-04d15839.md#op-9b5427ad0131) | redHouseLogUsingPOST | 红房子日志 |
| GET | [`/api/v1/mobile_fuxin/mobileOperateLog/getThemeOperLogNear`](domains/tag-04d15839.md#op-0741e44a9c09) | getThemeOperLogNearUsingGET | 获取近期主题操作日志 |
| GET | [`/api/v1/mobile_fuxin/mobileOperateLog/queryLoginNumByTjrq`](domains/tag-04d15839.md#op-793bb9b811f6) | queryLoginLogByTjrqUsingGET | 按统计日期查询登录日志 |
| GET | [`/api/v1/mobile_fuxin/mobileOperateLog/queryLoginNumByUser`](domains/tag-04d15839.md#op-04303ed1aac1) | findLoginLogGroupByUserNameUsingGET | 按用户维度查询登录日志 |
| GET | [`/api/v1/mobile_fuxin/mobileOperateLog/queryUserLoginDetailLog`](domains/tag-04d15839.md#op-323f6610841b) | findUserLoginDetailLogUsingGET | 按用户维度查询登录日志 |
| POST | [`/api/v1/mobile_fuxin/mobileOperateLog/saveThemeOperLog`](domains/tag-04d15839.md#op-43ed8ebdb55d) | saveThemeOperLogUsingPOST | 保存主题操作日志 |

## 移动端消息（5）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/mobile_fuxin/mobileJobMessage/delete/{ids}`](domains/tag-1b2bf2d4.md#op-cae727c69a55) | dv_36 | dv:删除 |
| GET | [`/api/v1/mobile_fuxin/mobileJobMessage/get/{id}`](domains/tag-1b2bf2d4.md#op-024bfe8aaa6c) | dv_37 | dv:获取单个信息 |
| POST | [`/api/v1/mobile_fuxin/mobileJobMessage/list`](domains/tag-1b2bf2d4.md#op-afd708a8d069) | dv_38 | dv:分页查询 |
| POST | [`/api/v1/mobile_fuxin/mobileJobMessage/save`](domains/tag-1b2bf2d4.md#op-1db60c9e2d52) | dv_39 | dv:保存 |
| GET | [`/api/v1/mobile_fuxin/mobileJobMessage/updateUserMessageStatus`](domains/tag-1b2bf2d4.md#op-8ba1d4bde484) | updateUserMessageStatusUsingGET | 设置用户消息为已读 |

## 移动端版本（1）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/mobile_fuxin/mobileVersion/checkVersion`](domains/tag-643cad85.md#op-23c489175a69) | getVersionUsingPOST | 检测是否需要升级 |

## 移动端登录（14）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/mobile_fuxin/auth/confidentialLogin`](domains/tag-bbaf2461.md#op-06bbed700754) | confidentialLoginUsingPOST | 移动端密评临时免密登录 |
| GET | [`/api/v1/mobile_fuxin/auth/getCaptchaImage`](domains/tag-bbaf2461.md#op-ed4d4ef34da9) | getCaptchaImageUsingGET | 获取验证码 |
| GET | [`/api/v1/mobile_fuxin/auth/getIndicatorsPermissionByRole/{roleId}/{menuId}`](domains/tag-bbaf2461.md#op-b76b79a1deed) | getIndicatorsPermissionByRoleUsingGET | 获取角色权限获取菜单指标清单 |
| GET | [`/api/v1/mobile_fuxin/auth/getUpdatePasswordVerificationCode`](domains/tag-bbaf2461.md#op-81a8e1eea869) | getUpdatePasswordVerificationCodeUsingGET_1 | getUpdatePasswordVerificationCode |
| GET | [`/api/v1/mobile_fuxin/auth/getUserInfo`](domains/tag-bbaf2461.md#op-307874c4e81b) | getUserInfoUsingGET_1 | 获取用户详情 |
| GET | [`/api/v1/mobile_fuxin/auth/getUserOrgList`](domains/tag-bbaf2461.md#op-f145cf741d2d) | getUserOrgListUsingGET_1 | getUserOrgList |
| POST | [`/api/v1/mobile_fuxin/auth/login`](domains/tag-bbaf2461.md#op-c403b24c5f7e) | loginUsingPOST_1 | 移动端登录 |
| POST | [`/api/v1/mobile_fuxin/auth/loginNoCaptcha`](domains/tag-bbaf2461.md#op-42b6c58a9a99) | loginNoCaptchaUsingPOST | 移动端登录(无验证码) |
| POST | [`/api/v1/mobile_fuxin/auth/loginV2`](domains/tag-bbaf2461.md#op-d85217d0b09b) | loginV2UsingPOST | loginV2 |
| GET | [`/api/v1/mobile_fuxin/auth/logout`](domains/tag-bbaf2461.md#op-7c7f5c4b0832) | logoutUsingGET | 退出登录 |
| GET | [`/api/v1/mobile_fuxin/auth/password-key`](domains/tag-bbaf2461.md#op-726f8ec9a5fb) | getPasswordKeyUsingGET | getPasswordKey |
| POST | [`/api/v1/mobile_fuxin/auth/switchOrg`](domains/tag-bbaf2461.md#op-0f47469c48ec) | switchOrgUsingPOST_1 | 移动端切换机构 |
| POST | [`/api/v1/mobile_fuxin/auth/updatePassword`](domains/tag-bbaf2461.md#op-b02d21be9bfc) | updatePasswordUsingPOST_1 | updatePassword |
| POST | [`/api/v1/mobile_fuxin/auth/updatePasswordV2`](domains/tag-bbaf2461.md#op-c5920054f69f) | updatePasswordV2UsingPOST | updatePasswordV2 |

## 移动端菜单指标权限（10）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| GET | [`/api/v1/mobileIndicatorPermission/batchSetIndicatorListByRoleId/{fromRoleId}/{targetRoleId}`](domains/tag-29ae283c.md#op-e5e23be4f611) | batchSetIndicatorListByRoleIdUsingGET | 根据目标角色批量同步角色菜单上的指标配置 |
| POST | [`/api/v1/mobileIndicatorPermission/delete/{ids}`](domains/tag-29ae283c.md#op-501302288b84) | dv_32 | dv:删除 |
| GET | [`/api/v1/mobileIndicatorPermission/existsByRoleId/{roleId}`](domains/tag-29ae283c.md#op-f9121bb5ba03) | existsByRoleIdUsingGET | 根据角色Id判断是否已配置指标 |
| GET | [`/api/v1/mobileIndicatorPermission/get/{id}`](domains/tag-29ae283c.md#op-815992440ef7) | dv_33 | dv:获取单个信息 |
| POST | [`/api/v1/mobileIndicatorPermission/getIndicatorListByPermisstion`](domains/tag-29ae283c.md#op-1714b2d4cf85) | getIndicatorListByPermisstionUsingPOST | 根据菜单权限查询指标 |
| POST | [`/api/v1/mobileIndicatorPermission/getSelectIndicatorListByPermisstion`](domains/tag-29ae283c.md#op-c2ee7838e229) | getSelectIndicatorListByPermisstionUsingPOST | 根据角色菜单获取选中的指标 |
| POST | [`/api/v1/mobileIndicatorPermission/list`](domains/tag-29ae283c.md#op-2f649dcb8ef1) | dv_34 | dv:分页查询 |
| POST | [`/api/v1/mobileIndicatorPermission/save`](domains/tag-29ae283c.md#op-82a6abb51987) | dv_35 | dv:保存 |
| POST | [`/api/v1/mobileIndicatorPermission/saveIndicatorListByPermisstion`](domains/tag-29ae283c.md#op-fff3e4cf2668) | saveIndicatorListByPermisstionUsingPOST | 根据菜单权限保存选中的指标 |
| POST | [`/api/v1/mobileIndicatorPermission/savePermIndicatorSeqNo`](domains/tag-29ae283c.md#op-67b83aa52852) | savePermIndicatorSeqNoUsingPOST | 保存权限指标顺序 |

## 移动端运营简报（7）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/mobile_fuxin/dvPageSchedule/brief/list`](domains/tag-0a545404.md#op-16cc2a95f090) | listUsingPOST_1 | 简报分页列表 |
| POST | [`/api/v1/mobile_fuxin/dvPageSchedule/brief/read`](domains/tag-0a545404.md#op-12b4c7f92b92) | readUsingPOST | 标记简报已读 |
| POST | [`/api/v1/mobile_fuxin/dvPageSchedule/brief/readAll`](domains/tag-0a545404.md#op-c088e2c9054d) | readAllUsingPOST | 当前筛选范围全部已读 |
| GET | [`/api/v1/mobile_fuxin/dvPageSchedule/brief/unreadCount`](domains/tag-0a545404.md#op-29434959db0f) | unreadCountUsingGET | 当前院区未读数 |
| GET | [`/api/v1/mobile_fuxin/report/brief/list`](domains/tag-0a545404.md#op-eb35fb3a813b) | listUsingGET | 查询简报成功调度记录 |
| GET | [`/api/v1/mobile_fuxin/report/brief/summary`](domains/tag-0a545404.md#op-d4b66cf84f64) | summaryUsingGET | 查询简报最近成功的调度周期 |
| GET | [`/api/v1/mobile_fuxin/report/brief/{taskId}`](domains/tag-0a545404.md#op-5cb509190934) | detailUsingGET_1 | 查询简报调度结果 |

## 移动端页面展示配置（4）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/mobile_fuxin/mobilePageConfig/delete/{ids}`](domains/tag-179080c0.md#op-6ed6a82e74ef) | deleteUsingPOST_26 | 删除 |
| GET | [`/api/v1/mobile_fuxin/mobilePageConfig/get/{id}`](domains/tag-179080c0.md#op-df0d501c1eb2) | getByIdUsingGET_19 | 获取单个信息 |
| POST | [`/api/v1/mobile_fuxin/mobilePageConfig/list`](domains/tag-179080c0.md#op-5b9ac568fc9f) | pageListUsingPOST_28 | 分页查询 |
| POST | [`/api/v1/mobile_fuxin/mobilePageConfig/save`](domains/tag-179080c0.md#op-d763475b1766) | saveUsingPOST_27 | 保存 |

## 移动端页面指标调度（6）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/dvPageSchedule/list`](domains/tag-da30dd61.md#op-a2639e5b32ed) | listUsingPOST_2 | 候选节点列表 |
| POST | [`/api/v1/dvPageSchedule/run`](domains/tag-da30dd61.md#op-d5b4f8c4b359) | runUsingPOST | 立即执行当前周期 |
| POST | [`/api/v1/dvPageSchedule/scheduleType`](domains/tag-da30dd61.md#op-4a178fb9c2d0) | scheduleTypeUsingPOST | 设置参与调度标记 |
| POST | [`/api/v1/dvPageSchedule/task/list`](domains/tag-da30dd61.md#op-56637f720c0a) | taskListUsingPOST | 执行任务分页查询 |
| GET | [`/api/v1/dvPageSchedule/task/{taskId}/data`](domains/tag-da30dd61.md#op-ffdd0b1de2e3) | taskDataUsingGET | 执行任务指标结果明细 |
| GET | [`/api/v1/dvPageSchedule/{pageId}/indicators`](domains/tag-da30dd61.md#op-72657eaaa627) | indicatorsUsingGET | 节点指标预览 |

## 第三方OA免密登录（2）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/mobile_fuxin/ddqv/oa/freeLogin`](domains/oa-c4b17d61.md#op-3131da530d98) | freeLoginUsingPOST_3 | 第三方OA免密登录 |
| GET | [`/api/v1/mobile_fuxin/ddqv/oa/type`](domains/oa-c4b17d61.md#op-92e0b8c54ea6) | oaTypeUsingGET | 查询兜底通用OA类型 |

## 系统参数（11）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| GET | [`/api/v1/mobile_fuxin/sys/config/configKey/{configKey}`](domains/tag-9cdf7726.md#op-9adef4ee9eff) | getConfigKeyUsingGET | 根据参数键名查询参数值 |
| GET | [`/api/v1/mobile_fuxin/sys/config/{configId}`](domains/tag-9cdf7726.md#op-6e17f8860698) | getInfoUsingGET_1 | 根据参数编号获取详细信息 |
| POST | [`/api/v1/sys/config`](domains/tag-9cdf7726.md#op-4f8e03929545) | addUsingPOST_1 | 新增参数配置 |
| GET | [`/api/v1/sys/config/configKey/{configKey}`](domains/tag-9cdf7726.md#op-e2d8576effb7) | getConfigKeyUsingGET_1 | 根据参数键名查询参数值 |
| POST | [`/api/v1/sys/config/configKeys`](domains/tag-9cdf7726.md#op-49ee5e365e67) | getConfigKeysUsingPOST | 根据多个参数键名查询参数值 |
| POST | [`/api/v1/sys/config/list`](domains/tag-9cdf7726.md#op-625617c9703e) | pageListUsingPOST_31 | 分页查询 |
| DELETE | [`/api/v1/sys/config/refreshCache`](domains/tag-9cdf7726.md#op-67ed0a12b979) | refreshCacheUsingDELETE | 刷新参数缓存 |
| GET | [`/api/v1/sys/config/system/version`](domains/tag-9cdf7726.md#op-a4c1fce0ec1e) | getVersionUsingGET | 版本号 |
| PUT | [`/api/v1/sys/config/update`](domains/tag-9cdf7726.md#op-9e9f83ac2695) | editUsingPUT | 修改参数配置 |
| DELETE | [`/api/v1/sys/config/{configIds}`](domains/tag-9cdf7726.md#op-fcad190224dd) | removeUsingDELETE | 删除参数配置 |
| GET | [`/api/v1/sys/config/{configId}`](domains/tag-9cdf7726.md#op-13671a03756b) | getInfoUsingGET_2 | 根据参数编号获取详细信息 |

## 系统参数-indicator服务（2）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| GET | [`/api/v1/indicator/sysConfig/syncData/all`](domains/indicator-930dd738.md#op-8a22b1f81f4c) | syncDataAllUsingGET | 同步全量数据 |
| POST | [`/api/v1/indicator/sysConfig/syncData/key`](domains/indicator-930dd738.md#op-e2137e74d755) | syncDataByKeyUsingPOST | 同步某个配置 |

## 组件分类表（7）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/graphs/category/delete/{ids}`](domains/tag-05b5fc4b.md#op-dcfcd86b6ae8) | deleteUsingPOST_14 | 删除 |
| POST | [`/api/v1/graphs/category/get/{id}`](domains/tag-05b5fc4b.md#op-f6d99e29d058) | getByIdUsingPOST_1 | 获取单个信息 |
| POST | [`/api/v1/graphs/category/list`](domains/tag-05b5fc4b.md#op-063a37c36f9e) | pageListUsingPOST_15 | 分页查询 |
| POST | [`/api/v1/graphs/category/listAll`](domains/tag-05b5fc4b.md#op-ce9687d58b9b) | listAllUsingPOST_5 | 分页查询 |
| POST | [`/api/v1/graphs/category/listTableTree`](domains/tag-05b5fc4b.md#op-eb11f57eb9aa) | listTableTreeUsingPOST | 树形结构list,该接口如果parentId为空就为首层数据 |
| POST | [`/api/v1/graphs/category/listTree`](domains/tag-05b5fc4b.md#op-61d5f1b11b00) | listTreeUsingPOST | 第二种树结构 这种树结构和elemnetui中的tree数据结构一致 |
| POST | [`/api/v1/graphs/category/save`](domains/tag-05b5fc4b.md#op-d22b085e5de0) | saveUsingPOST_15 | 保存 |

## 组件历史版本管理（4）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/graphs/chart/codeHistory/delete/{ids}`](domains/tag-b83266c6.md#op-6160350886b3) | deleteUsingPOST_15 | 删除 |
| GET | [`/api/v1/graphs/chart/codeHistory/get/{id}`](domains/tag-b83266c6.md#op-2eb9957f4b2b) | getByIdUsingGET_14 | 获取单个信息 |
| POST | [`/api/v1/graphs/chart/codeHistory/list`](domains/tag-b83266c6.md#op-2557cc86c52d) | pageListUsingPOST_16 | 分页查询 |
| POST | [`/api/v1/graphs/chart/codeHistory/save`](domains/tag-b83266c6.md#op-2b7e96df98a5) | saveUsingPOST_16 | 保存 |

## 组件管理（9）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/graphs/chart/delete/{ids}`](domains/tag-8803722e.md#op-83a9eb3504aa) | deleteUsingPOST_18 | 删除 |
| POST | [`/api/v1/graphs/chart/export`](domains/tag-8803722e.md#op-ec81431dd138) | exportAllUsingPOST | 导出 |
| POST | [`/api/v1/graphs/chart/export/{id}`](domains/tag-8803722e.md#op-ec0896d4d585) | exportUsingPOST_1 | 导出 |
| POST | [`/api/v1/graphs/chart/get/{id}`](domains/tag-8803722e.md#op-c93249c9098e) | getByIdUsingPOST_2 | 获取单个信息 |
| POST | [`/api/v1/graphs/chart/import`](domains/tag-8803722e.md#op-39f857612b29) | uploadResourceZipUsingPOST_4 | 导入 |
| POST | [`/api/v1/graphs/chart/list`](domains/tag-8803722e.md#op-da21609ecd4d) | pageListUsingPOST_19 | 分页查询 |
| POST | [`/api/v1/graphs/chart/listAll`](domains/tag-8803722e.md#op-a41375597df7) | listAllUsingPOST_6 | 分页查询 |
| POST | [`/api/v1/graphs/chart/listAllTree`](domains/tag-8803722e.md#op-e5bab6bdaaba) | listAllTreeUsingPOST_1 | 树结构输出 |
| POST | [`/api/v1/graphs/chart/save`](domains/tag-8803722e.md#op-ed8693cedc8f) | saveUsingPOST_19 | 保存 |

## 组件素材管理（5）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/graphs/chart/ele/delete/{ids}`](domains/tag-8adbb20c.md#op-b091a9606d90) | deleteUsingPOST_17 | 删除 |
| GET | [`/api/v1/graphs/chart/ele/get/{id}`](domains/tag-8adbb20c.md#op-09f14f137347) | getByIdUsingGET_16 | 获取单个信息 |
| POST | [`/api/v1/graphs/chart/ele/list`](domains/tag-8adbb20c.md#op-3d4f5ba44924) | pageListUsingPOST_18 | 分页查询 |
| POST | [`/api/v1/graphs/chart/ele/listTree`](domains/tag-8adbb20c.md#op-421f16803676) | listAllTreeUsingPOST | 树结构输出 |
| POST | [`/api/v1/graphs/chart/ele/save`](domains/tag-8adbb20c.md#op-b6a45b28f8cc) | saveUsingPOST_18 | 保存 |

## 组件配置管理（5）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/graphs/chartConfig/delete/{ids}`](domains/tag-aa693c9d.md#op-aa1eb4b07ef6) | deleteUsingPOST_16 | 删除 |
| GET | [`/api/v1/graphs/chartConfig/get/{id}`](domains/tag-aa693c9d.md#op-dd4906dd2d1b) | getByIdUsingGET_15 | 获取单个信息 |
| GET | [`/api/v1/graphs/chartConfig/getByChartId/{chartId}`](domains/tag-aa693c9d.md#op-2964795c950a) | getByChartIdUsingGET | 获取单个信息通过chartId |
| POST | [`/api/v1/graphs/chartConfig/list`](domains/tag-aa693c9d.md#op-518bedfedcd8) | pageListUsingPOST_17 | 分页查询 |
| POST | [`/api/v1/graphs/chartConfig/save`](domains/tag-aa693c9d.md#op-ef95c35d5675) | saveUsingPOST_17 | 保存 |

## 统一调度（8）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/schedule/instance/list`](domains/tag-f829325a.md#op-1efd926c93da) | instanceListUsingPOST | 调度实例分页查询 |
| POST | [`/api/v1/schedule/job/delete/{ids}`](domains/tag-f829325a.md#op-0eacbf093c57) | jobDeleteUsingPOST | 删除调度任务 |
| GET | [`/api/v1/schedule/job/get/{id}`](domains/tag-f829325a.md#op-02629015373c) | jobGetUsingGET | 获取单个调度任务 |
| GET | [`/api/v1/schedule/job/handlers`](domains/tag-f829325a.md#op-24b71dd3541f) | jobHandlersUsingGET | 获取所有任务处理器 |
| POST | [`/api/v1/schedule/job/list`](domains/tag-f829325a.md#op-852de947e17e) | jobListUsingPOST | 调度任务分页查询 |
| POST | [`/api/v1/schedule/job/save`](domains/tag-f829325a.md#op-2567a737bfca) | jobSaveUsingPOST | 保存调度任务 |
| POST | [`/api/v1/schedule/job/status`](domains/tag-f829325a.md#op-552db596bfb4) | jobStatusUsingPOST | 更新调度任务状态 |
| POST | [`/api/v1/schedule/job/trigger/{id}`](domains/tag-f829325a.md#op-f7b0dfd7af05) | jobTriggerUsingPOST | 手动触发调度任务 |

## 缓存（1）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/cache/clear`](domains/tag-6cdba4aa.md#op-8bc493d5325f) | pageListUsingPOST_4 | 清除缓存 |

## 菜单-指标排序设置（3）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| GET | [`/api/v1/mobile_fuxin/mobileMenuSort/getIndicator`](domains/tag-b8769726.md#op-0f194e058c34) | getIndicatorUsingGET | 根据父级查找子级节点 |
| POST | [`/api/v1/mobile_fuxin/mobileMenuSort/indicatorSort`](domains/tag-b8769726.md#op-fe49a9fd1193) | menuAndIndicatorSortUsingPOST | 菜单or指标排序 |
| GET | [`/api/v1/mobile_fuxin/mobileMenuSort/queryAllIndicatorByFirstMenu`](domains/tag-b8769726.md#op-28d6ab1c9a80) | queryAllIndicatorByFirstMenuUsingGET | 根据一级菜单code查找全部指标 |

## 菜单管理（7）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/sysMenu/add`](domains/tag-d0e839aa.md#op-6f795cf8d289) | addUsingPOST_2 | 添加 |
| POST | [`/api/v1/sysMenu/delete/{ids}`](domains/tag-d0e839aa.md#op-5a4fc1925d15) | deleteUsingPOST_31 | 物理删除 |
| GET | [`/api/v1/sysMenu/detail/{menuId}/{applicationId}/{orgId}`](domains/tag-d0e839aa.md#op-9aa52afb2bda) | detailUsingGET_3 | 单个菜单查询 |
| POST | [`/api/v1/sysMenu/getPermissionUrl`](domains/tag-d0e839aa.md#op-91a312ed0579) | getPlatFormUrlUsingPOST | 获取权限平台授权地址 |
| POST | [`/api/v1/sysMenu/list`](domains/tag-d0e839aa.md#op-70f759b7baf1) | listUsingPOST_5 | 列表查询 |
| POST | [`/api/v1/sysMenu/menuTypes`](domains/tag-d0e839aa.md#op-842c10d43639) | getMenuTypesUsingPOST | 菜单类型 |
| POST | [`/api/v1/sysMenu/modify`](domains/tag-d0e839aa.md#op-df58ef7992cc) | modifyUsingPOST | 修改 |

## 角色管理（4）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/sys/role/delete/{ids}`](domains/tag-3d0d88d5.md#op-3fb73992ead4) | deleteUsingPOST_33 | 删除 |
| GET | [`/api/v1/sys/role/get/{id}`](domains/tag-3d0d88d5.md#op-9f7413b8b50f) | getByIdUsingGET_23 | 获取单个信息 |
| POST | [`/api/v1/sys/role/list`](domains/tag-3d0d88d5.md#op-cf3eca77dbdd) | pageListUsingPOST_33 | 分页查询 |
| POST | [`/api/v1/sys/role/save`](domains/tag-3d0d88d5.md#op-56bd4dccd1e4) | saveUsingPOST_31 | 保存 |

## 语音识别控制接口（1）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/speechRecognizer/upload`](domains/tag-bd257b37.md#op-3a3f076c932b) | uploadUsingPOST | 音频文件上传 |

## 过滤器（6）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/filter/all`](domains/tag-cc81fff5.md#op-215a7868c9d4) | allUsingPOST | 查询所有 |
| POST | [`/api/v1/filter/delete/{ids}`](domains/tag-cc81fff5.md#op-e78d816f4fed) | deleteUsingPOST_12 | 删除 |
| GET | [`/api/v1/filter/get/{id}`](domains/tag-cc81fff5.md#op-b6b783eb8dd7) | getByIdUsingGET_12 | 获取单个信息 |
| GET | [`/api/v1/filter/getByElementId/{elementId}`](domains/tag-cc81fff5.md#op-9b108fd4bf76) | getByElementIdUsingGET | 获取报表/组件过滤器信息 |
| POST | [`/api/v1/filter/list`](domains/tag-cc81fff5.md#op-01615db6bed9) | pageListUsingPOST_14 | 分页查询 |
| POST | [`/api/v1/filter/save`](domains/tag-cc81fff5.md#op-9e536151c04b) | saveUsingPOST_13 | 保存 |

## 过滤条件（6）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/filter/item/delete/{ids}`](domains/tag-dfb8cc20.md#op-9e011fef434f) | deleteUsingPOST_13 | 删除 |
| GET | [`/api/v1/filter/item/get/{id}`](domains/tag-dfb8cc20.md#op-cfb9cd6e0ca8) | getByIdUsingGET_13 | 获取单个信息 |
| POST | [`/api/v1/filter/item/list`](domains/tag-dfb8cc20.md#op-c393df80195f) | listByFilterCodeUsingPOST | 根据过滤器编码分页查询 |
| GET | [`/api/v1/filter/item/list/byFilterId`](domains/tag-dfb8cc20.md#op-d343a29763b5) | listByFilterCodeUsingGET | 根据过滤器编码查询所有条件 |
| GET | [`/api/v1/filter/item/list/{filterId}/{timeOffset}`](domains/tag-dfb8cc20.md#op-d06dff0c93c9) | getElementFilterItemsUsingGET | 根据过滤器编码查询所有条件 |
| POST | [`/api/v1/filter/item/save`](domains/tag-dfb8cc20.md#op-5ead9b454bec) | saveUsingPOST_14 | 保存 |

## 通用页面配置管理（7）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| GET | [`/api/v1/dvPageConfig/context`](domains/tag-45a847d7.md#op-04f359d49bc7) | contextUsingGET | 当前配置管理范围 |
| POST | [`/api/v1/dvPageConfig/delete/{id}`](domains/tag-45a847d7.md#op-18adbbdcd7fe) | deleteUsingPOST_20 | 逻辑删除配置 |
| GET | [`/api/v1/dvPageConfig/get/{id}`](domains/tag-45a847d7.md#op-9b4cf488a3ff) | detailUsingGET | 配置详情 |
| POST | [`/api/v1/dvPageConfig/list`](domains/tag-45a847d7.md#op-ebf93c44f870) | listUsingPOST | 模块节点列表 |
| POST | [`/api/v1/dvPageConfig/save`](domains/tag-45a847d7.md#op-2d476cf8626b) | saveUsingPOST_21 | 保存配置 |
| POST | [`/api/v1/dvPageConfig/sort`](domains/tag-45a847d7.md#op-97907d5a881c) | sortUsingPOST | 同级排序 |
| POST | [`/api/v1/dvPageConfig/status`](domains/tag-45a847d7.md#op-c97a008e5e11) | statusUsingPOST | 配置启停 |

## 钉钉企微服务接口（7）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/mobile_fuxin/ddqv/freeLogin`](domains/tag-2df96696.md#op-51e84453fb69) | freeLoginUsingPOST_2 | 钉钉or企业录微信免密登 |
| GET | [`/api/v1/mobile_fuxin/ddqv/getDdqvIdentifier`](domains/tag-2df96696.md#op-9ab008af87df) | dv_30 | dv:获取ddqv识别号 |
| GET | [`/api/v1/mobile_fuxin/ddqv/getUserIdByQv/{code}`](domains/tag-2df96696.md#op-4fdaa3798f76) | dv_29 | dv:获取企业微信端的userid |
| GET | [`/api/v1/mobile_fuxin/ddqv/getUserIdbyDd/{code}`](domains/tag-2df96696.md#op-7ab95dd72ca1) | dv_31 | dv:钉钉获取userId |
| POST | [`/api/v1/mobile_fuxin/ddqv/ssoLoginFanweiMobileOA`](domains/tag-2df96696.md#op-5a472f6d605b) | ssoLoginFanweiMobileOAUsingPOST | 泛微OA 移动端免密登录 |
| POST | [`/api/v1/mobile_fuxin/ddqv/winexMYfreeLogin`](domains/tag-2df96696.md#op-eff9a720b51e) | winexMYfreeLoginUsingPOST | winexMY免密登录 |
| POST | [`/api/v1/mobile_fuxin/ddqv/winexMYfreeLoginsso`](domains/tag-2df96696.md#op-a9dc3c66565d) | winexMYfreeLoginssoUsingPOST | winexMYsso免密登录 |

## 院区科室信息（2）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/dept/all`](domains/tag-f6c376b0.md#op-69a5ce8afa0f) | deptListUsingPOST | 科室 |
| POST | [`/api/v1/hospital/all`](domains/tag-f6c376b0.md#op-274331a7070d) | hospitalListUsingPOST | 分院 |

## 首页配置（4）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| GET | [`/api/v1/mobile_fuxin/mobileIndexResourceConfig/getThemeTree`](domains/tag-1a6121ee.md#op-8be8af2081ab) | getThemeTreeUsingGET | 查询首页主题树 |
| GET | [`/api/v1/mobile_fuxin/mobileIndexResourceConfig/queryAllList`](domains/tag-1a6121ee.md#op-89eedfc80f8a) | queryAllListUsingGET | 查询所有头部配置 |
| POST | [`/api/v1/mobile_fuxin/mobileIndexResourceConfig/saveHeadConfig`](domains/tag-1a6121ee.md#op-40eed0c52b4f) | saveHeadConfigUsingPOST | 保存首页头部配置 |
| POST | [`/api/v1/mobile_fuxin/mobileIndexResourceConfig/setThemeIcon`](domains/tag-1a6121ee.md#op-3dda61875f53) | setThemeIconUsingPOST | 保存主题图片 |
