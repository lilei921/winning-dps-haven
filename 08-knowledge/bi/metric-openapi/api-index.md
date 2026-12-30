# 接口索引

共 1229 个 HTTP 操作、1223 个路径；按 Swagger 标签列出。

以 `HTTP 方法 + 路径` 定位接口；operationId 用于检索。

## BI-QA通知（1）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/qaNotice/summary`](domains/bi-qa-5ab5aab3.md#op-061a458b46f5) | summaryUsingPOST | 按时间、院区、科室查询并智能汇总QA通知（同科室同类问题至少2条） |

## DVE回调接口（1）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/dve/dveChangeNotice`](domains/dve-1a787423.md#op-b23a8291cb49) | queryMobileMenuUsingPOST_1 | DVE回调接口 |

## DWD最近使用表（4）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/appCaliberTableSourceMapping/delete/{ids}`](domains/dwd-3da32314.md#op-2dee25911269) | dv_130 | dv:删除 |
| GET | [`/api/v1/appIndicator/appCaliberTableSourceMapping/get/{id}`](domains/dwd-3da32314.md#op-28451d5434cf) | dv_131 | dv:获取单个信息 |
| POST | [`/api/v1/appIndicator/appCaliberTableSourceMapping/list`](domains/dwd-3da32314.md#op-1225c292d17d) | dv_132 | dv:分页查询 |
| POST | [`/api/v1/appIndicator/appCaliberTableSourceMapping/save`](domains/dwd-3da32314.md#op-22e9d52a56e6) | dv_133 | dv:保存 |

## DWD模型多口径（6）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/appCaliberTableChildItem/delete/{ids}`](domains/dwd-e6003840.md#op-9ef0cf37f7fe) | dv_94 | dv:删除 |
| GET | [`/api/v1/appIndicator/appCaliberTableChildItem/get/{id}`](domains/dwd-e6003840.md#op-4824bfb4e98e) | dv_95 | dv:获取单个信息 |
| POST | [`/api/v1/appIndicator/appCaliberTableChildItem/list`](domains/dwd-e6003840.md#op-b7b0ac70de29) | dv_96 | dv:分页查询 |
| POST | [`/api/v1/appIndicator/appCaliberTableChildItem/save`](domains/dwd-e6003840.md#op-506f1288347f) | dv_97 | dv:保存 |
| GET | [`/api/v1/appIndicator/appCaliberTableChildItem/updateHdwColumn/{tableType}`](domains/dwd-e6003840.md#op-d1565a984648) | updateHdwColumnUsingGET | 修改hdw字段 |
| GET | [`/api/v1/appIndicator/appCaliberTableChildItem/updateSqlHdwColumn/{tableType}`](domains/dwd-e6003840.md#op-b5b266d8a3cb) | updateSqlHdwColumnUsingGET | 修改Sql配置中的字段 |

## HDW操作（10）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| GET | [`/api/v1/appIndicator/hdw/chainCheckCallBack`](domains/hdw-a44d9b44.md#op-331b83d0f949) | chainCheckCallBackUsingGET | DF链路检测回调接口 |
| POST | [`/api/v1/appIndicator/hdw/getBatchColumns`](domains/hdw-a44d9b44.md#op-e69f0f07a070) | getBatchColumnsUsingPOST | 批量查询HWD表字段信息 |
| GET | [`/api/v1/appIndicator/hdw/getColumns`](domains/hdw-a44d9b44.md#op-12e1397001ae) | getColumnsUsingGET_2 | 查询HWD表字段信息 |
| GET | [`/api/v1/appIndicator/hdw/getTable`](domains/hdw-a44d9b44.md#op-e2e6ee4effe6) | getColumnsUsingGET_1 | 查询HWD表信息 |
| GET | [`/api/v1/appIndicator/hdw/manualUpdate`](domains/hdw-a44d9b44.md#op-6f5ecb22ae8b) | manualUpdateUsingGET | 手动更新-全量-HWD表信息 |
| GET | [`/api/v1/appIndicator/hdw/runDfDeliverChainCheck`](domains/hdw-a44d9b44.md#op-4231bae2fc19) | runDfDeliverChainCheckUsingGET | 调用DF链路检测接口 |
| GET | [`/api/v1/appIndicator/hdw/runSingleDfDeliverChainCheck`](domains/hdw-a44d9b44.md#op-0e3702b1035d) | runSingleDfDeliverChainCheckUsingGET | 调用DF链路检测接口-单个口径 |
| GET | [`/api/v1/appIndicator/hdw/runSingleReportDfDeliverChainCheck`](domains/hdw-a44d9b44.md#op-ec1159a83286) | runSingleReportDfDeliverChainCheckUsingGET | 单个报表口径链路检测接口 |
| GET | [`/api/v1/appIndicator/hdw/updateByTableCode`](domains/hdw-a44d9b44.md#op-730f6ca9f587) | updateByTableCodeUsingGET | 手动更新-某张表字段-HWD表信息 |
| POST | [`/api/v1/appIndicator/hdw/updateCaliberFullLinkData`](domains/hdw-a44d9b44.md#op-79aeab40e0cb) | updateCaliberFullLinkDataUsingPOST | 批量更新口径信息 |

## Odr5x迁移（1）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| GET | [`/api/v1/appIndicator/AppOdr5xTransfer/odr5xIndicatorTransfer`](domains/odr5x-aac1bdc7.md#op-bac5d1e679b0) | odr5xIndicatorTransferUsingGET | Odr5x指标迁移迁移 |

## SQL执行器（3）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/executesql`](domains/sql-ce395637.md#op-a99c30089c5a) | executeUsingPOST_1 | :SQL执行 |
| GET | [`/api/v1/getDevelopFlag`](domains/sql-ce395637.md#op-5f02fdc2e674) | getDevelopFlagUsingGET | 获取develop标志 |
| POST | [`/api/v1/getIndicatorById/{id}`](domains/sql-ce395637.md#op-17836e8756cd) | getIndicatorByIdUsingPOST | :查询指标明细 |

## SQL执行器-sql模型（1）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v2/executesql`](domains/sql-sql-396789e8.md#op-416805332c3d) | executeUsingPOST_2 | :SQL执行 |

## X（52）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appCaliberGenerateAds/delete/{ids}`](domains/x-c032adc1.md#op-4116e653eeac) | dv_40 | dv:删除 |
| GET | [`/api/v1/appCaliberGenerateAds/get/{id}`](domains/x-c032adc1.md#op-1d1d7c27ec10) | dv_41 | dv:获取单个信息 |
| POST | [`/api/v1/appCaliberGenerateAds/list`](domains/x-c032adc1.md#op-2ddce7b1d81b) | dv_42 | dv:分页查询 |
| POST | [`/api/v1/appCaliberGenerateAds/save`](domains/x-c032adc1.md#op-6bf997fa285b) | dv_43 | dv:保存 |
| POST | [`/api/v1/appCaliberGenerateDws/delete/{ids}`](domains/x-c032adc1.md#op-3da0af9ed854) | dv_48 | dv:删除 |
| GET | [`/api/v1/appCaliberGenerateDws/get/{id}`](domains/x-c032adc1.md#op-06c52579b380) | dv_49 | dv:获取单个信息 |
| POST | [`/api/v1/appCaliberGenerateDws/list`](domains/x-c032adc1.md#op-c676c2724367) | dv_50 | dv:分页查询 |
| POST | [`/api/v1/appCaliberGenerateDws/save`](domains/x-c032adc1.md#op-8aa605a5a1f5) | dv_51 | dv:保存 |
| POST | [`/api/v1/appCaliberGenerateDwsCondition/delete/{ids}`](domains/x-c032adc1.md#op-aec9623388a8) | dv_44 | dv:删除 |
| GET | [`/api/v1/appCaliberGenerateDwsCondition/get/{id}`](domains/x-c032adc1.md#op-ae4dbabbe9b4) | dv_45 | dv:获取单个信息 |
| POST | [`/api/v1/appCaliberGenerateDwsCondition/list`](domains/x-c032adc1.md#op-a03c0a2f0554) | dv_46 | dv:分页查询 |
| POST | [`/api/v1/appCaliberGenerateDwsCondition/save`](domains/x-c032adc1.md#op-2a121782bbb9) | dv_47 | dv:保存 |
| POST | [`/api/v1/appCaliberGenerateDwsHdw/delete/{ids}`](domains/x-c032adc1.md#op-d6b338377304) | dv_52 | dv:删除 |
| GET | [`/api/v1/appCaliberGenerateDwsHdw/get/{id}`](domains/x-c032adc1.md#op-980d6f5ecccc) | dv_53 | dv:获取单个信息 |
| POST | [`/api/v1/appCaliberGenerateDwsHdw/list`](domains/x-c032adc1.md#op-6e4a0fa3feb4) | dv_54 | dv:分页查询 |
| POST | [`/api/v1/appCaliberGenerateDwsHdw/save`](domains/x-c032adc1.md#op-26dc2d1048c9) | dv_55 | dv:保存 |
| POST | [`/api/v1/appCaliberGenerateDwsOds/delete/{ids}`](domains/x-c032adc1.md#op-81ee9a45b042) | dv_56 | dv:删除 |
| GET | [`/api/v1/appCaliberGenerateDwsOds/get/{id}`](domains/x-c032adc1.md#op-ab6fb52d9016) | dv_57 | dv:获取单个信息 |
| POST | [`/api/v1/appCaliberGenerateDwsOds/list`](domains/x-c032adc1.md#op-81af85166f6e) | dv_58 | dv:分页查询 |
| POST | [`/api/v1/appCaliberGenerateDwsOds/save`](domains/x-c032adc1.md#op-0a283e3d748f) | dv_59 | dv:保存 |
| POST | [`/api/v1/appIndicator/appBloodColumnFromRelation/delete/{ids}`](domains/x-c032adc1.md#op-57f80715d52c) | dv_16 | dv:删除 |
| GET | [`/api/v1/appIndicator/appBloodColumnFromRelation/get/{id}`](domains/x-c032adc1.md#op-e72bc940c492) | dv_17 | dv:获取单个信息 |
| POST | [`/api/v1/appIndicator/appBloodColumnFromRelation/list`](domains/x-c032adc1.md#op-2f3d064c8cd6) | dv_18 | dv:分页查询 |
| POST | [`/api/v1/appIndicator/appBloodColumnFromRelation/save`](domains/x-c032adc1.md#op-9138d9c7f590) | dv_19 | dv:保存 |
| POST | [`/api/v1/appIndicator/appBloodColumnWhereRelation/delete/{ids}`](domains/x-c032adc1.md#op-8830e924c354) | dv_24 | dv:删除 |
| GET | [`/api/v1/appIndicator/appBloodColumnWhereRelation/get/{id}`](domains/x-c032adc1.md#op-8e1e85726edb) | dv_25 | dv:获取单个信息 |
| POST | [`/api/v1/appIndicator/appBloodColumnWhereRelation/list`](domains/x-c032adc1.md#op-eb4a50e70f8f) | dv_26 | dv:分页查询 |
| POST | [`/api/v1/appIndicator/appBloodColumnWhereRelation/save`](domains/x-c032adc1.md#op-a63a02dac1ed) | dv_27 | dv:保存 |
| POST | [`/api/v1/appIndicator/appCaliberPublicLog/delete/{ids}`](domains/x-c032adc1.md#op-33256bb57e65) | dv_75 | dv:删除 |
| GET | [`/api/v1/appIndicator/appCaliberPublicLog/get/{id}`](domains/x-c032adc1.md#op-3b2d28cb059b) | dv_76 | dv:获取单个信息 |
| POST | [`/api/v1/appIndicator/appCaliberPublicLog/list`](domains/x-c032adc1.md#op-61a090684b89) | dv_77 | dv:分页查询 |
| POST | [`/api/v1/appIndicator/appCaliberPublicLog/save`](domains/x-c032adc1.md#op-9ad0171a42f1) | dv_78 | dv:保存 |
| POST | [`/api/v1/appIndicator/appCaliberTableColumnLog/delete/{ids}`](domains/x-c032adc1.md#op-b7fa2bc564d3) | dv_102 | dv:删除 |
| GET | [`/api/v1/appIndicator/appCaliberTableColumnLog/get/{id}`](domains/x-c032adc1.md#op-be4f89d15f99) | dv_103 | dv:获取单个信息 |
| POST | [`/api/v1/appIndicator/appCaliberTableColumnLog/list`](domains/x-c032adc1.md#op-93ec980a26cb) | dv_104 | dv:分页查询 |
| POST | [`/api/v1/appIndicator/appCaliberTableColumnLog/save`](domains/x-c032adc1.md#op-c9306dc55d88) | dv_105 | dv:保存 |
| POST | [`/api/v1/appIndicator/appCaliberTableLog/delete/{ids}`](domains/x-c032adc1.md#op-5ecf8830a744) | dv_119 | dv:删除 |
| GET | [`/api/v1/appIndicator/appCaliberTableLog/get/{id}`](domains/x-c032adc1.md#op-bd1e1bbb9815) | dv_120 | dv:获取单个信息 |
| POST | [`/api/v1/appIndicator/appCaliberTableLog/list`](domains/x-c032adc1.md#op-72c7c9463aa9) | dv_121 | dv:分页查询 |
| POST | [`/api/v1/appIndicator/appCaliberTableLog/save`](domains/x-c032adc1.md#op-5682202b5881) | dv_122 | dv:保存 |
| POST | [`/api/v1/appIndicator/appDeliverMenuProgress/delete/{ids}`](domains/x-c032adc1.md#op-ff38cd96f373) | dv_243 | dv:删除 |
| GET | [`/api/v1/appIndicator/appDeliverMenuProgress/get/{id}`](domains/x-c032adc1.md#op-9c84c0217f26) | dv_244 | dv:获取单个信息 |
| POST | [`/api/v1/appIndicator/appDeliverMenuProgress/list`](domains/x-c032adc1.md#op-7f11fa5c5cc1) | dv_245 | dv:分页查询 |
| POST | [`/api/v1/appIndicator/appDeliverMenuProgress/save`](domains/x-c032adc1.md#op-2c9500e37654) | dv_246 | dv:保存 |
| POST | [`/api/v1/appQiDeptValueM/delete/{ids}`](domains/x-c032adc1.md#op-d245eff8c82d) | dv_392 | dv:删除 |
| GET | [`/api/v1/appQiDeptValueM/get/{id}`](domains/x-c032adc1.md#op-82b961e434f5) | dv_393 | dv:获取单个信息 |
| POST | [`/api/v1/appQiDeptValueM/list`](domains/x-c032adc1.md#op-179b54021d14) | dv_394 | dv:分页查询 |
| POST | [`/api/v1/appQiDeptValueM/save`](domains/x-c032adc1.md#op-51f50675f8d7) | dv_395 | dv:保存 |
| POST | [`/api/v1/appQiHospitalValueM/delete/{ids}`](domains/x-c032adc1.md#op-1cf3b2de30ac) | dv_397 | dv:删除 |
| GET | [`/api/v1/appQiHospitalValueM/get/{id}`](domains/x-c032adc1.md#op-f175e015a63b) | dv_398 | dv:获取单个信息 |
| POST | [`/api/v1/appQiHospitalValueM/list`](domains/x-c032adc1.md#op-ffa24035d62c) | dv_399 | dv:分页查询 |
| POST | [`/api/v1/appQiHospitalValueM/save`](domains/x-c032adc1.md#op-f44b5c212faf) | dv_400 | dv:保存 |

## ads层处理接口（34）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| GET | [`/api/v1/appIndicator/adsHandler/batchSync/ads`](domains/ads-48b77972.md#op-f25a23b93b8e) | batchSyncAdsUsingGET | 根据table子项id - 批量同步接口 |
| GET | [`/api/v1/appIndicator/adsHandler/delete/{id}`](domains/ads-48b77972.md#op-4dbb7f8bdbe4) | deleteUsingGET | 删除ADS表子节点 |
| GET | [`/api/v1/appIndicator/adsHandler/deleteColumn`](domains/ads-48b77972.md#op-27e52fab54a7) | deleteColumnUsingGET | 删除列 |
| GET | [`/api/v1/appIndicator/adsHandler/deleteTable`](domains/ads-48b77972.md#op-a38c70263406) | deleteTableUsingGET | 删除表 |
| GET | [`/api/v1/appIndicator/adsHandler/getAdsFromTable`](domains/ads-48b77972.md#op-360909a368c3) | getTableAndCaliberPublicUsingGET | 查询表，1hdw&dwd&temp&dim&caliberPublic |
| GET | [`/api/v1/appIndicator/adsHandler/getMultiOrgIncrementSql`](domains/ads-48b77972.md#op-178d59457405) | getMultiOrgIncrementSqlUsingGET | 查询最后一步增量sql |
| POST | [`/api/v1/appIndicator/adsHandler/multiOrg/initMultiOrgTableColumn`](domains/ads-48b77972.md#op-e435228cabb1) | initMultiOrgTableColumnUsingPOST | ads多机构-拖表初始化所有列 |
| POST | [`/api/v1/appIndicator/adsHandler/multiOrg/saveTableColumn`](domains/ads-48b77972.md#op-03aad1405751) | saveMultiOrgTableColumnUsingPOST | dws多机构保存列 |
| GET | [`/api/v1/appIndicator/adsHandler/previewChildItemSql`](domains/ads-48b77972.md#op-ba869fb319d2) | previewChildItemSqlUsingGET | 预览表节点sql |
| GET | [`/api/v1/appIndicator/adsHandler/previewCreateSql`](domains/ads-48b77972.md#op-27d6911bd391) | previewCreateSqlUsingGET | 预览创建表sql |
| GET | [`/api/v1/appIndicator/adsHandler/previewEtlSql`](domains/ads-48b77972.md#op-b9d020432936) | previewEtlSqlUsingGET | 预览抽取sql |
| GET | [`/api/v1/appIndicator/adsHandler/previewLastStepEtlSql`](domains/ads-48b77972.md#op-4c269183f6bd) | previewLastStepEtlSqlUsingGET | 预览最后一步抽取sql |
| GET | [`/api/v1/appIndicator/adsHandler/previewTempEtlSql`](domains/ads-48b77972.md#op-4b48ee9c3613) | previewTempEtlSqlUsingGET | 多机构-预览临时表抽取sql |
| GET | [`/api/v1/appIndicator/adsHandler/queryAdsTableChild`](domains/ads-48b77972.md#op-baa87aea0ec6) | queryAdsTableChildUsingGET | 查询ADS表子节点 |
| GET | [`/api/v1/appIndicator/adsHandler/queryAdsTableChildItem`](domains/ads-48b77972.md#op-7379ac44391c) | queryAdsTableChildItemUsingGET | 查询子节点详情 |
| GET | [`/api/v1/appIndicator/adsHandler/queryRecentlyTempTable`](domains/ads-48b77972.md#op-94fcb4ca70d6) | queryRecentlyTempTableUsingGET | 查询ADS最近使用的临时表 |
| GET | [`/api/v1/appIndicator/adsHandler/queryStepTableItem`](domains/ads-48b77972.md#op-ba01b3a2f12b) | queryStepTableItemUsingGET | 查询节点中的步骤详情 |
| GET | [`/api/v1/appIndicator/adsHandler/queryTableColumnDetail`](domains/ads-48b77972.md#op-a4a059a48da6) | queryTableColumnDetailUsingGET | 查询列详情 |
| GET | [`/api/v1/appIndicator/adsHandler/queryTableFromCondition`](domains/ads-48b77972.md#op-c6d2367b7c3f) | queryTableFromConditionUsingGET | 查询from和where配置 |
| GET | [`/api/v1/appIndicator/adsHandler/queryTableIndex`](domains/ads-48b77972.md#op-7614364c359f) | queryTableIndexUsingGET | 获取表索引 |
| GET | [`/api/v1/appIndicator/adsHandler/queryTableInfo`](domains/ads-48b77972.md#op-acd15c8dda50) | queryTableInfoUsingGET | 查询表详情 |
| POST | [`/api/v1/appIndicator/adsHandler/queryTablelist`](domains/ads-48b77972.md#op-083f907adafa) | queryTablelistUsingPOST | 分页查询 |
| POST | [`/api/v1/appIndicator/adsHandler/saveMultiOrgIncrementSql`](domains/ads-48b77972.md#op-cf7df6480b14) | saveMultiOrgIncrementSqlUsingPOST | 保存最后一步增量sql |
| POST | [`/api/v1/appIndicator/adsHandler/saveStepTableInfo`](domains/ads-48b77972.md#op-de09ef6f0d5a) | saveStepTableInfoUsingPOST | 保存步骤中的表 |
| POST | [`/api/v1/appIndicator/adsHandler/saveTable`](domains/ads-48b77972.md#op-07a96dcea43c) | saveTableUsingPOST | 保存表 |
| POST | [`/api/v1/appIndicator/adsHandler/saveTableChildItem`](domains/ads-48b77972.md#op-219c91bb8827) | saveTableChildItemUsingPOST | 保存ADS表子节点 |
| POST | [`/api/v1/appIndicator/adsHandler/saveTableColumn`](domains/ads-48b77972.md#op-9fc255da9022) | saveTableColumnUsingPOST | 保存列 |
| POST | [`/api/v1/appIndicator/adsHandler/saveTempTableIndex`](domains/ads-48b77972.md#op-f7748e8b7501) | saveTempTableIndexUsingPOST | 保存临时表索引 |
| POST | [`/api/v1/appIndicator/adsHandler/sortColumn`](domains/ads-48b77972.md#op-c0377477ac03) | sortColumnUsingPOST | 列排序 |
| GET | [`/api/v1/appIndicator/adsHandler/sync`](domains/ads-48b77972.md#op-1953546a2e02) | generateUsingGET | 同步表结构 |
| GET | [`/api/v1/appIndicator/adsHandler/syncLastStepSql`](domains/ads-48b77972.md#op-18eb755b5859) | syncLastStepSqlUsingGET | 同步ads最后步骤 |
| GET | [`/api/v1/appIndicator/adsHandler/syncTemplSql`](domains/ads-48b77972.md#op-416038aa177a) | syncTemplSqlUsingGET | 同步ads临时表步骤 |
| POST | [`/api/v1/appIndicator/adsHandler/updateChildEnable`](domains/ads-48b77972.md#op-86dc654cfe55) | updateChildEnableUsingPOST | 启用或者停用子项 |
| GET | [`/api/v1/appIndicator/adsHandler/updatePrimaryKey`](domains/ads-48b77972.md#op-5edde6af9fae) | updatePrimaryKeyUsingGET | 设置主键 |

## dim层处理接口（31）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| GET | [`/api/v1/appIndicator/dimHandler/delete/{id}`](domains/dim-06eb7b39.md#op-2e8aa04c101e) | getByIdUsingGET_10 | 删除DWD表子节点 |
| GET | [`/api/v1/appIndicator/dimHandler/deleteColumn`](domains/dim-06eb7b39.md#op-b3e466b7ead5) | deleteColumnUsingGET_1 | 删除列 |
| GET | [`/api/v1/appIndicator/dimHandler/deleteTable`](domains/dim-06eb7b39.md#op-132c20969170) | deleteTableUsingGET_1 | 删除表 |
| GET | [`/api/v1/appIndicator/dimHandler/getHdwFromTable`](domains/dim-06eb7b39.md#op-115537423d78) | getTableAndCaliberPublicUsingGET_2 | 查询表，1hdw、2temp&dim&caliberPublic |
| GET | [`/api/v1/appIndicator/dimHandler/getIncrementSql`](domains/dim-06eb7b39.md#op-ffbb2df79b44) | getIncrementSqlUsingGET | 查询增量sql |
| GET | [`/api/v1/appIndicator/dimHandler/previewChildItemSql`](domains/dim-06eb7b39.md#op-f12977ba1da1) | previewChildItemSqlUsingGET_1 | 预览表节点sql |
| GET | [`/api/v1/appIndicator/dimHandler/previewCreateSql`](domains/dim-06eb7b39.md#op-5000e932ff39) | previewCreateSqlUsingGET_1 | 预览创建表sql |
| GET | [`/api/v1/appIndicator/dimHandler/previewEtlSql`](domains/dim-06eb7b39.md#op-153e9030ce12) | previewEtlSqlUsingGET_1 | 预览临时表抽取sql |
| GET | [`/api/v1/appIndicator/dimHandler/previewLastStepEtlSql`](domains/dim-06eb7b39.md#op-42c54a5aa235) | previewLastStepEtlSqlUsingGET_1 | 预览最后一步抽取sql |
| GET | [`/api/v1/appIndicator/dimHandler/queryDimTableChild`](domains/dim-06eb7b39.md#op-06801641ea1e) | queryDwdTableChildUsingGET | 查询DWD表子节点 |
| GET | [`/api/v1/appIndicator/dimHandler/queryDimTableChildItem`](domains/dim-06eb7b39.md#op-ff841640db41) | queryDimTableChildItemUsingGET | 查询子节点详情 |
| GET | [`/api/v1/appIndicator/dimHandler/queryHdwTableColumn`](domains/dim-06eb7b39.md#op-c568dad7209c) | queryHdwTableColumnUsingGET | 根据表名查询HDW字段信息 |
| GET | [`/api/v1/appIndicator/dimHandler/queryHdwTableTree`](domains/dim-06eb7b39.md#op-92a9ee7aa387) | queryHdwTableTreeUsingGET | 查询HDW分组和表结构树 |
| GET | [`/api/v1/appIndicator/dimHandler/queryRecentlyTempTable`](domains/dim-06eb7b39.md#op-c4a456b0624b) | queryRecentlyTempTableUsingGET_1 | 查询Dim最近使用的临时表 |
| GET | [`/api/v1/appIndicator/dimHandler/queryStepTableItem`](domains/dim-06eb7b39.md#op-9711abee80ad) | queryStepTableItemUsingGET_1 | 查询节点中的步骤详情 |
| GET | [`/api/v1/appIndicator/dimHandler/queryTableColumnDetail`](domains/dim-06eb7b39.md#op-05151409bf61) | queryTableColumnDetailUsingGET_1 | 查询列详情 |
| GET | [`/api/v1/appIndicator/dimHandler/queryTableFromCondition`](domains/dim-06eb7b39.md#op-e8637863e6e2) | queryTableFromConditionUsingGET_2 | 查询from和where配置 |
| GET | [`/api/v1/appIndicator/dimHandler/queryTableIndex`](domains/dim-06eb7b39.md#op-1acdccb2d1f6) | queryTableIndexUsingGET_1 | 获取表索引 |
| GET | [`/api/v1/appIndicator/dimHandler/queryTableInfo`](domains/dim-06eb7b39.md#op-4cb078f21c06) | queryTableInfoUsingGET_1 | 查询表详情 |
| POST | [`/api/v1/appIndicator/dimHandler/queryTablelist`](domains/dim-06eb7b39.md#op-1166e84ac543) | queryTablelistUsingPOST_1 | 分页查询 |
| POST | [`/api/v1/appIndicator/dimHandler/saveIncrementSql`](domains/dim-06eb7b39.md#op-24b3997d916e) | saveIncrementSqlUsingPOST | 保存增量sql |
| POST | [`/api/v1/appIndicator/dimHandler/saveStepTableInfo`](domains/dim-06eb7b39.md#op-982614c50d3a) | saveStepTableInfoUsingPOST_1 | 保存步骤中的表 |
| POST | [`/api/v1/appIndicator/dimHandler/saveTable`](domains/dim-06eb7b39.md#op-df71d073139d) | saveTableUsingPOST_1 | 保存表 |
| POST | [`/api/v1/appIndicator/dimHandler/saveTableChildItem`](domains/dim-06eb7b39.md#op-5d29de233723) | saveTableChildItemUsingPOST_1 | 保存DWD表子节点 |
| POST | [`/api/v1/appIndicator/dimHandler/saveTableColumn`](domains/dim-06eb7b39.md#op-be8a4e201501) | saveTableColumnUsingPOST_1 | 保存列 |
| POST | [`/api/v1/appIndicator/dimHandler/saveTempTableIndex`](domains/dim-06eb7b39.md#op-870d1c56ebda) | saveTempTableIndexUsingPOST_2 | 保存临时表索引 |
| POST | [`/api/v1/appIndicator/dimHandler/sortColumn`](domains/dim-06eb7b39.md#op-b0d8592595f9) | sortColumnUsingPOST_1 | 列排序 |
| GET | [`/api/v1/appIndicator/dimHandler/syncLastStepSql`](domains/dim-06eb7b39.md#op-6a59af957380) | syncLastStepSqlUsingGET_1 | 同步dwd最后步骤 |
| GET | [`/api/v1/appIndicator/dimHandler/syncTemplSql`](domains/dim-06eb7b39.md#op-28d55ea4400f) | syncTemplSqlUsingGET_1 | 同步dwd临时表步骤 |
| POST | [`/api/v1/appIndicator/dimHandler/updateChildEnable`](domains/dim-06eb7b39.md#op-052e244eae69) | updateChildEnableUsingPOST_1 | 启用或者停用子项 |
| GET | [`/api/v1/appIndicator/dimHandler/updatePrimaryKey`](domains/dim-06eb7b39.md#op-698daa865610) | updatePrimaryKeyUsingGET_1 | 设置主键 |

## dwd层处理接口（31）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| GET | [`/api/v1/appIndicator/dwdHandler/delete/{id}`](domains/dwd-f4199eb4.md#op-837a46b94866) | deleteUsingGET_5 | 删除DWD表子节点 |
| GET | [`/api/v1/appIndicator/dwdHandler/deleteColumn`](domains/dwd-f4199eb4.md#op-f8d8712288d9) | deleteColumnUsingGET_2 | 删除列 |
| GET | [`/api/v1/appIndicator/dwdHandler/deleteTable`](domains/dwd-f4199eb4.md#op-7e6e5c2f6c3e) | deleteTableUsingGET_2 | 删除表 |
| GET | [`/api/v1/appIndicator/dwdHandler/getHdwFromTable`](domains/dwd-f4199eb4.md#op-3f06792811c9) | getTableAndCaliberPublicUsingGET_3 | 查询表，1hdw、2temp&dim&caliberPublic |
| GET | [`/api/v1/appIndicator/dwdHandler/getIncrementSql`](domains/dwd-f4199eb4.md#op-45ac8e202a87) | getIncrementSqlUsingGET_1 | 查询增量sql |
| GET | [`/api/v1/appIndicator/dwdHandler/previewChildItemSql`](domains/dwd-f4199eb4.md#op-bcabef9f50a1) | previewChildItemSqlUsingGET_2 | 预览表节点sql |
| GET | [`/api/v1/appIndicator/dwdHandler/previewCreateSql`](domains/dwd-f4199eb4.md#op-d1dd7507ad6a) | previewCreateSqlUsingGET_2 | 预览创建表sql |
| GET | [`/api/v1/appIndicator/dwdHandler/previewEtlSql`](domains/dwd-f4199eb4.md#op-3fbc58a14ffe) | previewEtlSqlUsingGET_2 | 预览临时表抽取sql |
| GET | [`/api/v1/appIndicator/dwdHandler/previewLastStepEtlSql`](domains/dwd-f4199eb4.md#op-1770b966080f) | previewLastStepEtlSqlUsingGET_2 | 预览最后一步抽取sql |
| GET | [`/api/v1/appIndicator/dwdHandler/queryDwdTableChild`](domains/dwd-f4199eb4.md#op-5ed9e5c08e7f) | queryDwdTableChildUsingGET_1 | 查询DWD表子节点 |
| GET | [`/api/v1/appIndicator/dwdHandler/queryDwdTableChildItem`](domains/dwd-f4199eb4.md#op-fcb9b13c0cd5) | queryDwdTableChildItemUsingGET | 查询子节点详情 |
| GET | [`/api/v1/appIndicator/dwdHandler/queryHdwTableColumn`](domains/dwd-f4199eb4.md#op-1718e550aea9) | queryHdwTableColumnUsingGET_1 | 根据表名查询HDW字段信息 |
| GET | [`/api/v1/appIndicator/dwdHandler/queryHdwTableTree`](domains/dwd-f4199eb4.md#op-cea494fb2335) | queryHdwTableTreeUsingGET_1 | 查询HDW分组和表结构树 |
| GET | [`/api/v1/appIndicator/dwdHandler/queryRecentlyTempTable`](domains/dwd-f4199eb4.md#op-b36d2d0a1149) | queryRecentlyTempTableUsingGET_2 | 查询DWD最近使用的临时表 |
| GET | [`/api/v1/appIndicator/dwdHandler/queryStepTableItem`](domains/dwd-f4199eb4.md#op-6df6ea3b68b4) | queryStepTableItemUsingGET_2 | 查询节点中的步骤详情 |
| GET | [`/api/v1/appIndicator/dwdHandler/queryTableColumnDetail`](domains/dwd-f4199eb4.md#op-98b9f3506372) | queryTableColumnDetailUsingGET_2 | 查询列详情 |
| GET | [`/api/v1/appIndicator/dwdHandler/queryTableFromCondition`](domains/dwd-f4199eb4.md#op-0237ce36c445) | queryTableFromConditionUsingGET_3 | 查询from和where配置 |
| GET | [`/api/v1/appIndicator/dwdHandler/queryTableIndex`](domains/dwd-f4199eb4.md#op-a66bd98a0a03) | queryTableIndexUsingGET_2 | 获取表索引 |
| GET | [`/api/v1/appIndicator/dwdHandler/queryTableInfo`](domains/dwd-f4199eb4.md#op-406bc310eeb3) | queryTableInfoUsingGET_2 | 查询表详情 |
| POST | [`/api/v1/appIndicator/dwdHandler/queryTablelist`](domains/dwd-f4199eb4.md#op-c652e2586cac) | queryTablelistUsingPOST_2 | 分页查询 |
| POST | [`/api/v1/appIndicator/dwdHandler/saveIncrementSql`](domains/dwd-f4199eb4.md#op-7f6a81e35a09) | saveIncrementSqlUsingPOST_1 | 保存增量sql |
| POST | [`/api/v1/appIndicator/dwdHandler/saveStepTableInfo`](domains/dwd-f4199eb4.md#op-355ecad3802b) | saveStepTableInfoUsingPOST_2 | 保存步骤中的表 |
| POST | [`/api/v1/appIndicator/dwdHandler/saveTable`](domains/dwd-f4199eb4.md#op-a9ce5116cbb8) | saveTableUsingPOST_2 | 保存表 |
| POST | [`/api/v1/appIndicator/dwdHandler/saveTableChildItem`](domains/dwd-f4199eb4.md#op-d6c255ddeefe) | saveTableChildItemUsingPOST_2 | 保存DWD表子节点 |
| POST | [`/api/v1/appIndicator/dwdHandler/saveTableColumn`](domains/dwd-f4199eb4.md#op-15fbae8fdccc) | saveTableColumnUsingPOST_2 | 保存列 |
| POST | [`/api/v1/appIndicator/dwdHandler/saveTempTableIndex`](domains/dwd-f4199eb4.md#op-ecaa33577f39) | saveTempTableIndexUsingPOST_3 | 保存临时表索引 |
| POST | [`/api/v1/appIndicator/dwdHandler/sortColumn`](domains/dwd-f4199eb4.md#op-e60abedeed8f) | sortColumnUsingPOST_2 | 列排序 |
| GET | [`/api/v1/appIndicator/dwdHandler/syncLastStepSql`](domains/dwd-f4199eb4.md#op-e320cd97d017) | syncLastStepSqlUsingGET_2 | 同步dwd最后步骤 |
| GET | [`/api/v1/appIndicator/dwdHandler/syncTemplSql`](domains/dwd-f4199eb4.md#op-9941f80abb37) | syncTemplSqlUsingGET_2 | 同步dwd临时表步骤 |
| POST | [`/api/v1/appIndicator/dwdHandler/updateChildEnable`](domains/dwd-f4199eb4.md#op-7a3b22138289) | updateChildEnableUsingPOST_2 | 启用或者停用子项 |
| GET | [`/api/v1/appIndicator/dwdHandler/updatePrimaryKey`](domains/dwd-f4199eb4.md#op-6c4d580ff3c2) | updatePrimaryKeyUsingGET_2 | 设置主键 |

## dws层处理-工具（1）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| GET | [`/api/v1/appIndicator/dwsTools/syncTemplSql`](domains/dws-061f15d6.md#op-0479a528ef62) | syncTemplSqlUsingGET_4 | 批量-同步临时表步骤 |

## dws层处理接口（39）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| GET | [`/api/v1/appIndicator/dwsHandler/batchSync/dws`](domains/dws-ac45889b.md#op-2ceb527f174d) | batchSyncDwsUsingGET | 根据table子项id - 批量同步接口 |
| GET | [`/api/v1/appIndicator/dwsHandler/delete/{id}`](domains/dws-ac45889b.md#op-045fec62801d) | deleteUsingGET_6 | 删除DWS表子节点 |
| GET | [`/api/v1/appIndicator/dwsHandler/deleteColumn`](domains/dws-ac45889b.md#op-e24c287ee0ed) | deleteColumnUsingGET_3 | 删除列 |
| GET | [`/api/v1/appIndicator/dwsHandler/deleteTable`](domains/dws-ac45889b.md#op-ffe24c7fa271) | deleteTableUsingGET_3 | 删除表 |
| GET | [`/api/v1/appIndicator/dwsHandler/getDwsFromTable`](domains/dws-ac45889b.md#op-08f6c72ce5d4) | getTableAndCaliberPublicUsingGET_4 | 查询表，1hdw&dwd&temp&dim&caliberPublic |
| GET | [`/api/v1/appIndicator/dwsHandler/getIncrementSql`](domains/dws-ac45889b.md#op-eb8da4b8021f) | getIncrementSqlUsingGET_2 | 查询增量sql |
| GET | [`/api/v1/appIndicator/dwsHandler/getMultiOrgIncrementSql`](domains/dws-ac45889b.md#op-f574681cee38) | getMultiOrgIncrementSqlUsingGET_1 | 查询最后一步增量sql |
| GET | [`/api/v1/appIndicator/dwsHandler/handleDwsSeqNoDuplicateData`](domains/dws-ac45889b.md#op-9cbed8f52350) | handleDwsSeqNoDuplicateDataUsingGET | 处理dws中seqNo重复的数据,重新同步 |
| POST | [`/api/v1/appIndicator/dwsHandler/multiOrg/initMultiOrgTableColumn`](domains/dws-ac45889b.md#op-df72ace1b190) | initMultiOrgTableColumnUsingPOST_1 | dws多机构-拖表初始化所有列 |
| POST | [`/api/v1/appIndicator/dwsHandler/multiOrg/saveTableColumn`](domains/dws-ac45889b.md#op-e2de24e65076) | saveMultiOrgTableColumnUsingPOST_1 | dws多机构保存列 |
| GET | [`/api/v1/appIndicator/dwsHandler/previewChildItemSql`](domains/dws-ac45889b.md#op-64616577a3a4) | previewChildItemSqlUsingGET_3 | 预览表节点sql |
| GET | [`/api/v1/appIndicator/dwsHandler/previewCreateSql`](domains/dws-ac45889b.md#op-67d0b851d82c) | previewCreateSqlUsingGET_3 | 预览创建表sql |
| GET | [`/api/v1/appIndicator/dwsHandler/previewEtlSql`](domains/dws-ac45889b.md#op-d0d89c4bbcc4) | previewEtlSqlUsingGET_3 | 预览抽取sql |
| GET | [`/api/v1/appIndicator/dwsHandler/previewLastStepEtlSql`](domains/dws-ac45889b.md#op-a117aba51d03) | previewLastStepEtlSqlUsingGET_3 | 预览最后一步抽取sql |
| GET | [`/api/v1/appIndicator/dwsHandler/previewTempEtlSql`](domains/dws-ac45889b.md#op-0cfd6cf65c2b) | previewTempEtlSqlUsingGET_1 | 多机构-预览临时表抽取sql |
| GET | [`/api/v1/appIndicator/dwsHandler/queryDwsTableChild`](domains/dws-ac45889b.md#op-0f45c2a77283) | queryDwdTableChildUsingGET_2 | 查询DWS表子节点 |
| GET | [`/api/v1/appIndicator/dwsHandler/queryDwsTableChildItem`](domains/dws-ac45889b.md#op-364857d4d3c7) | queryDwsTableChildItemUsingGET | 查询子节点详情 |
| GET | [`/api/v1/appIndicator/dwsHandler/queryRecentlyTempTable`](domains/dws-ac45889b.md#op-806527c2067f) | queryRecentlyTempTableUsingGET_3 | 查询DWS最近使用的临时表 |
| GET | [`/api/v1/appIndicator/dwsHandler/queryStepTableItem`](domains/dws-ac45889b.md#op-e1a3f67a8089) | queryStepTableItemUsingGET_3 | 查询节点中的步骤详情 |
| GET | [`/api/v1/appIndicator/dwsHandler/queryTableColumnDetail`](domains/dws-ac45889b.md#op-83e1a6ba3dd2) | queryTableColumnDetailUsingGET_3 | 查询列详情 |
| GET | [`/api/v1/appIndicator/dwsHandler/queryTableFromCondition`](domains/dws-ac45889b.md#op-8a7d5d9ef114) | queryTableFromConditionUsingGET_4 | 查询from和where配置 |
| GET | [`/api/v1/appIndicator/dwsHandler/queryTableIndex`](domains/dws-ac45889b.md#op-edecbc0a2f89) | queryTableIndexUsingGET_3 | 获取表索引 |
| GET | [`/api/v1/appIndicator/dwsHandler/queryTableInfo`](domains/dws-ac45889b.md#op-0529644c9271) | queryTableInfoUsingGET_3 | 查询表详情 |
| POST | [`/api/v1/appIndicator/dwsHandler/queryTablelist`](domains/dws-ac45889b.md#op-b899cb12979a) | queryTablelistUsingPOST_3 | 分页查询 |
| POST | [`/api/v1/appIndicator/dwsHandler/saveIncrementSql`](domains/dws-ac45889b.md#op-3f73a6e19be9) | saveIncrementSqlUsingPOST_2 | 保存增量sql |
| POST | [`/api/v1/appIndicator/dwsHandler/saveMultiOrgIncrementSql`](domains/dws-ac45889b.md#op-141f9672b56f) | saveMultiOrgIncrementSqlUsingPOST_1 | 保存最后一步增量sql |
| POST | [`/api/v1/appIndicator/dwsHandler/saveStepTableInfo`](domains/dws-ac45889b.md#op-96bc66ffe376) | saveStepTableInfoUsingPOST_3 | 保存步骤中的表 |
| POST | [`/api/v1/appIndicator/dwsHandler/saveTable`](domains/dws-ac45889b.md#op-3951542111e8) | saveTableUsingPOST_3 | 保存表 |
| POST | [`/api/v1/appIndicator/dwsHandler/saveTableChildItem`](domains/dws-ac45889b.md#op-be0c58e5be7d) | saveTableChildItemUsingPOST_3 | 保存DWS表子节点 |
| POST | [`/api/v1/appIndicator/dwsHandler/saveTableColumn`](domains/dws-ac45889b.md#op-cd80abd34dfc) | saveTableColumnUsingPOST_3 | 保存列 |
| POST | [`/api/v1/appIndicator/dwsHandler/saveTempTableIndex`](domains/dws-ac45889b.md#op-8aca4aa49553) | saveTempTableIndexUsingPOST_4 | 保存临时表索引 |
| POST | [`/api/v1/appIndicator/dwsHandler/sortColumn`](domains/dws-ac45889b.md#op-0732b8d5ddb4) | sortColumnUsingPOST_3 | 列排序 |
| GET | [`/api/v1/appIndicator/dwsHandler/sync`](domains/dws-ac45889b.md#op-498c0dfa9e60) | generateUsingGET_1 | 同步表结构 |
| GET | [`/api/v1/appIndicator/dwsHandler/syncAllChildItemSql`](domains/dws-ac45889b.md#op-bbd9bc84580c) | syncAllChildItemSqlUsingGET | syncAllChildItemSql |
| GET | [`/api/v1/appIndicator/dwsHandler/syncAllDwsAdsChildItemSql`](domains/dws-ac45889b.md#op-9fe6760b0119) | syncAllDwsAdsChildItemSqlUsingGET | syncAllDwsAdsChildItemSql |
| GET | [`/api/v1/appIndicator/dwsHandler/syncLastStepSql`](domains/dws-ac45889b.md#op-67c47a91c5c1) | syncLastStepSqlUsingGET_3 | 同步dws最后步骤 |
| GET | [`/api/v1/appIndicator/dwsHandler/syncTemplSql`](domains/dws-ac45889b.md#op-530265efce62) | syncTemplSqlUsingGET_3 | 同步dws临时表步骤 |
| POST | [`/api/v1/appIndicator/dwsHandler/updateChildEnable`](domains/dws-ac45889b.md#op-44bc7a2f08d8) | updateChildEnableUsingPOST_3 | 启用或者停用子项 |
| GET | [`/api/v1/appIndicator/dwsHandler/updatePrimaryKey`](domains/dws-ac45889b.md#op-c0b1762dfb4d) | updatePrimaryKeyUsingGET_3 | 设置主键 |

## from条件配置（7）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| GET | [`/api/v1/appIndicator/appCaliberTableFromCondition/deleteColumnMapping`](domains/from-d2c4b5a2.md#op-d37c04ab770f) | deleteColumnMappingByTableIdAndSourceTableNameUsingGET | 删除列映射 |
| GET | [`/api/v1/appIndicator/appCaliberTableFromCondition/generateFromSql`](domains/from-d2c4b5a2.md#op-6db40fde9901) | generateFromSqlUsingGET_1 | generateFromSql |
| GET | [`/api/v1/appIndicator/appCaliberTableFromCondition/queryTableFromCondition`](domains/from-d2c4b5a2.md#op-ba026e395642) | queryTableFromConditionUsingGET_1 | 查询from和where配置 |
| POST | [`/api/v1/appIndicator/appCaliberTableFromCondition/saveLastStepTableFromCondition`](domains/from-d2c4b5a2.md#op-bad84da80680) | saveLastStepTableFromConditionUsingPOST | 保存最后一步的from配置和where配置 |
| POST | [`/api/v1/appIndicator/appCaliberTableFromCondition/saveTableFromCondition`](domains/from-d2c4b5a2.md#op-e075be7d7611) | saveTableFromConditionUsingPOST | 保存from配置和where配置 |
| POST | [`/api/v1/appIndicator/appCaliberTableFromCondition/saveTempTableFromAndWhere`](domains/from-d2c4b5a2.md#op-8e61844b06de) | saveTempTableFromAndWhereUsingPOST | 保存步骤中临时表的from配置和where配置 |
| GET | [`/api/v1/appIndicator/appCaliberTableFromCondition/testGenerateFromCondition`](domains/from-d2c4b5a2.md#op-33ff2aa3a7d9) | generateFromConditionUsingGET_1 | generateFromCondition |

## nginx server 配置-wxp部署-接口自动获取（1）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/framework/service/nginx/listenPort/queryAll/test`](domains/nginx-server-wxp-c67edb2e.md#op-1845740d9533) | getNginxConfigUsingPOST | WXP监听接口获取前端 nginx 配置 |

## where条件配置（4）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/appCaliberTableWhereCondition/delete/{ids}`](domains/where-983246d9.md#op-2ab9d74540be) | dv_134 | dv:删除 |
| GET | [`/api/v1/appIndicator/appCaliberTableWhereCondition/get/{id}`](domains/where-983246d9.md#op-64d2c310d2b4) | dv_135 | dv:获取单个信息 |
| POST | [`/api/v1/appIndicator/appCaliberTableWhereCondition/list`](domains/where-983246d9.md#op-f18deabed459) | dv_136 | dv:分页查询 |
| POST | [`/api/v1/appIndicator/appCaliberTableWhereCondition/save`](domains/where-983246d9.md#op-0d9f86ca45bb) | dv_137 | dv:保存 |

## word文档导出（1）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/wordExport/exportShenzhenWordTemplate`](domains/word-a822350d.md#op-37d49484afb5) | exportShenzhenWordTemplateUsingPOST | 深圳模板导出 |

## 交付工具（9）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| GET | [`/api/v1/appIndicator/deliver/healthcheck`](domains/tag-cf774870.md#op-deab776f9daf) | dv_439 | dv:应用检测URL |
| POST | [`/api/v1/appIndicator/deliver/indicator/addIndicator`](domains/tag-cf774870.md#op-2f314c3f446d) | dv_220 | dv:指标调研增加指标 |
| POST | [`/api/v1/appIndicator/deliver/indicator/debug/listAll`](domains/tag-cf774870.md#op-35d68c1d4183) | dv_221 | dv:获取指标调试列表 |
| GET | [`/api/v1/appIndicator/deliver/indicator/export`](domains/tag-cf774870.md#op-fa55d0a7ea58) | dv_226 | dv:指标调研列表导出 |
| POST | [`/api/v1/appIndicator/deliver/indicator/listAll`](domains/tag-cf774870.md#op-882ae417da7b) | dv_222 | dv:获取指标调研列表 |
| POST | [`/api/v1/appIndicator/deliver/indicator/overview`](domains/tag-cf774870.md#op-5c1711759235) | dv_223 | dv:获取指标调研概览 |
| POST | [`/api/v1/appIndicator/deliver/indicator/save`](domains/tag-cf774870.md#op-2a6531b4ee62) | dv_224 | dv:指标调研结果保存 |
| POST | [`/api/v1/appIndicator/deliver/indicator/updateDebugStatus`](domains/tag-cf774870.md#op-f975f85f3de4) | dv_225 | dv:指标调试状态 |
| POST | [`/api/v1/appIndicator/deliver/menu/listAll`](domains/tag-cf774870.md#op-d099ffec2424) | dv_242 | dv:获取搜索菜单 |

## 交付引导V3-通道探针（1）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| GET | [`/api/v1/appIndicator/v3/deliverGuide/ping`](domains/v3-b5d00120.md#op-fa9e19563eb6) | dv_440 | dv:探针-通道连通性检查 |

## 交付引导V4-Dashboard（6）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| GET | [`/api/v1/appIndicator/v3/deliverGuide/dashboard`](domains/v4-dashboard-05e4e078.md#op-e9f0c761015a) | dvDash_1 | dvDash:Dashboard 聚合（sections 逗号分隔，空=全部） |
| GET | [`/api/v1/appIndicator/v3/deliverGuide/dashboard/badges`](domains/v4-dashboard-05e4e078.md#op-501312194b68) | dvDash | dvDash:导航徽章（调研/脚本/核对） |
| GET | [`/api/v1/appIndicator/v3/deliverGuide/dashboard/global-board`](domains/v4-dashboard-05e4e078.md#op-7b6d1e9d7bc3) | dvBoard | dvBoard:全局总览双卡（不随左树筛选变化） |
| GET | [`/api/v1/appIndicator/v3/deliverGuide/dashboard/overview`](domains/v4-dashboard-05e4e078.md#op-9c8a93720c9b) | dvDash_2 | dvDash:三系统分组信息条（D12） |
| GET | [`/api/v1/appIndicator/v3/deliverGuide/dashboard/stage-grid`](domains/v4-dashboard-05e4e078.md#op-6c4e252fc77a) | dvGrid | dvGrid:交付阶段网格计数（chips 单专业口径） |
| POST | [`/api/v1/appIndicator/v3/deliverGuide/dashboard/stage-grid-batch`](domains/v4-dashboard-05e4e078.md#op-838fa5dd420f) | dvGrid_1 | dvGrid:交付阶段网格计数·按专业集合（左树一/二级菜单） |

## 交付引导V4-一键试算（15）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/v3/deliverGuide/survey/skip-public`](domains/v4-15d56920.md#op-ad433dd8a23a) | dvTrial_5 | dvTrial:跳过调研·按公版补齐（sysCode + reportIds 范围，空数组拒绝） |
| POST | [`/api/v1/appIndicator/v3/deliverGuide/survey/skip-public/preview`](domains/v4-15d56920.md#op-6f61cba850b9) | dvTrial_6 | dvTrial:跳过调研·预览范围统计（只读，不写库） |
| POST | [`/api/v1/appIndicator/v3/deliverGuide/trial-fix/to-adjust`](domains/v4-15d56920.md#op-8206f2959372) | dvTrial_12 | dvTrial:转调整（来源④：试算质控） |
| POST | [`/api/v1/appIndicator/v3/deliverGuide/trial-runs`](domains/v4-15d56920.md#op-63aab6810a47) | dvTrial_8 | dvTrial:触发一键试算（⭐ 立即返 runId；caliberCodes 空=全部，单元素=单指标） |
| GET | [`/api/v1/appIndicator/v3/deliverGuide/trial-runs-active`](domains/v4-15d56920.md#op-9e3e95f144a9) | dvTrial_1 | dvTrial:查询进行中的批量试算批次（批量互斥限流） |
| GET | [`/api/v1/appIndicator/v3/deliverGuide/trial-runs/df-callback`](domains/v4-15d56920.md#op-2e189e71b20c) | dvTrial_2 | dvTrial:DF 试算完成回调·旧 GET 形态（过渡期保留；只带 runId，回拉后收口 done） |
| POST | [`/api/v1/appIndicator/v3/deliverGuide/trial-runs/df-callback`](domains/v4-15d56920.md#op-5e8e52286133) | dvTrial_3 | dvTrial:DF 试算完成回调（POST 全量结果；解析落库 B 段，编排线程收口 done） |
| POST | [`/api/v1/appIndicator/v3/deliverGuide/trial-runs/qc/dispose`](domains/v4-15d56920.md#op-de7a84f07cce) | dvTrial_14 | dvTrial:一键处置（V2 别名 POST /trial-runs/qc/dispose） |
| POST | [`/api/v1/appIndicator/v3/deliverGuide/trial-runs/qc/fix`](domains/v4-15d56920.md#op-0a4a88ccae8b) | dvTrial_9 | dvTrial:一键处置（仅一次机会；本期 Mock 适配器，回参 fixAdapter） |
| POST | [`/api/v1/appIndicator/v3/deliverGuide/trial-runs/qc/fix-detail`](domains/v4-15d56920.md#op-e88dc555fe91) | dvTrial_10 | dvTrial:处置明细（POST，body {indIds}） |
| POST | [`/api/v1/appIndicator/v3/deliverGuide/trial-runs/qc/fix-progress`](domains/v4-15d56920.md#op-dfa05385f5dd) | dvTrial_11 | dvTrial:处置进度轮询（POST，唯一落库入口） |
| POST | [`/api/v1/appIndicator/v3/deliverGuide/trial-runs/queue`](domains/v4-15d56920.md#op-381b787a1c30) | dvTrial_7 | dvTrial:触发产品级试算队列（⭐ 立即返 queueId；产品下可交付专业逐个串行试算） |
| POST | [`/api/v1/appIndicator/v3/deliverGuide/trial-runs/{id}/abort`](domains/v4-15d56920.md#op-291976cc702b) | dvTrial | dvTrial:暂停本专业试算（批次置 aborted=试算未完成（人工停止）） |
| POST | [`/api/v1/appIndicator/v3/deliverGuide/trial-runs/{id}/df-refresh`](domains/v4-15d56920.md#op-e511f7692b5e) | dvTrial_4 | dvTrial:只重拉 DF（已下线，恒返回 NOT_IMPLEMENTED） |
| GET | [`/api/v1/appIndicator/v3/deliverGuide/trial-runs/{id}/progress`](domains/v4-15d56920.md#op-0e1b254cc4bf) | dvTrial_13 | dvTrial:试算执行进度轮询（DF 调度步骤/进度/状态；只读探针零写入） |

## 交付引导V4-写接口（20）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/v3/deliverGuide/biz-systems/sync`](domains/v4-770115ef.md#op-1d0e0c57622c) | dvWrite_17 | dvWrite:系统版本同步（拉 DF 系统清单 → name upsert 物化；只读台账，无人工维护） |
| POST | [`/api/v1/appIndicator/v3/deliverGuide/element-confirms/{id}`](domains/v4-770115ef.md#op-3f5e89529b7d) | dvWrite_20 | dvWrite:确认单元单点更新（R-2 两表两端点合一） |
| POST | [`/api/v1/appIndicator/v3/deliverGuide/element-confirms/{id}/relink`](domains/v4-770115ef.md#op-98a4cbd10f6c) | dvWrite_13 | dvWrite:恢复口径组沿用 |
| POST | [`/api/v1/appIndicator/v3/deliverGuide/element-confirms/{id}/script-adjust`](domains/v4-770115ef.md#op-06e0275ad1b9) | dvWrite_15 | dvWrite:脚本调整完成确认 |
| POST | [`/api/v1/appIndicator/v3/deliverGuide/element-confirms/{id}/unlink`](domains/v4-770115ef.md#op-c7589cc7a95d) | dvWrite_18 | dvWrite:解除口径组沿用（从属行物化） |
| POST | [`/api/v1/appIndicator/v3/deliverGuide/indicators/batch-online`](domains/v4-770115ef.md#op-fe1c26895882) | dvWrite_2 | dvWrite:批量转核对（⚠️ 已弃用：UI 入口已下线，仅保留兼容） |
| POST | [`/api/v1/appIndicator/v3/deliverGuide/indicators/import`](domains/v4-770115ef.md#op-35f4184496a6) | dvWrite_6 | dvWrite:调研清单导入（导出文件回填 调研结论/本院差异内容/落地方式 三列后批量导回） |
| POST | [`/api/v1/appIndicator/v3/deliverGuide/indicators/{id}/change-log`](domains/v4-770115ef.md#op-fe2c76730cc3) | dvWrite | dvWrite:口径变更登记（单输入框；old 值服务端取，内容相同不落库） |
| POST | [`/api/v1/appIndicator/v3/deliverGuide/indicators/{id}/members/{memberId}/registrations`](domains/v4-770115ef.md#op-6b1478fcaa80) | dvWrite_7 | dvWrite:成员级补录登记（分子补录、分母照常系统取数；与整指标 fill/not_started 互斥，冲突 409。frequency/note 落成员行） |
| POST | [`/api/v1/appIndicator/v3/deliverGuide/indicators/{id}/owner`](domains/v4-770115ef.md#op-04dd8a9efab8) | dvWrite_5 | dvWrite:指标级责任人覆盖 |
| POST | [`/api/v1/appIndicator/v3/deliverGuide/indicators/{id}/reconfirm`](domains/v4-770115ef.md#op-5a147f6fde78) | dvWrite_10 | dvWrite:回退后口径重新确认 → 清 hosp_reject → 回核对 |
| POST | [`/api/v1/appIndicator/v3/deliverGuide/indicators/{id}/registrations`](domains/v4-770115ef.md#op-609d25638c08) | dvWrite_12 | dvWrite:登记动作（R-8 互斥状态机；冲突返回 CONFLICT。type=fill 可带 frequency/note 落补录详情，fill_config 登记后单独修改） |
| POST | [`/api/v1/appIndicator/v3/deliverGuide/indicators/{id}/sys-compare/refresh`](domains/v4-770115ef.md#op-487b12e78b28) | dvWrite_11 | dvWrite:刷新指标级系统接入快照（调 DF；Tab 切换触发） |
| GET | [`/api/v1/appIndicator/v3/deliverGuide/indicators/{id}/sys-compare/snapshot`](domains/v4-770115ef.md#op-183da432fdcc) | dvRead_42 | dvRead:读取指标级系统快照（不调 DF，首屏渲染用） |
| POST | [`/api/v1/appIndicator/v3/deliverGuide/materials`](domains/v4-770115ef.md#op-c1f36a74020e) | dvWrite_1 | dvWrite:材料上传登记 |
| DELETE | [`/api/v1/appIndicator/v3/deliverGuide/materials/{id}`](domains/v4-770115ef.md#op-d63697d9f778) | dvWrite_14 | dvWrite:材料删除 |
| POST | [`/api/v1/appIndicator/v3/deliverGuide/owner/batch`](domains/v4-770115ef.md#op-11138905388c) | dvWrite_8 | dvWrite:批量分配责任人（⭐ 不勾选=不修改） |
| POST | [`/api/v1/appIndicator/v3/deliverGuide/reconcile/import`](domains/v4-770115ef.md#op-606891a5e95d) | dvWrite_9 | dvWrite:核对清单导入（认可值列=认可/不认可；不认可需差异位置+差异说明；仅处理待确认行） |
| POST | [`/api/v1/appIndicator/v3/deliverGuide/reconcile/{id}/hospital-confirm`](domains/v4-770115ef.md#op-2a3f974e8a5a) | dvWrite_3 | dvWrite:医院确认（认可收口 / 不认可差异登记→回退） |
| PUT | [`/api/v1/appIndicator/v3/deliverGuide/specialties/{sysCode}/{reportId}/owner`](domains/v4-770115ef.md#op-0132ecd302fa) | dvWrite_16 | dvWrite:专业级责任人默认值（depts/hosps/impls） |

## 交付引导V4-菜单状态刷新（1）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/v3/deliverGuide/menu/refresh-state`](domains/v4-bd0c596a.md#op-cd343fe555ea) | dvMenuRefresh | dvMenuRefresh:菜单状态刷新（dryRun=true 预览 / false 执行）。执行时先软删消失与禁用专业的指标（已上线跳过），再全量覆盖菜单表 |

## 交付引导V4-读接口（42）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| GET | [`/api/v1/appIndicator/v3/deliverGuide/biz-systems`](domains/v4-ecdc8965.md#op-b3f9db1b0aba) | dvRead_10 | dvRead:系统接入台账只读列表（物化快照 + synced_at） |
| GET | [`/api/v1/appIndicator/v3/deliverGuide/caliber-trace/export`](domains/v4-ecdc8965.md#op-42982d02f3fe) | dvRead_35 | dvRead:口径追溯导出（.xlsx；一指标一行；标签前置 + 四端SQL） |
| GET | [`/api/v1/appIndicator/v3/deliverGuide/dicts`](domains/v4-ecdc8965.md#op-433675ff1108) | dvRead_1 | dvRead:字典下发（反馈两态/差异三档/处置路径/口径类型三态等） |
| GET | [`/api/v1/appIndicator/v3/deliverGuide/indicators`](domains/v4-ecdc8965.md#op-7001aaddaf7a) | dvRead_5 | dvRead:指标清单（⭐ 取口径三条件：report_id+sys_code+is_del=0；reportId 仅在带 gridKey 的总览下钻场景可空） |
| GET | [`/api/v1/appIndicator/v3/deliverGuide/indicators/export`](domains/v4-ecdc8965.md#op-d0841ef116f9) | dvRead_36 | dvRead:调研清单导出（.xlsx；reportIds=左树范围；reportId 空=全部专业全部指标；gridKey=七格状态） |
| GET | [`/api/v1/appIndicator/v3/deliverGuide/indicators/live`](domains/v4-ecdc8965.md#op-faa7eefcfc98) | dvRead_11 | dvRead:未物化口径只读详情（现网投影：六键/成员/公式；零写入） |
| POST | [`/api/v1/appIndicator/v3/deliverGuide/indicators/page`](domains/v4-ecdc8965.md#op-f9cf041bbd59) | dvRead_6 | dvRead:指标清单·按专业集合分页（左树一/二级菜单；返回 {rows,total,page,pageSize}） |
| GET | [`/api/v1/appIndicator/v3/deliverGuide/indicators/{id}`](domains/v4-ecdc8965.md#op-d409ea773b34) | dvRead_2 | dvRead:指标详情聚合（成员/确认单元树/派生值） |
| GET | [`/api/v1/appIndicator/v3/deliverGuide/indicators/{id}/change-log`](domains/v4-ecdc8965.md#op-96d8276a93e5) | dvRead | dvRead:口径变更记录 |
| GET | [`/api/v1/appIndicator/v3/deliverGuide/indicators/{id}/link-probe`](domains/v4-ecdc8965.md#op-905cd4f10361) | dvRead_9 | dvRead:页面排查表（三层+成员聚合+问题段；四端列纯文本） |
| GET | [`/api/v1/appIndicator/v3/deliverGuide/indicators/{id}/policy`](domains/v4-ecdc8965.md#op-f50c50f5143d) | dvRead_3 | dvRead:指标发文/标签元数据（读库缓存 + 后台补拉） |
| POST | [`/api/v1/appIndicator/v3/deliverGuide/indicators/{id}/policy/refresh`](domains/v4-ecdc8965.md#op-4e3a34a364da) | dvRead_19 | dvRead:刷新指标发文/标签元数据（同步重拉 DF 并回写库） |
| GET | [`/api/v1/appIndicator/v3/deliverGuide/indicators/{id}/sys-compare`](domains/v4-ecdc8965.md#op-9867fbdbc9bc) | dvRead_28 | dvRead:指标级系统接入对比（DF 回写快照，问记处只读） |
| GET | [`/api/v1/appIndicator/v3/deliverGuide/indicators/{id}/trial`](domains/v4-ecdc8965.md#op-e21ed3bccb2a) | dvRead_4 | dvRead:指标级试算结果（值/分子分母/归因） |
| GET | [`/api/v1/appIndicator/v3/deliverGuide/indicators/{id}/trial-latest`](domains/v4-ecdc8965.md#op-62fae74de3b8) | dvRead_7 | dvRead:指标最近一次试算详情（不依赖 runId，与清单 _trialStatus 同源） |
| GET | [`/api/v1/appIndicator/v3/deliverGuide/labor/export`](domains/v4-ecdc8965.md#op-0a39fbd5a88d) | dvRead_37 | dvRead:落地分工导出（.xlsx；scope=all 全部 / hosp 仅医院侧②） |
| GET | [`/api/v1/appIndicator/v3/deliverGuide/materials`](domains/v4-ecdc8965.md#op-3a0b8874b5a8) | dvRead_12 | dvRead:指标材料列表（T-10：医院确认弹层读回不认可证据等） |
| POST | [`/api/v1/appIndicator/v3/deliverGuide/metadata-sync/batches`](domains/v4-ecdc8965.md#op-5d75f61040c1) | dvRead_26 | dvRead:元数据同步批量受理（逐专业初始化+发文标签全量同步） |
| POST | [`/api/v1/appIndicator/v3/deliverGuide/metadata-sync/batches/progress`](domains/v4-ecdc8965.md#op-04f88186718d) | dvRead_13 | dvRead:元数据同步批次进度 |
| GET | [`/api/v1/appIndicator/v3/deliverGuide/reconcile`](domains/v4-ecdc8965.md#op-d1134ef9ff0c) | dvRead_14 | dvRead:核对清单（两态+指标结果异常计数） |
| POST | [`/api/v1/appIndicator/v3/deliverGuide/reconcile/by-reports`](domains/v4-ecdc8965.md#op-8d7a837c7a5a) | dvRead_15 | dvRead:核对清单·按专业集合（左树一/二级菜单） |
| GET | [`/api/v1/appIndicator/v3/deliverGuide/reconcile/export`](domains/v4-ecdc8965.md#op-bdeeefbb8877) | dvRead_38 | dvRead:核对清单导出 · 医院确认清单（.xlsx；reportIds 空=全部专业；filter=pending/confirmed/abnormal） |
| GET | [`/api/v1/appIndicator/v3/deliverGuide/reconcile/values`](domains/v4-ecdc8965.md#op-48f28e730489) | dvRead_17 | dvRead:核对实时指标值（日期/院区/科室实时取数；行集与 /reconcile 同源；只读不落库） |
| POST | [`/api/v1/appIndicator/v3/deliverGuide/reconcile/values-by-reports`](domains/v4-ecdc8965.md#op-b4b0baf3b555) | dvRead_18 | dvRead:核对实时指标值·按专业集合（左树一/二级菜单） |
| GET | [`/api/v1/appIndicator/v3/deliverGuide/reconcile/{id}/detail`](domains/v4-ecdc8965.md#op-6d4438aa9b52) | dvRead_16 | dvRead:核对明细口径目录（⭐ 2026-12-22 方案 A：只回口径可达性，不执行下钻 SQL；明细行由前端画布接口 /dvDataModel/cal 直取） |
| GET | [`/api/v1/appIndicator/v3/deliverGuide/script-queue`](domains/v4-ecdc8965.md#op-63807d0b391b) | dvRead_20 | dvRead:待调整脚本队列（⭐ 与 /dashboard 同源，供独立弹层） |
| POST | [`/api/v1/appIndicator/v3/deliverGuide/script-queue/by-reports`](domains/v4-ecdc8965.md#op-e4fdf0caf73b) | dvRead_21 | dvRead:待调整脚本队列·按专业集合（左树一/二级菜单） |
| GET | [`/api/v1/appIndicator/v3/deliverGuide/script-queue/export`](domains/v4-ecdc8965.md#op-aa03bb9e051a) | dvRead_39 | dvRead:待调整脚本清单导出（.xlsx；reportIds 空=全局口径，landing=差异定位筛选） |
| GET | [`/api/v1/appIndicator/v3/deliverGuide/skeleton`](domains/v4-ecdc8965.md#op-6a46cfbd752c) | dvRead_22 | dvRead:骨架状态 |
| GET | [`/api/v1/appIndicator/v3/deliverGuide/specialties`](domains/v4-ecdc8965.md#op-a2a045e62eee) | dvRead_23 | dvRead:专业列表（左树+范围确认） |
| GET | [`/api/v1/appIndicator/v3/deliverGuide/specialties/{sysCode}/{reportId}`](domains/v4-ecdc8965.md#op-86ff475a6d54) | dvRead_24 | dvRead:范围确认详情（双段键 sysCode+reportId） |
| POST | [`/api/v1/appIndicator/v3/deliverGuide/specialties/{sysCode}/{reportId}`](domains/v4-ecdc8965.md#op-5f8e32e2eca0) | dvRead_34 | dvRead:范围确认更新（含 bulk_fill 门禁） |
| GET | [`/api/v1/appIndicator/v3/deliverGuide/specialties/{sysCode}/{reportId}/owner`](domains/v4-ecdc8965.md#op-f46a452d76cc) | dvRead_25 | dvRead:专业级责任人默认回显（责任人分配弹窗） |
| POST | [`/api/v1/appIndicator/v3/deliverGuide/specialties/{sysCode}/{reportId}/sync`](domains/v4-ecdc8965.md#op-34f3643bb4ef) | dvRead_27 | dvRead:增量同步物化（异步受理：插入+软删+跳过，逐条提交） |
| GET | [`/api/v1/appIndicator/v3/deliverGuide/specialties/{sysCode}/{reportId}/trial-latest`](domains/v4-ecdc8965.md#op-9fc83adbc891) | dvRead_8 | dvRead:专业最近一次试算批次（不依赖 sessionStorage；无批次返回 data=null） |
| POST | [`/api/v1/appIndicator/v3/deliverGuide/specialties/{sysCode}/{reportId}/undeliver`](domains/v4-ecdc8965.md#op-f55124146d7a) | dvRead_32 | dvRead:未开展/不交付：级联软删已物化指标并置 skip（已上线跳过） |
| GET | [`/api/v1/appIndicator/v3/deliverGuide/task-check/export`](domains/v4-ecdc8965.md#op-b18e1fdf3cdb) | dvRead_40 | dvRead:任务清单导出（.xlsx；一指标一行；问题归因 + 四端SQL） |
| GET | [`/api/v1/appIndicator/v3/deliverGuide/trial-results/export`](domains/v4-ecdc8965.md#op-ace005172174) | dvRead_41 | dvRead:试算清单导出（.xlsx；一指标一行，列对齐产品「试算结果记录表」；可按试算状态筛） |
| GET | [`/api/v1/appIndicator/v3/deliverGuide/trial-runs`](domains/v4-ecdc8965.md#op-03625ab3c8ea) | trialRunHistoryUsingGET | 试算历史列表（⭐ 产品定案不提供，返回说明） |
| GET | [`/api/v1/appIndicator/v3/deliverGuide/trial-runs/{id}`](domains/v4-ecdc8965.md#op-46bc9fbe78c4) | dvRead_31 | dvRead:试算批次状态（轮询；⭐ 无历史批次列表端点） |
| GET | [`/api/v1/appIndicator/v3/deliverGuide/trial-runs/{id}/indicators`](domains/v4-ecdc8965.md#op-f4f059b83bd5) | dvRead_30 | dvRead:批次内指标结果分页（供 TabTrial 列表；status=ok&#124;fail&#124;problem） |
| GET | [`/api/v1/appIndicator/v3/deliverGuide/trial-runs/{id}/indicators/{indId}`](domains/v4-ecdc8965.md#op-8ac9e7d23750) | dvRead_29 | dvRead:单指标试算详情（值/分子分母/三层排查/四端明细/链路问题） |

## 交付管理-下钻维度确认（4）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/appDeliverIndicatorDrilldownConfirm/delete/{ids}`](domains/tag-618eec57.md#op-7a5479c65a2e) | dv_227 | dv:删除 |
| GET | [`/api/v1/appIndicator/appDeliverIndicatorDrilldownConfirm/get/{id}`](domains/tag-618eec57.md#op-1762de094e66) | dv_228 | dv:获取单个信息 |
| POST | [`/api/v1/appIndicator/appDeliverIndicatorDrilldownConfirm/list`](domains/tag-618eec57.md#op-e0d959a41d9b) | dv_229 | dv:分页查询 |
| POST | [`/api/v1/appIndicator/appDeliverIndicatorDrilldownConfirm/save`](domains/tag-618eec57.md#op-15cb4cd1c5c5) | dv_230 | dv:保存 |

## 交付管理-公共口径确认（12）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/appDeliverPublicCaliberConfirm/confirm`](domains/tag-acd87331.md#op-c2b88a600923) | dv_262 | dv:确认口径 |
| POST | [`/api/v1/appIndicator/appDeliverPublicCaliberConfirm/delete/{ids}`](domains/tag-acd87331.md#op-662b2970bb30) | dv_263 | dv:删除 |
| POST | [`/api/v1/appIndicator/appDeliverPublicCaliberConfirm/downLoad/sysCaliberPublic`](domains/tag-acd87331.md#op-809c95461bd2) | dv_273 | dv:导出系统公共口径 |
| POST | [`/api/v1/appIndicator/appDeliverPublicCaliberConfirm/flushData`](domains/tag-acd87331.md#op-3e572d7ca790) | dv_264 | dv:刷新数据 |
| GET | [`/api/v1/appIndicator/appDeliverPublicCaliberConfirm/get/{id}`](domains/tag-acd87331.md#op-bcf03522db65) | dv_265 | dv:获取单个信息 |
| GET | [`/api/v1/appIndicator/appDeliverPublicCaliberConfirm/getCheckLog/{pubCaliberId}`](domains/tag-acd87331.md#op-307ce6d92726) | dv_266 | dv:获取确认记录 |
| POST | [`/api/v1/appIndicator/appDeliverPublicCaliberConfirm/getIndicatorConfirmedPubList`](domains/tag-acd87331.md#op-a7ede8be2622) | dv_267 | dv:获取口径已确认的公共口径确认信息 |
| POST | [`/api/v1/appIndicator/appDeliverPublicCaliberConfirm/getPubList`](domains/tag-acd87331.md#op-75bbbfe21a9e) | dv_268 | dv:获取报表公共口径确认信息 |
| GET | [`/api/v1/appIndicator/appDeliverPublicCaliberConfirm/getRelateIndicatorInfo/{pubCaliberId}`](domains/tag-acd87331.md#op-0e801a0e08dc) | dv_269 | dv:获取公共口径影响的指标 |
| GET | [`/api/v1/appIndicator/appDeliverPublicCaliberConfirm/getRelateModelInfo/{pubCaliberId}`](domains/tag-acd87331.md#op-4f3d9ac6d30a) | dv_270 | dv:获取公共口径影响的模型 |
| POST | [`/api/v1/appIndicator/appDeliverPublicCaliberConfirm/list`](domains/tag-acd87331.md#op-e14be7768a54) | dv_271 | dv:分页查询 |
| POST | [`/api/v1/appIndicator/appDeliverPublicCaliberConfirm/save`](domains/tag-acd87331.md#op-3f845e990897) | dv_272 | dv:保存 |

## 交付管理-公共口径确认日志（4）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/appDeliverPublicConfirmLog/delete/{ids}`](domains/tag-b30d4598.md#op-a23853bf7210) | dv_274 | dv:删除 |
| GET | [`/api/v1/appIndicator/appDeliverPublicConfirmLog/get/{id}`](domains/tag-b30d4598.md#op-9edd5a2c1867) | dv_275 | dv:获取单个信息 |
| POST | [`/api/v1/appIndicator/appDeliverPublicConfirmLog/list`](domains/tag-b30d4598.md#op-83830bb2fd9d) | dv_276 | dv:分页查询 |
| POST | [`/api/v1/appIndicator/appDeliverPublicConfirmLog/save`](domains/tag-b30d4598.md#op-820ef978137c) | dv_277 | dv:保存 |

## 交付管理-口径确认（25）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/appDeliverCaliberConfirmLog/batchCaliberConfirm`](domains/tag-a49c56c2.md#op-e7e8bb530fba) | dv_161 | dv:批量确认 |
| POST | [`/api/v1/appIndicator/appDeliverCaliberConfirmLog/caliberConfirm`](domains/tag-a49c56c2.md#op-1c6943b380b9) | dv_162 | dv:链路确认 |
| POST | [`/api/v1/appIndicator/appDeliverCaliberConfirmLog/delete/{ids}`](domains/tag-a49c56c2.md#op-8c3463ce48e9) | dv_163 | dv:删除 |
| GET | [`/api/v1/appIndicator/appDeliverCaliberConfirmLog/get/{id}`](domains/tag-a49c56c2.md#op-e21087f537c6) | dv_165 | dv:获取单个信息 |
| GET | [`/api/v1/appIndicator/appDeliverCaliberConfirmLog/getCaliberConfirmLogById`](domains/tag-a49c56c2.md#op-8fb30cb40bbe) | dv_164 | dv:根据ID查询确认记录详情 |
| GET | [`/api/v1/appIndicator/appDeliverCaliberConfirmLog/getPubCalibersByCaliberCode/{caliberCodes}`](domains/tag-a49c56c2.md#op-5a7c3644375e) | dv_166 | dv:根据口径编码获取影响的公共口径 |
| POST | [`/api/v1/appIndicator/appDeliverCaliberConfirmLog/list`](domains/tag-a49c56c2.md#op-11a66a4954d8) | dv_167 | dv:分页查询 |
| GET | [`/api/v1/appIndicator/appDeliverCaliberConfirmLog/queryAtomCaliberConfirmList`](domains/tag-a49c56c2.md#op-0a572767ca4b) | dv_168 | dv:查询原子口径 |
| GET | [`/api/v1/appIndicator/appDeliverCaliberConfirmLog/queryBotCaliberList`](domains/tag-a49c56c2.md#op-9e43d4293473) | queryBotCaliberListUsingGET | 智能问数口径查询 |
| POST | [`/api/v1/appIndicator/appDeliverCaliberConfirmLog/queryDeliverCaliberConfirmList`](domains/tag-a49c56c2.md#op-b852671fcb4c) | dv_169 | dv:查询交付工具口径确认列表 |
| GET | [`/api/v1/appIndicator/appDeliverCaliberConfirmLog/queryDeliverCaliberConfirmLog`](domains/tag-a49c56c2.md#op-451b39adfd90) | dv_170 | dv:查询交付工具链路确认列表 |
| POST | [`/api/v1/appIndicator/appDeliverCaliberConfirmLog/save`](domains/tag-a49c56c2.md#op-3e9d7cf345e1) | dv_171 | dv:保存 |
| POST | [`/api/v1/appIndicator/appDeliverIndicatorCaliberConfirm/delete/{ids}`](domains/tag-a49c56c2.md#op-5165040a8283) | dv_190 | dv:删除 |
| GET | [`/api/v1/appIndicator/appDeliverIndicatorCaliberConfirm/get/{id}`](domains/tag-a49c56c2.md#op-2318322a8361) | dv_191 | dv:获取单个信息 |
| POST | [`/api/v1/appIndicator/appDeliverIndicatorCaliberConfirm/list`](domains/tag-a49c56c2.md#op-6ea90802c9d5) | dv_192 | dv:分页查询 |
| POST | [`/api/v1/appIndicator/appDeliverIndicatorCaliberConfirm/save`](domains/tag-a49c56c2.md#op-8b7968bd93f5) | dv_193 | dv:保存 |
| POST | [`/api/v1/appIndicator/check/downLoad/CheckedList`](domains/tag-a49c56c2.md#op-8a2aca437cb1) | exportCheckedListUsingPOST | 口径确认-导出 |
| POST | [`/api/v1/appIndicator/check/downLoadData`](domains/tag-a49c56c2.md#op-d4eca56d609a) | downLoadDataUsingPOST | 口径确认-获取导出内容 |
| GET | [`/api/v1/appIndicator/check/getCaliberByCaliberCodes/{indicatorCaliberCodes}`](domains/tag-a49c56c2.md#op-f9f56fff3dc4) | getCaliberByCaliberCodesUsingGET | 根据指标口径获取依赖的公共口径 |
| GET | [`/api/v1/appIndicator/check/getCaliberByCaliberCodesFromField/{indicatorCaliberCodes}`](domains/tag-a49c56c2.md#op-c21bdd86defd) | getCaliberByCaliberCodesFromFieldUsingGET | 根据指标口径获取依赖的公共口径（字段级） |
| POST | [`/api/v1/appIndicator/check/getIndicatorDependReference`](domains/tag-a49c56c2.md#op-00b3b25ad45e) | getIndicatorDependReferenceUsingPOST | 根据指标口径获取依赖的指标 |
| POST | [`/api/v1/appIndicator/check/getIndicatorPublicRef`](domains/tag-a49c56c2.md#op-9ebd10d6e2de) | getIndicatorPublicRefUsingPOST | 获取使用公共口径的指标 |
| POST | [`/api/v1/appIndicator/check/pageListByTheme`](domains/tag-a49c56c2.md#op-8a264808ec97) | pageListByThemeUsingPOST | 根据主题分页查询指标 |
| GET | [`/api/v1/appIndicator/check/updateCheck/{caliberCode}/{check}`](domains/tag-a49c56c2.md#op-d0cbd7878f62) | updateCheckUsingGET | 更新指标口径的口径确认 |
| POST | [`/api/v1/appIndicator/check/updateCompleteCheckState`](domains/tag-a49c56c2.md#op-695525171af5) | updateCompleteCheckStateUsingPOST | 更新指标的检测状态为已完成 |

## 交付管理-导出（3）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| GET | [`/api/v1/appIndicator/deliver/all/export`](domains/tag-4bb24bbf.md#op-ed1cf613580a) | dv_173 | dv:引导交付-全量导出 |
| GET | [`/api/v1/appIndicator/deliver/all/exportData`](domains/tag-4bb24bbf.md#op-fb03aa8e6a0d) | dv_172 | dv:引导交付-全量导出-获取数据 |
| GET | [`/api/v1/appIndicator/deliver/all/exportNotSystemCliber`](domains/tag-4bb24bbf.md#op-311c1d1ff80d) | exportNotSystemCliberUsingGET | 导出非系统交付的口径 |

## 交付管理-指标公共口径关联关系（4）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/appDeliverIndicatorPublicRelation/delete/{ids}`](domains/tag-5bbbb3fe.md#op-51d775975fa9) | dv_238 | dv:删除 |
| GET | [`/api/v1/appIndicator/appDeliverIndicatorPublicRelation/get/{id}`](domains/tag-5bbbb3fe.md#op-8d318232272e) | dv_239 | dv:获取单个信息 |
| POST | [`/api/v1/appIndicator/appDeliverIndicatorPublicRelation/list`](domains/tag-5bbbb3fe.md#op-f559285877d4) | dv_240 | dv:分页查询 |
| POST | [`/api/v1/appIndicator/appDeliverIndicatorPublicRelation/save`](domains/tag-5bbbb3fe.md#op-f329f96ac18e) | dv_241 | dv:保存 |

## 交付管理-指标模型关联关系（7）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| GET | [`/api/v1/appIndicator/appDeliverIndicatorModelRelation/analysisSingleReportPublicCaliber`](domains/tag-fd184138.md#op-bd96466daed5) | dv_231 | dv:解析单个报表指标的公共口径 |
| POST | [`/api/v1/appIndicator/appDeliverIndicatorModelRelation/delete/{ids}`](domains/tag-fd184138.md#op-1bfbf6626612) | dv_232 | dv:删除 |
| GET | [`/api/v1/appIndicator/appDeliverIndicatorModelRelation/get/{id}`](domains/tag-fd184138.md#op-656ceca628e0) | dv_233 | dv:获取单个信息 |
| POST | [`/api/v1/appIndicator/appDeliverIndicatorModelRelation/list`](domains/tag-fd184138.md#op-4c99b32189f0) | dv_234 | dv:分页查询 |
| GET | [`/api/v1/appIndicator/appDeliverIndicatorModelRelation/runIndicatorAssociationData`](domains/tag-fd184138.md#op-f080dba2b8fe) | dv_235 | dv:跑指标相关数据(0跑所有数据) |
| POST | [`/api/v1/appIndicator/appDeliverIndicatorModelRelation/save`](domains/tag-fd184138.md#op-0cd0081e784f) | dv_236 | dv:保存 |
| POST | [`/api/v1/appIndicator/appDeliverIndicatorModelRelation/saveIndicatorModelRelation`](domains/tag-fd184138.md#op-68a4e1c66178) | dv_237 | dv:批量保存 |

## 交付管理-数据核对确认（13）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/appDeliverIndicatorCheckConfirm/confirm`](domains/tag-c7955b4f.md#op-ce0c920ff83e) | dv_207 | dv:数据确认 |
| GET | [`/api/v1/appIndicator/appDeliverIndicatorCheckConfirm/dataCheckConfirmValidate`](domains/tag-c7955b4f.md#op-0beb4d9399bf) | dv_208 | dv:口径确认前验证(口径确认、公共口径确认) |
| POST | [`/api/v1/appIndicator/appDeliverIndicatorCheckConfirm/delete/{ids}`](domains/tag-c7955b4f.md#op-48bed4d621ac) | dv_209 | dv:删除 |
| POST | [`/api/v1/appIndicator/appDeliverIndicatorCheckConfirm/downLoad/checkData`](domains/tag-c7955b4f.md#op-449005e1a8cc) | dv_218 | dv:导出数据核对当前页 |
| POST | [`/api/v1/appIndicator/appDeliverIndicatorCheckConfirm/downLoad/full`](domains/tag-c7955b4f.md#op-3aeb2a5d6d66) | dv_219 | dv:下载导出文件 |
| GET | [`/api/v1/appIndicator/appDeliverIndicatorCheckConfirm/get/{id}`](domains/tag-c7955b4f.md#op-b6cb31f64c9d) | dv_210 | dv:获取单个信息 |
| POST | [`/api/v1/appIndicator/appDeliverIndicatorCheckConfirm/getCheckList`](domains/tag-c7955b4f.md#op-edfa086776ee) | dv_211 | dv:获取核对清单 |
| GET | [`/api/v1/appIndicator/appDeliverIndicatorCheckConfirm/getCheckLog/{caliberCode}`](domains/tag-c7955b4f.md#op-1bd3b3a83ee0) | dv_212 | dv:获取确认记录 |
| POST | [`/api/v1/appIndicator/appDeliverIndicatorCheckConfirm/getExportLog`](domains/tag-c7955b4f.md#op-04d4275c4977) | dv_213 | dv:获取导出记录 |
| POST | [`/api/v1/appIndicator/appDeliverIndicatorCheckConfirm/getSysCheckData`](domains/tag-c7955b4f.md#op-afdc15543446) | dv_214 | dv:导出数据核对全量 |
| POST | [`/api/v1/appIndicator/appDeliverIndicatorCheckConfirm/list`](domains/tag-c7955b4f.md#op-aac90195cfa0) | dv_215 | dv:分页查询 |
| GET | [`/api/v1/appIndicator/appDeliverIndicatorCheckConfirm/queryDependCaliberCheckConfirmList`](domains/tag-c7955b4f.md#op-c9d2105c4b26) | dv_216 | dv:查询原子口径 |
| POST | [`/api/v1/appIndicator/appDeliverIndicatorCheckConfirm/save`](domains/tag-c7955b4f.md#op-83d4fe5cf80a) | dv_217 | dv:保存 |

## 交付管理-数据核对确认日志（4）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/appDeliverCheckConfirmLog/delete/{ids}`](domains/tag-ea3899e0.md#op-7c93f4e7c8cb) | dv_178 | dv:删除 |
| GET | [`/api/v1/appIndicator/appDeliverCheckConfirmLog/get/{id}`](domains/tag-ea3899e0.md#op-e6c374c8cf04) | dv_179 | dv:获取单个信息 |
| POST | [`/api/v1/appIndicator/appDeliverCheckConfirmLog/list`](domains/tag-ea3899e0.md#op-f789813e6e47) | dv_180 | dv:分页查询 |
| POST | [`/api/v1/appIndicator/appDeliverCheckConfirmLog/save`](domains/tag-ea3899e0.md#op-2c98cf6c02bf) | dv_181 | dv:保存 |

## 交付管理-权限菜单解析（7）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/appDeliverPlatMenu/batchSave`](domains/tag-24e644a9.md#op-5b3c3e4b6590) | dv_255 | dv:批量保存 |
| POST | [`/api/v1/appIndicator/appDeliverPlatMenu/delete/{ids}`](domains/tag-24e644a9.md#op-eb6966e0b9c4) | dv_256 | dv:删除 |
| GET | [`/api/v1/appIndicator/appDeliverPlatMenu/get/{id}`](domains/tag-24e644a9.md#op-073bc514990e) | dv_257 | dv:获取单个信息 |
| GET | [`/api/v1/appIndicator/appDeliverPlatMenu/handleReportCaliberNum`](domains/tag-24e644a9.md#op-9c926d02873b) | dv_258 | dv:初始化菜单确认数据 |
| POST | [`/api/v1/appIndicator/appDeliverPlatMenu/list`](domains/tag-24e644a9.md#op-2f7ab9ac3ed2) | dv_259 | dv:分页查询 |
| GET | [`/api/v1/appIndicator/appDeliverPlatMenu/queryDeliverMenuTree`](domains/tag-24e644a9.md#op-6fc3ce65c08a) | dv_260 | dv:根据系统查询交付菜单树 |
| POST | [`/api/v1/appIndicator/appDeliverPlatMenu/save`](domains/tag-24e644a9.md#op-731d32370370) | dv_261 | dv:保存 |

## 交付管理-模型和公共口径关系（4）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/appDeliverModelPublicRelation/delete/{ids}`](domains/tag-4937a4e9.md#op-da457180f2da) | dv_251 | dv:删除 |
| GET | [`/api/v1/appIndicator/appDeliverModelPublicRelation/get/{id}`](domains/tag-4937a4e9.md#op-260f4baec47d) | dv_252 | dv:获取单个信息 |
| POST | [`/api/v1/appIndicator/appDeliverModelPublicRelation/list`](domains/tag-4937a4e9.md#op-fdc83e4f6341) | dv_253 | dv:分页查询 |
| POST | [`/api/v1/appIndicator/appDeliverModelPublicRelation/save`](domains/tag-4937a4e9.md#op-1f46af6fbc80) | dv_254 | dv:保存 |

## 交付管理-流程进度日志主表（6）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/appDeliverFlowProcessLog/delete/{ids}`](domains/tag-1a64679a.md#op-7049260339d6) | dv_185 | dv:删除 |
| GET | [`/api/v1/appIndicator/appDeliverFlowProcessLog/get/{id}`](domains/tag-1a64679a.md#op-4223b67d4179) | dv_186 | dv:获取单个信息 |
| POST | [`/api/v1/appIndicator/appDeliverFlowProcessLog/list`](domains/tag-1a64679a.md#op-cfefa80e5ecf) | dv_187 | dv:分页查询 |
| GET | [`/api/v1/appIndicator/appDeliverFlowProcessLog/queryLastStatus`](domains/tag-1a64679a.md#op-bd409a25f208) | queryLastStatusUsingGET | 删除 |
| POST | [`/api/v1/appIndicator/appDeliverFlowProcessLog/save`](domains/tag-1a64679a.md#op-f67ff93be158) | dv_188 | dv:保存 |
| POST | [`/api/v1/appIndicator/appDeliverFlowProcessLog/update`](domains/tag-1a64679a.md#op-e77237e9f1e6) | dv_189 | dv:更新 |

## 交付管理-流程进度明细表日志（3）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/appDeliverFlowProcessDetailLog/delete/{ids}`](domains/tag-a528c9a8.md#op-53ecf3cb8d7d) | dv_182 | dv:删除 |
| GET | [`/api/v1/appIndicator/appDeliverFlowProcessDetailLog/get/{id}`](domains/tag-a528c9a8.md#op-abe1f019e380) | dv_183 | dv:获取单个信息 |
| POST | [`/api/v1/appIndicator/appDeliverFlowProcessDetailLog/list`](domains/tag-a528c9a8.md#op-b32e9e1816e9) | dv_184 | dv:分页查询 |

## 交付管理-画布指标关联关系（24）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/appDeliverScreenIndicatorRelation/batchSave`](domains/tag-b736b28d.md#op-b5b1c963c0f3) | dv_278 | dv:批量保存 |
| POST | [`/api/v1/appIndicator/appDeliverScreenIndicatorRelation/batchUpdate`](domains/tag-b736b28d.md#op-f2f8fb7d435c) | dv_279 | dv:批量更新 |
| POST | [`/api/v1/appIndicator/appDeliverScreenIndicatorRelation/delete/{ids}`](domains/tag-b736b28d.md#op-0bf82eaf2348) | dv_280 | dv:删除 |
| GET | [`/api/v1/appIndicator/appDeliverScreenIndicatorRelation/get/{id}`](domains/tag-b736b28d.md#op-e98aaff757c0) | dv_282 | dv:获取单个信息 |
| GET | [`/api/v1/appIndicator/appDeliverScreenIndicatorRelation/getAllDependCaliberCode`](domains/tag-b736b28d.md#op-d1e96249d7d9) | dv_281 | dv:获取所有 |
| GET | [`/api/v1/appIndicator/appDeliverScreenIndicatorRelation/getCompleteFormulaToRoot`](domains/tag-b736b28d.md#op-14a9ee609ed4) | dv_283 | dv:获取复合口径的所有原子口径计算公式(到最底层) |
| POST | [`/api/v1/appIndicator/appDeliverScreenIndicatorRelation/getReportDependCaliber`](domains/tag-b736b28d.md#op-b7d50528de21) | dv_284 | dv:获取报表所有的口径(包含依赖的子口径) |
| POST | [`/api/v1/appIndicator/appDeliverScreenIndicatorRelation/list`](domains/tag-b736b28d.md#op-58911eac3aae) | dv_285 | dv:分页查询 |
| GET | [`/api/v1/appIndicator/appDeliverScreenIndicatorRelation/runAllFlowIndicatorValue`](domains/tag-b736b28d.md#op-83a102197664) | dv_286 | dv:跑所有指标值监测(首页、维度下钻、下钻明细) |
| GET | [`/api/v1/appIndicator/appDeliverScreenIndicatorRelation/runCaliberConfirmFlowByCaliberCode`](domains/tag-b736b28d.md#op-feaea687660c) | dv_287 | dv:跑单个口径确认任务 |
| GET | [`/api/v1/appIndicator/appDeliverScreenIndicatorRelation/runCaliberConfirmJob`](domains/tag-b736b28d.md#op-385f797d64f6) | dv_288 | dv:跑口径确认任务 |
| GET | [`/api/v1/appIndicator/appDeliverScreenIndicatorRelation/runChainConfirmFlow`](domains/tag-b736b28d.md#op-5dd805cb4868) | dv_289 | dv:链路确认-链路更新 |
| GET | [`/api/v1/appIndicator/appDeliverScreenIndicatorRelation/runCompleteFormulaCalculateLogic`](domains/tag-b736b28d.md#op-c058524dbd02) | dv_290 | dv:生成所有复合口径的描述 |
| GET | [`/api/v1/appIndicator/appDeliverScreenIndicatorRelation/runCompleteFormulaDataSource`](domains/tag-b736b28d.md#op-70c16a6036b4) | dv_291 | dv:跑复合指标口径的数据来源 |
| GET | [`/api/v1/appIndicator/appDeliverScreenIndicatorRelation/runDimIndicatorValue`](domains/tag-b736b28d.md#op-419008ef0822) | dv_292 | dv:维度指标值 |
| GET | [`/api/v1/appIndicator/appDeliverScreenIndicatorRelation/runDrillDownDetailValue`](domains/tag-b736b28d.md#op-012fdfe480a3) | dv_293 | dv:下钻明细指标值 |
| GET | [`/api/v1/appIndicator/appDeliverScreenIndicatorRelation/runPageCaliberConfirmJob`](domains/tag-b736b28d.md#op-acfcaecf7b9e) | dv_294 | dv:跑单个报表的口径确认任务 |
| GET | [`/api/v1/appIndicator/appDeliverScreenIndicatorRelation/runPageIndicatorValue`](domains/tag-b736b28d.md#op-1b050ec5e36b) | dv_295 | dv:运行指标值 |
| GET | [`/api/v1/appIndicator/appDeliverScreenIndicatorRelation/runSingleDimIndicatorValue`](domains/tag-b736b28d.md#op-f713ff60762a) | dv_296 | dv:单个维度指标值 |
| GET | [`/api/v1/appIndicator/appDeliverScreenIndicatorRelation/runSingleDrillDownDetailValue`](domains/tag-b736b28d.md#op-4451fff7b59e) | dv_297 | dv:单个下钻明细指标值 |
| GET | [`/api/v1/appIndicator/appDeliverScreenIndicatorRelation/runSingleIndicatorValue`](domains/tag-b736b28d.md#op-c0ed8718a41c) | dv_298 | dv:运行指标值 |
| GET | [`/api/v1/appIndicator/appDeliverScreenIndicatorRelation/runSingleReportCaliberConfirmJob`](domains/tag-b736b28d.md#op-c4f069bc9d63) | dv_299 | dv:跑单个报表确认任务 |
| GET | [`/api/v1/appIndicator/appDeliverScreenIndicatorRelation/runSingleReportIndicatorValue`](domains/tag-b736b28d.md#op-de3a3256fb66) | dv_300 | dv:跑单个报表的计算数据(首页、维度下钻、下钻明细) |
| POST | [`/api/v1/appIndicator/appDeliverScreenIndicatorRelation/save`](domains/tag-b736b28d.md#op-57791378cf8d) | dv_301 | dv:保存 |

## 交付管理-系统总览配置（7）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/appDeliverSysOverviewConfig/batchSave`](domains/tag-61ff88bf.md#op-d797ec58c1cf) | dv_302 | dv:批量保存 |
| POST | [`/api/v1/appIndicator/appDeliverSysOverviewConfig/delete/{ids}`](domains/tag-61ff88bf.md#op-808995e3ab91) | dv_303 | dv:删除 |
| GET | [`/api/v1/appIndicator/appDeliverSysOverviewConfig/get/{id}`](domains/tag-61ff88bf.md#op-a7e18ba36c1d) | dv_304 | dv:获取单个信息 |
| POST | [`/api/v1/appIndicator/appDeliverSysOverviewConfig/getOverViewDeliverProgress`](domains/tag-61ff88bf.md#op-26d2a01b1384) | dv_305 | dv:菜单交付进度 |
| POST | [`/api/v1/appIndicator/appDeliverSysOverviewConfig/getScreenDeliverProgress`](domains/tag-61ff88bf.md#op-40afe70c27f0) | dv_306 | dv:页面交付进度 |
| POST | [`/api/v1/appIndicator/appDeliverSysOverviewConfig/list`](domains/tag-61ff88bf.md#op-f17beb80ccf9) | dv_307 | dv:分页查询 |
| POST | [`/api/v1/appIndicator/appDeliverSysOverviewConfig/save`](domains/tag-61ff88bf.md#op-71ed44451643) | dv_308 | dv:保存 |

## 交付管理-菜单公共口径关联关系（4）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/appDeliverMenuPublicCaliberRelation/delete/{ids}`](domains/tag-f7eef1b5.md#op-39736731e76d) | dv_247 | dv:删除 |
| GET | [`/api/v1/appIndicator/appDeliverMenuPublicCaliberRelation/get/{id}`](domains/tag-f7eef1b5.md#op-c1baca632046) | dv_248 | dv:获取单个信息 |
| POST | [`/api/v1/appIndicator/appDeliverMenuPublicCaliberRelation/list`](domains/tag-f7eef1b5.md#op-9c1a796d3815) | dv_249 | dv:分页查询 |
| POST | [`/api/v1/appIndicator/appDeliverMenuPublicCaliberRelation/save`](domains/tag-f7eef1b5.md#op-14b6caa4bc5c) | dv_250 | dv:保存 |

## 交付管理-链路确认（13）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/appDeliverIndicatorChainConfirm/batchChainConfirm`](domains/tag-f7d17301.md#op-396fcf398766) | dv_194 | dv:批量确认 |
| POST | [`/api/v1/appIndicator/appDeliverIndicatorChainConfirm/chainConfirm`](domains/tag-f7d17301.md#op-4e48df5aac6a) | dv_195 | dv:链路确认 |
| POST | [`/api/v1/appIndicator/appDeliverIndicatorChainConfirm/delete/{ids}`](domains/tag-f7d17301.md#op-07b297a11a80) | dv_196 | dv:删除 |
| GET | [`/api/v1/appIndicator/appDeliverIndicatorChainConfirm/exportAll`](domains/tag-f7d17301.md#op-a82df27901df) | dv_205 | dv:数据链路排查-全部导出 |
| GET | [`/api/v1/appIndicator/appDeliverIndicatorChainConfirm/exportCurrentPage`](domains/tag-f7d17301.md#op-328ac89e43a8) | dv_206 | dv:数据链路排查-当前页导出 |
| GET | [`/api/v1/appIndicator/appDeliverIndicatorChainConfirm/get/{id}`](domains/tag-f7d17301.md#op-67d92c0b4df0) | dv_197 | dv:获取单个信息 |
| POST | [`/api/v1/appIndicator/appDeliverIndicatorChainConfirm/list`](domains/tag-f7d17301.md#op-518c854e7d3a) | dv_198 | dv:分页查询 |
| GET | [`/api/v1/appIndicator/appDeliverIndicatorChainConfirm/queryAtomIndicatorChainConfirmList`](domains/tag-f7d17301.md#op-2537e329cede) | dv_199 | dv:查询原子指标 链路确认列表 |
| POST | [`/api/v1/appIndicator/appDeliverIndicatorChainConfirm/queryDeliverChainConfirmList`](domains/tag-f7d17301.md#op-e5d97f5bae7d) | dv_200 | dv:查询交付工具 链路确认列表 |
| GET | [`/api/v1/appIndicator/appDeliverIndicatorChainConfirm/queryDimChainConfirmList`](domains/tag-f7d17301.md#op-bdee00e6620d) | dv_201 | dv:查询交付工具 维度确认列表 |
| GET | [`/api/v1/appIndicator/appDeliverIndicatorChainConfirm/queryDrillDownErrorReason/{drillDownConfirmId}`](domains/tag-f7d17301.md#op-b6ecd76d7cee) | dv_202 | dv:查询下钻维度错误原因 |
| GET | [`/api/v1/appIndicator/appDeliverIndicatorChainConfirm/queryErrorReason/{chainConfirmId}`](domains/tag-f7d17301.md#op-801772fdef89) | dv_203 | dv:查询错误原因 |
| POST | [`/api/v1/appIndicator/appDeliverIndicatorChainConfirm/save`](domains/tag-f7d17301.md#op-eb3061866fd7) | dv_204 | dv:保存 |

## 交付管理-链路确认日志（4）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/appDeliverChainConfirmLog/delete/{ids}`](domains/tag-7d832df9.md#op-59e34ca8c6d2) | dv_174 | dv:删除 |
| GET | [`/api/v1/appIndicator/appDeliverChainConfirmLog/get/{id}`](domains/tag-7d832df9.md#op-701c481080cb) | dv_175 | dv:获取单个信息 |
| POST | [`/api/v1/appIndicator/appDeliverChainConfirmLog/list`](domains/tag-7d832df9.md#op-742dea50b0ba) | dv_176 | dv:分页查询 |
| POST | [`/api/v1/appIndicator/appDeliverChainConfirmLog/save`](domains/tag-7d832df9.md#op-bde017c16abe) | dv_177 | dv:保存 |

## 全院年度目标值（22）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/appTargetValueY/batchSaveTargetIndicators`](domains/tag-b3752516.md#op-83a5d702c9b1) | batchSaveDomainIndicatorsUsingPOST | 批量新增指标 |
| POST | [`/api/v1/appIndicator/appTargetValueY/delete/{ids}`](domains/tag-b3752516.md#op-b695d9b393f4) | deleteUsingPOST_11 | 删除 |
| POST | [`/api/v1/appIndicator/appTargetValueY/deleteTargetValue`](domains/tag-b3752516.md#op-c8940fef80af) | deleteTargetValueUsingPOST | 删除指标目标值 |
| POST | [`/api/v1/appIndicator/appTargetValueY/downLoad/data`](domains/tag-b3752516.md#op-43124f23c833) | downloadUsingPOST | 导出 |
| GET | [`/api/v1/appIndicator/appTargetValueY/get/{id}`](domains/tag-b3752516.md#op-beebbb227b99) | getByIdUsingGET_9 | 获取单个信息 |
| POST | [`/api/v1/appIndicator/appTargetValueY/getAllIndicators`](domains/tag-b3752516.md#op-a5afdd6867c4) | getAllIndicatorsUsingPOST | 查询全部可选目标指标，标识已选指标 |
| GET | [`/api/v1/appIndicator/appTargetValueY/getDimMapping/{type}`](domains/tag-b3752516.md#op-5723941a67e5) | getIndicatorListNewUsingGET | 获取目标值设置维度 |
| POST | [`/api/v1/appIndicator/appTargetValueY/getIndicatorList`](domains/tag-b3752516.md#op-dfda31414a84) | getIndicatorListUsingPOST_1 | 查询指标列表 |
| POST | [`/api/v1/appIndicator/appTargetValueY/getIndicatorListByBusiDomain`](domains/tag-b3752516.md#op-b390dcc074b7) | getIndicatorListByBusiDomainUsingPOST_2 | 根据业务域查询指标列表，标识已选指标 |
| POST | [`/api/v1/appIndicator/appTargetValueY/getIndicatorListByThemeCode`](domains/tag-b3752516.md#op-331bb6c863e3) | getIndicatorListByThemeCodeUsingPOST_1 | 根据主题域查询指标列表，标识已选指标 |
| POST | [`/api/v1/appIndicator/appTargetValueY/getIndicatorListNew`](domains/tag-b3752516.md#op-d83f2169faa1) | getIndicatorListNewUsingPOST | 查询指标列表new |
| POST | [`/api/v1/appIndicator/appTargetValueY/getIndicatorTargetList`](domains/tag-b3752516.md#op-7e98d57de49a) | getIndicatorTargetListUsingPOST_2 | 查询指标目标值列表 |
| POST | [`/api/v1/appIndicator/appTargetValueY/getIndicatorTargetListNew`](domains/tag-b3752516.md#op-be31a94bfc4d) | getIndicatorTargetListNewUsingPOST | 查询指标目标值列表new |
| POST | [`/api/v1/appIndicator/appTargetValueY/getIndicatorTargetListReport`](domains/tag-b3752516.md#op-09e9d33d1261) | getIndicatorTargetListReportUsingPOST_1 | 查询指标目标值年报 |
| POST | [`/api/v1/appIndicator/appTargetValueY/getIndicatorTargetListReportNew`](domains/tag-b3752516.md#op-40a185f2a3f1) | getIndicatorTargetListReportNewUsingPOST | 目标总览new |
| POST | [`/api/v1/appIndicator/appTargetValueY/list`](domains/tag-b3752516.md#op-aeb61e041d26) | pageListUsingPOST_12 | 分页查询 |
| POST | [`/api/v1/appIndicator/appTargetValueY/save`](domains/tag-b3752516.md#op-6857346a488c) | saveUsingPOST_17 | 保存 |
| POST | [`/api/v1/appIndicator/appTargetValueY/saveTargetIndicators`](domains/tag-b3752516.md#op-36de37b1f5a6) | saveTargetIndicatorsUsingPOST | 新增指标 |
| POST | [`/api/v1/appIndicator/appTargetValueY/saveTargetValue`](domains/tag-b3752516.md#op-b529fd01f47f) | saveTargetValueUsingPOST_2 | 保存指标目标值 |
| POST | [`/api/v1/appIndicator/appTargetValueY/saveTargetValues`](domains/tag-b3752516.md#op-1d36cda43ff6) | saveTargetValuesUsingPOST | 批量导入目标值 |
| POST | [`/api/v1/appIndicator/appTargetValueY/settingTargetValue`](domains/tag-b3752516.md#op-c70399ba4d1f) | settingTargetValueUsingPOST_2 | 设置指标分配方式 |
| POST | [`/api/v1/appIndicator/appTargetValueY/updateTargetIndicator`](domains/tag-b3752516.md#op-85790b5b7a86) | updateTargetIndicatorUsingPOST | 修改指标信息 |

## 全院科室年度目标值（3）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/appTargetValueDeptY/getIndicatorTargetList`](domains/tag-d848068e.md#op-2fa1adf130c3) | getIndicatorTargetListUsingPOST_1 | 查询指标目标值列表 |
| POST | [`/api/v1/appIndicator/appTargetValueDeptY/saveTargetValue`](domains/tag-d848068e.md#op-3a94f454c382) | saveTargetValueUsingPOST_1 | 保存指标目标值 |
| POST | [`/api/v1/appIndicator/appTargetValueDeptY/settingTargetValue`](domains/tag-d848068e.md#op-40edc36cef7f) | settingTargetValueUsingPOST_1 | 设置指标分配方式 |

## 全院科室月度目标值（5）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/appTargetValueDeptM/getIndicatorTargetList`](domains/tag-6df72e16.md#op-66c4466e2641) | getIndicatorTargetListUsingPOST | 查询指标目标值列表 |
| POST | [`/api/v1/appIndicator/appTargetValueDeptM/getIndicatorTargetListReport`](domains/tag-6df72e16.md#op-4034b4902ccb) | getIndicatorTargetListReportUsingPOST | 查询指标目标值年报 |
| POST | [`/api/v1/appIndicator/appTargetValueDeptM/saveTargetValue`](domains/tag-6df72e16.md#op-d68e0c03113a) | saveTargetValueUsingPOST | 保存指标目标值 |
| POST | [`/api/v1/appIndicator/appTargetValueDeptM/settingTargetValue`](domains/tag-6df72e16.md#op-41f609afc6bd) | settingTargetValueUsingPOST | 设置指标分配方式 |
| POST | [`/api/v1/appIndicator/appTargetValueDeptM/targetValueCheck`](domains/tag-6df72e16.md#op-2d78aa6374a1) | targetValueCheckUsingPOST | 院区科室目标值核对 |

## 公共口径（43）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/appCaliberPublic/batch/import`](domains/tag-101dd116.md#op-cd109791347c) | importBatchUsingPOST | 批量导入 |
| POST | [`/api/v1/appIndicator/appCaliberPublic/confirmImport`](domains/tag-101dd116.md#op-23e3adf1661a) | confirmImportUsingPOST | 确认导入 |
| GET | [`/api/v1/appIndicator/appCaliberPublic/delete/{id}`](domains/tag-101dd116.md#op-47d862536314) | deletePublicCaliberUsingGET | 删除口径 |
| GET | [`/api/v1/appIndicator/appCaliberPublic/downLoad/caliberTemplate`](domains/tag-101dd116.md#op-69c01e9157db) | exportIndicatorDataUsingGET | 导出公共口径Excel模板 |
| POST | [`/api/v1/appIndicator/appCaliberPublic/exportBatch`](domains/tag-101dd116.md#op-b2d900af2979) | exportBatchUsingPOST | 批量导出 |
| GET | [`/api/v1/appIndicator/appCaliberPublic/generateAllEnableViewSql`](domains/tag-101dd116.md#op-9a96d7a597c1) | generateAllEnableViewSqlUsingGET | 为所有启用公共口径生成视图 |
| GET | [`/api/v1/appIndicator/appCaliberPublic/generateViewSql`](domains/tag-101dd116.md#op-654b3972ae2c) | generateViewSqlUsingGET | 生成视图 |
| GET | [`/api/v1/appIndicator/appCaliberPublic/getAllRefPublicCaliber`](domains/tag-101dd116.md#op-f06e983b468c) | getAllRefPublicCaliberUsingGET | 获取所有被引用的公共口径 |
| GET | [`/api/v1/appIndicator/appCaliberPublic/getDetail/{id}`](domains/tag-101dd116.md#op-9304d1057881) | getDetailUsingGET | 获取口径详情 |
| GET | [`/api/v1/appIndicator/appCaliberPublic/getOtherData/`](domains/tag-101dd116.md#op-49227fe57bc4) | getOtherDataUsingGET_7 | 查询三方导入的口径数据 |
| GET | [`/api/v1/appIndicator/appCaliberPublic/getOtherData/{id}`](domains/tag-101dd116.md#op-93036e1462aa) | getOtherDataUsingGET_15 | 查询三方导入的口径数据 |
| GET | [`/api/v1/appIndicator/appCaliberPublic/getPublicCaliberExtendDim`](domains/tag-101dd116.md#op-80c6df2db9c0) | getPublicCaliberExtendDimUsingGET | 获取公共口径扩展维度 |
| GET | [`/api/v1/appIndicator/appCaliberPublic/getPublicRef/{id}`](domains/tag-101dd116.md#op-2fb679a8b072) | getPublicRefUsingGET | 引用关系 列表接口 |
| POST | [`/api/v1/appIndicator/appCaliberPublic/import`](domains/tag-101dd116.md#op-70233535a1ea) | importCaliberPublicDataUsingPOST | 导入公共口径数据 |
| POST | [`/api/v1/appIndicator/appCaliberPublic/previewExtendSql`](domains/tag-101dd116.md#op-d53ac4b66ff4) | previewExtendSqlUsingPOST | 公共口径扩展sql预览 |
| POST | [`/api/v1/appIndicator/appCaliberPublic/previewSql`](domains/tag-101dd116.md#op-f41212b139f9) | previewSqlUsingPOST | 公共口径sql预览 |
| GET | [`/api/v1/appIndicator/appCaliberPublic/queryDwdAndDimTableList`](domains/tag-101dd116.md#op-14abb1f859c2) | queryDwdAndDimTableListUsingGET | 下拉框:获取dwd/dim表 |
| GET | [`/api/v1/appIndicator/appCaliberPublic/queryDwdAndDimTableTree`](domains/tag-101dd116.md#op-ba70a599612e) | queryDwdAndDimTableTreeUsingGET | 获取dwd/dim表及列信息 |
| POST | [`/api/v1/appIndicator/appCaliberPublic/queryPublicCaliberPageList`](domains/tag-101dd116.md#op-d1d247238360) | queryPublicCaliberPageListUsingPOST | 查询公共口分页列表 |
| GET | [`/api/v1/appIndicator/appCaliberPublic/queryPulibcCaliberTree`](domains/tag-101dd116.md#op-e589a7703f54) | dv_74 | dv:查询公共口径树 |
| GET | [`/api/v1/appIndicator/appCaliberPublic/queryTableColumn`](domains/tag-101dd116.md#op-f17909e999e6) | queryTableColumnUsingGET | 下拉框:获取表的列 |
| POST | [`/api/v1/appIndicator/appCaliberPublic/queryViewData`](domains/tag-101dd116.md#op-5a7baf417bcf) | queryViewDataUsingPOST | 查询视图数据 |
| POST | [`/api/v1/appIndicator/appCaliberPublic/save`](domains/tag-101dd116.md#op-85638fb835ce) | saveUsingPOST_1 | 保存 |
| GET | [`/api/v1/appIndicator/appCaliberPublic/updateTableSql/{tableNames}`](domains/tag-101dd116.md#op-e5d2cf287735) | getPublicRefUsingGET_1 | 更新表sql |
| POST | [`/api/v1/appIndicator/appCaliberPublic/validateSql`](domains/tag-101dd116.md#op-eb7aa31a69bf) | validateSqlUsingPOST | sql校验 |
| POST | [`/api/v1/appIndicator/appCaliberPublicCondition/delete/{ids}`](domains/tag-101dd116.md#op-5a71f469d8da) | dv_68 | dv:删除 |
| GET | [`/api/v1/appIndicator/appCaliberPublicCondition/get/{id}`](domains/tag-101dd116.md#op-9b4e33318254) | dv_69 | dv:获取单个信息 |
| POST | [`/api/v1/appIndicator/appCaliberPublicCondition/list`](domains/tag-101dd116.md#op-821d3833c677) | dv_70 | dv:分页查询 |
| POST | [`/api/v1/appIndicator/appCaliberPublicCondition/save`](domains/tag-101dd116.md#op-493732a2b624) | dv_71 | dv:保存 |
| GET | [`/api/v1/appIndicator/appCaliberPublicFromCondition/generateFromSql`](domains/tag-101dd116.md#op-aa4376f6b5cd) | generateFromSqlUsingGET | generateFromSql |
| GET | [`/api/v1/appIndicator/appCaliberPublicFromCondition/queryPublicExtendFromCondition`](domains/tag-101dd116.md#op-79926a1662f2) | queryPublicExtendFromConditionUsingGET | 查询公共口径扩展from配置 |
| GET | [`/api/v1/appIndicator/appCaliberPublicFromCondition/queryPublicFromCondition`](domains/tag-101dd116.md#op-cbd0975edb1e) | queryPublicFromConditionUsingGET | 查询公共口径from配置 |
| POST | [`/api/v1/appIndicator/appCaliberPublicFromCondition/savePublicExtendFromCondition`](domains/tag-101dd116.md#op-69a5e7ed3c7b) | savePublicExtendFromConditionUsingPOST | 保存公共口径扩展from配置 |
| POST | [`/api/v1/appIndicator/appCaliberPublicFromCondition/savePublicFromCondition`](domains/tag-101dd116.md#op-46e089b25cef) | savePublicFromConditionUsingPOST | 保存公共口径from配置 |
| GET | [`/api/v1/appIndicator/appCaliberPublicFromCondition/testGenerateFromCondition`](domains/tag-101dd116.md#op-5f12c01c9a92) | generateFromConditionUsingGET | generateFromCondition |
| POST | [`/api/v1/appIndicator/appCaliberPublicOtherData/delete/{ids}`](domains/tag-101dd116.md#op-929715e0c62e) | dv_86 | dv:删除 |
| GET | [`/api/v1/appIndicator/appCaliberPublicOtherData/get/{id}`](domains/tag-101dd116.md#op-9df1362e1b9c) | dv_87 | dv:获取单个信息 |
| POST | [`/api/v1/appIndicator/appCaliberPublicOtherData/list`](domains/tag-101dd116.md#op-d1e956374e14) | dv_88 | dv:分页查询 |
| POST | [`/api/v1/appIndicator/appCaliberPublicOtherData/save`](domains/tag-101dd116.md#op-ec0a5f307090) | dv_89 | dv:保存 |
| POST | [`/api/v1/appIndicator/appCaliberPublicTableMapping/delete/{ids}`](domains/tag-101dd116.md#op-883c385f8615) | dv_90 | dv:删除 |
| GET | [`/api/v1/appIndicator/appCaliberPublicTableMapping/get/{id}`](domains/tag-101dd116.md#op-ad920b58ac08) | dv_91 | dv:获取单个信息 |
| POST | [`/api/v1/appIndicator/appCaliberPublicTableMapping/list`](domains/tag-101dd116.md#op-eb0ab11eb0b7) | dv_92 | dv:分页查询 |
| POST | [`/api/v1/appIndicator/appCaliberPublicTableMapping/save`](domains/tag-101dd116.md#op-6967a10b586f) | dv_93 | dv:保存 |

## 公共口径和DVE绑定日志（3）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/appCaliberPublicDveBindLog/bindDveIndicatorCaliber`](domains/dve-e816009a.md#op-b5d3d830eb96) | dv_72 | dv:绑定DVE和公共口径关系 |
| GET | [`/api/v1/appIndicator/appCaliberPublicDveBindLog/getDveConfig/{publicCaliberId}`](domains/dve-e816009a.md#op-c5ea115cb4c2) | getDveConfigUsingGET | 获取公共口径对应的dve请求配置信息 |
| POST | [`/api/v1/appIndicator/appCaliberPublicDveBindLog/queryDveIndicatorCaliber`](domains/dve-e816009a.md#op-7657bcccfb57) | dv_73 | dv:请求查询dve口径 |

## 公共口径引用手动维护（7）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| GET | [`/api/v1/appIndicator/appCaliberPublicManual/delete/{id}`](domains/tag-4fb36937.md#op-4676ffd0f9c3) | dv_79 | dv:公共口径引用删除 |
| GET | [`/api/v1/appIndicator/appCaliberPublicManual/detail/{id}`](domains/tag-4fb36937.md#op-40851c903c8b) | dv_80 | dv:公共口径引用详情 |
| POST | [`/api/v1/appIndicator/appCaliberPublicManual/list/{publicId}`](domains/tag-4fb36937.md#op-4f635b590169) | dv_81 | dv:公共口径引用列表 |
| POST | [`/api/v1/appIndicator/appCaliberPublicManual/listCl`](domains/tag-4fb36937.md#op-4ccb60084721) | dv_82 | dv:表列名 |
| GET | [`/api/v1/appIndicator/appCaliberPublicManual/listCl/{tableName}`](domains/tag-4fb36937.md#op-ef3f98d57f45) | dv_83 | dv:表列名列表 |
| POST | [`/api/v1/appIndicator/appCaliberPublicManual/listSig`](domains/tag-4fb36937.md#op-8011fd256603) | dv_84 | dv:表列名siq |
| POST | [`/api/v1/appIndicator/appCaliberPublicManual/save`](domains/tag-4fb36937.md#op-f9cfd7566cdf) | dv_85 | dv:公共口径引用保存 |

## 决策因子指标（4）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/appDecisionFactorIndicator/delete/{ids}`](domains/tag-4f3d63bc.md#op-cc42bc7ab5f3) | dv_150 | dv:删除 |
| GET | [`/api/v1/appIndicator/appDecisionFactorIndicator/get/{id}`](domains/tag-4f3d63bc.md#op-297953cfdc1d) | dv_151 | dv:获取单个信息 |
| POST | [`/api/v1/appIndicator/appDecisionFactorIndicator/list`](domains/tag-4f3d63bc.md#op-366e3a3963af) | dv_152 | dv:分页查询 |
| POST | [`/api/v1/appIndicator/appDecisionFactorIndicator/save`](domains/tag-4f3d63bc.md#op-4a6e3146f698) | dv_153 | dv:保存 |

## 决策场景配置（5）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| GET | [`/api/v1/appIndicator/appDecisionSceneConfig/delete/{id}`](domains/tag-abf6fca6.md#op-9cb3e493f9d1) | deleteUsingGET_2 | 删除 |
| GET | [`/api/v1/appIndicator/appDecisionSceneConfig/get/{id}`](domains/tag-abf6fca6.md#op-6263b2366d29) | dv_158 | dv:获取单个信息 |
| POST | [`/api/v1/appIndicator/appDecisionSceneConfig/getIndicatorListByThemeCode`](domains/tag-abf6fca6.md#op-bfaf7a19caeb) | getIndicatorListByThemeCodeUsingPOST | 分页查询主题指标 |
| POST | [`/api/v1/appIndicator/appDecisionSceneConfig/list`](domains/tag-abf6fca6.md#op-55584d2fd8ea) | dv_159 | dv:分页查询 |
| POST | [`/api/v1/appIndicator/appDecisionSceneConfig/save`](domains/tag-abf6fca6.md#op-6dba959149f4) | dv_160 | dv:保存 |

## 决策影响指标（4）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/appDecisionInfluenceIndicator/delete/{ids}`](domains/tag-b738448b.md#op-596255e2cb67) | dv_154 | dv:删除 |
| GET | [`/api/v1/appIndicator/appDecisionInfluenceIndicator/get/{id}`](domains/tag-b738448b.md#op-bfb8f0275960) | dv_155 | dv:获取单个信息 |
| POST | [`/api/v1/appIndicator/appDecisionInfluenceIndicator/list`](domains/tag-b738448b.md#op-8f6180153c0f) | dv_156 | dv:分页查询 |
| POST | [`/api/v1/appIndicator/appDecisionInfluenceIndicator/save`](domains/tag-b738448b.md#op-87292dcf944e) | dv_157 | dv:保存 |

## 决策预测（1）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/appDecisionForecast/getIndicatorList`](domains/tag-994d8929.md#op-c6e0055e5f77) | getForecastIndicatorListUsingPOST | 预测列表 |

## 分析类型分类（5）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| GET | [`/api/v1/appIndicator/appAnalyzeCategory/delete/{id}`](domains/tag-e6f19082.md#op-c9923566bcca) | dv_2 | dv:删除 |
| GET | [`/api/v1/appIndicator/appAnalyzeCategory/get/{id}`](domains/tag-e6f19082.md#op-a34342c9853b) | dv_3 | dv:获取单个信息 |
| GET | [`/api/v1/appIndicator/appAnalyzeCategory/getTreeList`](domains/tag-e6f19082.md#op-e3d56b5575f5) | dv_4 | dv:获取分类列表树 |
| POST | [`/api/v1/appIndicator/appAnalyzeCategory/list`](domains/tag-e6f19082.md#op-b7d18fea913b) | dv_5 | dv:分页查询 |
| POST | [`/api/v1/appIndicator/appAnalyzeCategory/save`](domains/tag-e6f19082.md#op-f371e1b73065) | dv_6 | dv:保存 |

## 医院信息（22）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| GET | [`/api/v1/appIndicator/dimHospital/deptLevel/queryDeptList`](domains/tag-59e17571.md#op-25eda4aceb88) | queryDeptListUsingGET | 查询用户科室权限-新-和权限平台勾选挂钩 |
| GET | [`/api/v1/appIndicator/dimHospital/findDoctorInfoByDoctorId`](domains/tag-59e17571.md#op-6fa8168575fa) | findDoctorInfoByDoctorIdUsingGET | 根据医生Id获取医生信息 |
| GET | [`/api/v1/appIndicator/dimHospital/findDoctorInfoByDoctorNo`](domains/tag-59e17571.md#op-56b548e069c2) | findDoctorInfoByDoctorNoUsingGET | 根据医生工号获取医生信息 |
| POST | [`/api/v1/appIndicator/dimHospital/findMobileDetailDept`](domains/tag-59e17571.md#op-e55b2765fb14) | findMobileDetailDeptUsingPOST | 查询移动端明细科室 |
| POST | [`/api/v1/appIndicator/dimHospital/findMobileDetailDeptByLeveDeptKey`](domains/tag-59e17571.md#op-5fdc21ef17d3) | findMobileDetailDeptByLeveDeptKeyUsingPOST |  查询移动端明细科室基于各层级科室key |
| GET | [`/api/v1/appIndicator/dimHospital/list`](domains/tag-59e17571.md#op-a0da1ada4df8) | dv_441 | dv:查询所有医院 |
| GET | [`/api/v1/appIndicator/dimHospital/queryAllDeptlist`](domains/tag-59e17571.md#op-9fe04940a700) | queryAllDeptlistUsingGET | 查询所有科室 |
| GET | [`/api/v1/appIndicator/dimHospital/queryBdBoardDeptByUser`](domains/tag-59e17571.md#op-41515694507c) | queryBdBoardDeptByUserUsingGET | 北大看板定制用户科室查询 |
| POST | [`/api/v1/appIndicator/dimHospital/queryDeptByDeptNos`](domains/tag-59e17571.md#op-f0edc087d4a0) | queryDeptByDeptNosUsingPOST | 跟据deptNo查询查科室key |
| GET | [`/api/v1/appIndicator/dimHospital/queryDeptByUser`](domains/tag-59e17571.md#op-d8019497af23) | dv_442 | dv:查询用户科室信息 |
| GET | [`/api/v1/appIndicator/dimHospital/queryDeptListByHospitalAndScope`](domains/tag-59e17571.md#op-a55760153ac2) | queryDeptListByHospitalAndScopeUsingGET | 查询用户所有科室 |
| GET | [`/api/v1/appIndicator/dimHospital/queryDeptlist`](domains/tag-59e17571.md#op-d6378ed048c4) | dv_443 | dv:查询用户所有科室 |
| POST | [`/api/v1/appIndicator/dimHospital/queryHospitalByNo`](domains/tag-59e17571.md#op-7e927438f574) | queryHospitalByNoUsingPOST | 根据院区代码查询院区信息 |
| POST | [`/api/v1/appIndicator/dimHospital/queryHospitalByOrgNos`](domains/tag-59e17571.md#op-ab5a15eb6d2b) | queryHospitalByOrgNosUsingPOST | 根据机构代码查询院区信息 |
| GET | [`/api/v1/appIndicator/dimHospital/queryHospitalByUser`](domains/tag-59e17571.md#op-17b8ac668697) | dv_444 | dv:查询用户院区信息 |
| GET | [`/api/v1/appIndicator/dimHospital/queryHospitalList`](domains/tag-59e17571.md#op-09c9df02f996) | queryHospitalListUsingGET | 查询院区信息 |
| GET | [`/api/v1/appIndicator/dimHospital/queryHospitalListByScopeKey`](domains/tag-59e17571.md#op-d540903f93cf) | queryHospitalListByScopeKeyUsingGET | 查询院区信息 |
| GET | [`/api/v1/appIndicator/dimHospital/queryHospitalScopeList`](domains/tag-59e17571.md#op-780f0a9f2562) | queryHospitalScopeListUsingGET | 查询机构信息 |
| POST | [`/api/v1/appIndicator/dimHospital/queryMobileDept`](domains/tag-59e17571.md#op-622e0d8cb3c4) | queryMobileDeptUsingPOST | 查询移动端科室 |
| POST | [`/api/v1/appIndicator/dimHospital/queryMobileLevelDeptByDeptNo`](domains/tag-59e17571.md#op-46d20afe7bb1) | queryMobileLevelDeptByDeptNoUsingPOST | 查询移动端各层级科室 by Dept_no |
| GET | [`/api/v1/appIndicator/dimHospital/querySzyBoardDeptByUser`](domains/tag-59e17571.md#op-921f0246dede) | querySzyBoardDeptByUserUsingGET | 省中医看板定制用户科室查询 |
| POST | [`/api/v1/appIndicator/dimHospital/queryWardByWardNos`](domains/tag-59e17571.md#op-5099b461607c) | queryWardByWardNosUsingPOST | 跟据wardNo查询查病区key |

## 单指标按科室补录（2）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/appQiDeptValueY/list`](domains/tag-4410315d.md#op-82c96b1d4c54) | dv_396 | dv:分页查询 |
| GET | [`/api/v1/appIndicator/appQiDeptValueY/queryUserRoleIndicator`](domains/tag-4410315d.md#op-ed382ef11bf0) | queryUserRoleIndicatorUsingGET | 查询用户角色下的指标 |

## 即时分析-工具（4）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| GET | [`/api/v1/dataView/tool/clear`](domains/tag-e7e3af72.md#op-d1e95f638ccf) | clearUsingGET | 清除缓存 |
| POST | [`/api/v1/dataView/tool/getCalcParam`](domains/tag-e7e3af72.md#op-6cdf3651066f) | getCalcParamUsingPOST | 获取计算入参 |
| GET | [`/api/v1/dataView/tool/preCache`](domains/tag-e7e3af72.md#op-757459222b9e) | preCacheToolUsingGET | 手动更新 |
| POST | [`/api/v1/dataView/tool/update`](domains/tag-e7e3af72.md#op-b87f2e189442) | updateUsingPOST_1 | 更新某个指标维度 |

## 即时分析-指标（3）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/dataView/ga/caliber/getCaliberDetail`](domains/tag-14571221.md#op-5e0dd897d118) | getCaliberDetailUsingPOST | 获取指标口径详情信息 |
| POST | [`/api/v1/dataView/ga/caliber/getIndicatorListPage`](domains/tag-14571221.md#op-409b95291484) | getIndicatorListPageUsingPOST | 获取指标列表信息 |
| POST | [`/api/v1/dataView/ga/caliber/getIndicatorType`](domains/tag-14571221.md#op-c0e31148f41b) | getIndicatorTypeUsingPOST | 获取指标分类 |

## 即时分析-数据计算（3）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/dataView/ga/calculate/getData`](domains/tag-dcdcf027.md#op-e185e49eb007) | getDataUsingPOST | 获取计算结果 |
| POST | [`/api/v1/dataView/ga/calculate/getDimension`](domains/tag-dcdcf027.md#op-7f909623b984) | getDimensionUsingPOST | 获取维度表配置 |
| POST | [`/api/v1/dataView/ga/calculate/getDimensionPage`](domains/tag-dcdcf027.md#op-8dfa143ad6c7) | getDimensionPageUsingPOST | 获取维度表配置(分页) |

## 即时分析-模型（2）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| GET | [`/api/v1/dataView/ga/model/getTableColumn`](domains/tag-bb43cc11.md#op-48f2a79bfbd8) | dataView | dataView:获取表字段信息 |
| GET | [`/api/v1/dataView/ga/model/getTableList`](domains/tag-bb43cc11.md#op-436b13146445) | dataView_1 | dataView:获取表信息 |

## 历史数据导入（5）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/odr/import/fee`](domains/tag-8eaa7e74.md#op-a8cadaa58d76) | importResultValue3UsingPOST | 收入 |
| POST | [`/api/v1/odr/import/importBl`](domains/tag-8eaa7e74.md#op-7b9e17b3c397) | import5xBlUsingPOST | 导入5.x补录指标 |
| POST | [`/api/v1/odr/import/in`](domains/tag-8eaa7e74.md#op-864f2787efb5) | importResultValue2UsingPOST | 入院人次 |
| POST | [`/api/v1/odr/import/men`](domains/tag-8eaa7e74.md#op-b797c97aee37) | importResultValue4UsingPOST | 门急诊人次 |
| POST | [`/api/v1/odr/import/out`](domains/tag-8eaa7e74.md#op-e640c385e9f9) | importResultValue1UsingPOST | 出院人次 |

## 口径管理公共接口（45）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/appCaliber/common/batchDeleteTableColumn`](domains/tag-fc8584b3.md#op-c08f35dba86d) | batchDeleteTableColumnUsingPOST | 批量删除字段 |
| GET | [`/api/v1/appIndicator/appCaliber/common/copyStep`](domains/tag-fc8584b3.md#op-6db5ff7a1b54) | copyStepUsingGET | 复制步骤 |
| GET | [`/api/v1/appIndicator/appCaliber/common/copyTableChildInfo`](domains/tag-fc8584b3.md#op-6c71611f7336) | copyTableChildInfoUsingGET | 复制节点信息 |
| GET | [`/api/v1/appIndicator/appCaliber/common/deleteTempTableIndex`](domains/tag-fc8584b3.md#op-dabb8c29a232) | deleteTempTableIndexUsingGET | 删除临时表索引 |
| POST | [`/api/v1/appIndicator/appCaliber/common/exportNew/{ids}`](domains/tag-fc8584b3.md#op-2060792d4401) | exportUsingPOST_1 | 导出 |
| GET | [`/api/v1/appIndicator/appCaliber/common/functions`](domains/tag-fc8584b3.md#op-228f60876caf) | getFunctionsUsingGET | 获取所有列计算函数 |
| GET | [`/api/v1/appIndicator/appCaliber/common/generateAllMultiIndicatorDesc`](domains/tag-fc8584b3.md#op-f793dca201be) | generateAllMultiIndicatorDescUsingGET | generateAllMultiIndicatorDesc |
| GET | [`/api/v1/appIndicator/appCaliber/common/generateFieldCaliberDesc`](domains/tag-fc8584b3.md#op-6b8fa7509f23) | generateFieldCaliberDescUsingGET | generateFieldCaliberDesc |
| GET | [`/api/v1/appIndicator/appCaliber/common/generateMultiIndicatorDescByIndicatorId`](domains/tag-fc8584b3.md#op-5ab9b2a51cdd) | generateMultiIndicatorDescByIndicatorIdUsingGET | generateMultiIndicatorDescByIndicatorId |
| GET | [`/api/v1/appIndicator/appCaliber/common/getColumns`](domains/tag-fc8584b3.md#op-e4aef3d3bcea) | getColumnsUsingGET | 查询表字段信息 |
| GET | [`/api/v1/appIndicator/appCaliber/common/getDimDataByDimKey`](domains/tag-fc8584b3.md#op-af834489077f) | getDimDataByDimKeyUsingGET | 根据维度字典获取维度数据,tableType 0:维度表  1:其他表 |
| GET | [`/api/v1/appIndicator/appCaliber/common/getDimTableData`](domains/tag-fc8584b3.md#op-63968c04fd39) | dv_438 | dv:根据维度表获取维度数据 |
| GET | [`/api/v1/appIndicator/appCaliber/common/getMaxValue`](domains/tag-fc8584b3.md#op-cb62f167ed9c) | getMaxValueUsingGET | 查询表中指定字段的最大值 |
| GET | [`/api/v1/appIndicator/appCaliber/common/getOrganizationList`](domains/tag-fc8584b3.md#op-026b40651991) | listUsingGET | 查询所有医院 |
| GET | [`/api/v1/appIndicator/appCaliber/common/getRecentlyTable`](domains/tag-fc8584b3.md#op-6b026976d01f) | getRecentlyTableUsingGET | 查询最近使用的表 |
| POST | [`/api/v1/appIndicator/appCaliber/common/getSameTempTableColumns`](domains/tag-fc8584b3.md#op-00bd839c8db7) | getSameTempTableColumnsUsingPOST | 查询同名临时表的列 |
| GET | [`/api/v1/appIndicator/appCaliber/common/getStepDataSource`](domains/tag-fc8584b3.md#op-d8066aa08e03) | getStepDataSourceUsingGET | 查询步骤可视化的数据源 |
| GET | [`/api/v1/appIndicator/appCaliber/common/getTableAndCaliberPublic`](domains/tag-fc8584b3.md#op-536af7f20d6d) | getTableAndCaliberPublicUsingGET_1 | 查询表，0全部、1dwd&dim、2dwd、3dws、4dim、5dws&dim、6dwd&dws  7dw&dim |
| GET | [`/api/v1/appIndicator/appCaliber/common/getTableAndColumns`](domains/tag-fc8584b3.md#op-d4e116ae72a3) | getTableAndColumnsUsingGET_1 | 查询表和字段信息，0全部、1dwd&dim、2dwd 3dws、4dim 5dim&dws 6dw |
| GET | [`/api/v1/appIndicator/appCaliber/common/getTableEtlSql`](domains/tag-fc8584b3.md#op-77d700c0fb04) | getTableEtlSqlUsingGET | 获取EtlSql |
| GET | [`/api/v1/appIndicator/appCaliber/common/getTableInfos`](domains/tag-fc8584b3.md#op-39ed8a2b89ee) | getTableInfosUsingGET | 查询表，0全部、1dwd&dim、2dwd、3dws、4dim、5dws&dim、6dwd&dws  7dw&dim |
| GET | [`/api/v1/appIndicator/appCaliber/common/getTableList`](domains/tag-fc8584b3.md#op-035546e1ffad) | getDwsAndAdsTableInfosUsingGET | 获取DwsAndAdsTable |
| POST | [`/api/v1/appIndicator/appCaliber/common/import`](domains/tag-fc8584b3.md#op-3b5cc9f69808) | uploadResourceZipUsingPOST_2 | 导入 |
| GET | [`/api/v1/appIndicator/appCaliber/common/import/confirm`](domains/tag-fc8584b3.md#op-e1cdc7919abf) | confirmImportUsingGET | 确认导入 |
| GET | [`/api/v1/appIndicator/appCaliber/common/initCaliberDesc`](domains/tag-fc8584b3.md#op-7e6ebff40af8) | initCaliberDescUsingGET | initCaliberDesc |
| GET | [`/api/v1/appIndicator/appCaliber/common/initDwsAndAdsTable`](domains/tag-fc8584b3.md#op-525f228162d6) | getTableAndColumnsUsingGET | 初始化全部dwd/dws/ads表 |
| GET | [`/api/v1/appIndicator/appCaliber/common/initTableByNames`](domains/tag-fc8584b3.md#op-5d1c98ee831b) | initTableByNamesUsingGET | 初始化指定dwd/dws/ads表,多个表名逗号分隔 |
| GET | [`/api/v1/appIndicator/appCaliber/common/initTempTableColumnFrom`](domains/tag-fc8584b3.md#op-70d37b47978a) | initTempTableColumnFromUsingGET | 初始化列临时主表数据 |
| POST | [`/api/v1/appIndicator/appCaliber/common/multiNode/batchChildItem/import`](domains/tag-fc8584b3.md#op-a047733b8249) | multiNodeBatchImportUsingPOST | 多节点可视化批量导入(大zip包含多个子节点zip) |
| POST | [`/api/v1/appIndicator/appCaliber/common/multiNode/export`](domains/tag-fc8584b3.md#op-d4f8858e6297) | multiNodeExportUsingPOST | 多机构口径导出 |
| POST | [`/api/v1/appIndicator/appCaliber/common/multiNode/exportBatch`](domains/tag-fc8584b3.md#op-b0452bada32d) | batchExportUsingPOST_1 | 多节点可视化批量导出(逗号分隔) |
| POST | [`/api/v1/appIndicator/appCaliber/common/multiNode/exportByTableNames`](domains/tag-fc8584b3.md#op-6b2dcb8962d4) | exportByTableNamesUsingPOST | 根据表名批量导出可视化节点(每个节点一个zip包，打包成大zip) |
| POST | [`/api/v1/appIndicator/appCaliber/common/multiNode/import`](domains/tag-fc8584b3.md#op-774148cac363) | multiNodeImportUsingPOST | 多机构导入 |
| POST | [`/api/v1/appIndicator/appCaliber/common/multiNode/internal/exportBatch`](domains/tag-fc8584b3.md#op-c89c692bd598) | internalBatchExportUsingPOST_1 | 内部使用-多节点可视化批量导出(逗号分隔-两层zip) |
| POST | [`/api/v1/appIndicator/appCaliber/common/new/import`](domains/tag-fc8584b3.md#op-3e15c04f0779) | uploadResourceZipUsingPOST_1 | 交互导入 |
| GET | [`/api/v1/appIndicator/appCaliber/common/newInitTableByNames`](domains/tag-fc8584b3.md#op-85b9aa02b3c7) | newInitTableByNamesUsingGET | 初始化多节点的dws/ads表,多个表名逗号分隔 |
| GET | [`/api/v1/appIndicator/appCaliber/common/previewExecuteSql`](domains/tag-fc8584b3.md#op-dde59488decc) | previewExecuteSqlUsingGET | 查询执行的sql(公共口径替换会真实的sql) |
| GET | [`/api/v1/appIndicator/appCaliber/common/queryTableUsedTempTable`](domains/tag-fc8584b3.md#op-35e6364cfbc5) | queryTableUsedTempTableUsingGET | 查询dws/ads使用的临时表 |
| GET | [`/api/v1/appIndicator/appCaliber/common/queryTempTableDetailList`](domains/tag-fc8584b3.md#op-a85fdb4ca1a5) | queryTempTableIndexDetailListUsingGET | 查询dws/ads使用的临时表 |
| POST | [`/api/v1/appIndicator/appCaliber/common/refreshSourceTableName`](domains/tag-fc8584b3.md#op-12e82c9fcbe0) | refreshSourceTableNameUsingPOST | 刷新表名别名 |
| POST | [`/api/v1/appIndicator/appCaliber/common/saveColumnStatus`](domains/tag-fc8584b3.md#op-4a8215cb9425) | saveColumnStatusUsingPOST | 保存列状态 |
| POST | [`/api/v1/appIndicator/appCaliber/common/saveTempTableIndex`](domains/tag-fc8584b3.md#op-30dd164ef69c) | saveTempTableIndexUsingPOST_1 | 保存临时表索引 |
| POST | [`/api/v1/appIndicator/appCaliber/common/updateTableStatus`](domains/tag-fc8584b3.md#op-2009a526e306) | updateTableStatusUsingPOST | 修改表状态(启用/停用) |
| GET | [`/api/v1/appIndicator/appCaliber/common/v2/generateAllCaliberDesc`](domains/tag-fc8584b3.md#op-875ee692ca8e) | generateAllIndicatorDescUsingGET | generateAllIndicatorDesc |
| GET | [`/api/v1/appIndicator/appCaliber/common/v2/generateSingleIndicatorDesc`](domains/tag-fc8584b3.md#op-698ce7917e0c) | generateSingleIndicatorDescUsingGET | generateSingleIndicatorDesc |

## 口径脚本执行（6）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| GET | [`/api/v1/appIndicator/appCaliberTableScript/execScript`](domains/tag-9e52558a.md#op-e95c0bdb1aba) | execScriptUsingGET | 执行脚本 |
| GET | [`/api/v1/appIndicator/appCaliberTableScript/fileDownLoad`](domains/tag-9e52558a.md#op-3e3719f1a5f1) | logDownLoadUsingGET | 日志下载 |
| GET | [`/api/v1/appIndicator/appCaliberTableScript/getTableScript`](domains/tag-9e52558a.md#op-72ab749b2887) | getTableScriptUsingGET | 获取表的脚本执行相关信息 |
| GET | [`/api/v1/appIndicator/appCaliberTableScript/logFileList`](domains/tag-9e52558a.md#op-6b89f325deaf) | logFileListUsingGET | 日志文件列表 |
| GET | [`/api/v1/appIndicator/appCaliberTableScript/logPreview`](domains/tag-9e52558a.md#op-4e1c76aca3dc) | logPreviewUsingGET | 日志预览 |
| POST | [`/api/v1/appIndicator/appCaliberTableScript/save`](domains/tag-9e52558a.md#op-e8693cfd6f45) | saveUsingPOST_7 | 保存 |

## 可视化分步骤配置（5）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/appCaliberTableInfoPlanStep/delete/{ids}`](domains/tag-7e4cd75a.md#op-f72d16c34b95) | dv_115 | dv:删除 |
| GET | [`/api/v1/appIndicator/appCaliberTableInfoPlanStep/get/{id}`](domains/tag-7e4cd75a.md#op-20d651f1cb0e) | dv_116 | dv:获取单个信息 |
| POST | [`/api/v1/appIndicator/appCaliberTableInfoPlanStep/list`](domains/tag-7e4cd75a.md#op-a06e1f7045f5) | dv_117 | dv:分页查询 |
| POST | [`/api/v1/appIndicator/appCaliberTableInfoPlanStep/save`](domains/tag-7e4cd75a.md#op-7042f4a568ac) | dv_118 | dv:保存 |
| GET | [`/api/v1/appIndicator/appCaliberTableInfoPlanStep/syncOldDwsData`](domains/tag-7e4cd75a.md#op-88119419913f) | syncOldDwsDataUsingGET | 同步老的dws数据到多机构 |

## 固化审核日志（1）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/frozen/reviewLog/list`](domains/tag-3287a027.md#op-3d79cd6c2e03) | dv_342 | dv:获取固化日志列表 |

## 固化指标数据审核（7）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/frozen/review/batchPass`](domains/tag-cb337cbc.md#op-617816335839) | dv_333 | dv:批量审核通过 |
| GET | [`/api/v1/appIndicator/frozen/review/detail`](domains/tag-cb337cbc.md#op-fe285efa1f16) | dv_339 | dv:获取角色指定月份的所有指标审核详情列表 |
| POST | [`/api/v1/appIndicator/frozen/review/pass`](domains/tag-cb337cbc.md#op-de6aec29a551) | dv_337 | dv:审核通过(单条) |
| POST | [`/api/v1/appIndicator/frozen/review/pendingPageList`](domains/tag-cb337cbc.md#op-45b2d42bac7d) | dv_334 | dv:分页获取审核列表 |
| POST | [`/api/v1/appIndicator/frozen/review/progress`](domains/tag-cb337cbc.md#op-724e2de48e04) | dv_335 | dv:获取审核进度 |
| POST | [`/api/v1/appIndicator/frozen/review/regenerate`](domains/tag-cb337cbc.md#op-2204ca96dd79) | dv_336 | dv:重新生成待审核 |
| POST | [`/api/v1/appIndicator/frozen/review/reject`](domains/tag-cb337cbc.md#op-757213abe955) | dv_338 | dv:审核驳回 |

## 固化指标清单（5）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| GET | [`/api/v1/appIndicator/frozen/indicatorList/direct-source-tables`](domains/tag-1768883a.md#op-8d70e4af9e74) | dv_329 | dv:查询所有直接依赖的源表名称列表 |
| POST | [`/api/v1/appIndicator/frozen/indicatorList/list`](domains/tag-1768883a.md#op-01d4c067e3a2) | dv_328 | dv:获取固化指标列表 |
| POST | [`/api/v1/appIndicator/frozen/indicatorList/saveAllRoles`](domains/tag-1768883a.md#op-b7edc3703b9d) | dv_330 | dv:保存全部指标口径审核角色分配 |
| POST | [`/api/v1/appIndicator/frozen/indicatorList/saveRoles`](domains/tag-1768883a.md#op-35f824d4640c) | dv_331 | dv:保存审核角色分配 |
| POST | [`/api/v1/appIndicator/frozen/indicatorList/sync`](domains/tag-1768883a.md#op-216f15ea403b) | dv_332 | dv:同步指标固化清单 |

## 固化月份（2）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| GET | [`/api/v1/appIndicator/frozen/month/list`](domains/tag-872ecba2.md#op-83c7323f2b97) | dv_341 | dv:获取已固化月份列表 |
| GET | [`/api/v1/appIndicator/frozen/month/minMaxMonthDate`](domains/tag-872ecba2.md#op-37865e58770e) | dv_340 | dv:获取已固化月份的最小最大值 |

## 固化表映射关系管理（7）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/frozen/caliberTableMapping/delete`](domains/tag-39d8b463.md#op-1d7ab23da2de) | dv_123 | dv:删除指标口径和对应的表映射 |
| POST | [`/api/v1/appIndicator/frozen/caliberTableMapping/list`](domains/tag-39d8b463.md#op-ca246b88689f) | dv_124 | dv:查询映射列表 |
| POST | [`/api/v1/appIndicator/frozen/caliberTableMapping/logList`](domains/tag-39d8b463.md#op-225d4affe524) | dv_125 | dv:查询映射操作日志 |
| POST | [`/api/v1/appIndicator/frozen/caliberTableMapping/parseFromScreen`](domains/tag-39d8b463.md#op-341cf9b17f33) | dv_126 | dv:从画布解析映射 |
| POST | [`/api/v1/appIndicator/frozen/caliberTableMapping/processCaliberCodes`](domains/tag-39d8b463.md#op-7500be3baabb) | dv_127 | dv:根据口径编码列表解析映射 |
| POST | [`/api/v1/appIndicator/frozen/caliberTableMapping/save`](domains/tag-39d8b463.md#op-bac2d0795237) | dv_128 | dv:保存映射记录 |
| POST | [`/api/v1/appIndicator/frozen/caliberTableMapping/updateEndTime`](domains/tag-39d8b463.md#op-58efa197682f) | dv_129 | dv:更新数据截止日期 |

## 固化表清单（1）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/frozen/tableList/list`](domains/tag-eb0f690e.md#op-52a29c427795) | dv_343 | dv:获取固化表列表 |

## 字段血缘关系（4）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/appBloodColumnRelation/delete/{ids}`](domains/tag-2b4c3f5d.md#op-80c60045c76e) | dv_20 | dv:删除 |
| GET | [`/api/v1/appIndicator/appBloodColumnRelation/get/{id}`](domains/tag-2b4c3f5d.md#op-078a6f40f8ba) | dv_21 | dv:获取单个信息 |
| POST | [`/api/v1/appIndicator/appBloodColumnRelation/list`](domains/tag-2b4c3f5d.md#op-b695afc1c8bf) | dv_22 | dv:分页查询 |
| POST | [`/api/v1/appIndicator/appBloodColumnRelation/save`](domains/tag-2b4c3f5d.md#op-7ff337f9e3c0) | dv_23 | dv:保存 |

## 对外API（1）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/mobile/menu`](domains/api-84e15a25.md#op-2bfb88d8a347) | queryMobileMenuUsingPOST | 查询移动BI的菜单 |

## 工具（3）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| GET | [`/api/v1/tool/getDependIndicator`](domains/tag-a72ef18d.md#op-127f41aa251b) | getDependIndicatorUsingGET | 依据口径id查询依赖指标 |
| GET | [`/api/v1/tool/getDependIndicator2`](domains/tag-a72ef18d.md#op-05dad34c3e4d) | getDependIndicator2UsingGET | 查询依赖指标 |
| GET | [`/api/v1/tool/updateCompositeCaliberConfig`](domains/tag-a72ef18d.md#op-89b1e5c1b769) | updateCompositeCaliberConfigUsingGET | 更新-复合指标-配置 |

## 应用主题指标管理（10）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| GET | [`/api/v1/appIndicator/appIndicatorTheme/add/indicatorThemeRelation`](domains/tag-222e43ed.md#op-fb6a21576e91) | addIndicatorThemeRelationUsingGET | 批量初始化指标口径和应用域关系 |
| POST | [`/api/v1/appIndicator/appIndicatorTheme/delete/{ids}`](domains/tag-222e43ed.md#op-bc97688a3b2f) | dv_391 | dv:删除 |
| GET | [`/api/v1/appIndicator/appIndicatorTheme/get/{id}`](domains/tag-222e43ed.md#op-0162afd86ab1) | getByIdUsingGET_7 | 获取单个信息 |
| POST | [`/api/v1/appIndicator/appIndicatorTheme/getDimSupplementIndicatorListByTheme`](domains/tag-222e43ed.md#op-42e4c607543a) | getDimSupplementIndicatorListByThemeUsingPOST | 根据主题查询补录指标 |
| POST | [`/api/v1/appIndicator/appIndicatorTheme/getIndicatorListByTheme`](domains/tag-222e43ed.md#op-34b09ec0e85c) | getIndicatorListByThemeUsingPOST | 根据主题查询指标列表 |
| POST | [`/api/v1/appIndicator/appIndicatorTheme/getIndicatorListByTheme/export`](domains/tag-222e43ed.md#op-e273ba0db7ff) | getIndicatorListByThemeAndExportUsingPOST | 根据主题查询指标列表,然后默认导出选择的指标 |
| POST | [`/api/v1/appIndicator/appIndicatorTheme/list`](domains/tag-222e43ed.md#op-180e77f0744e) | pageListUsingPOST_8 | 分页查询 |
| POST | [`/api/v1/appIndicator/appIndicatorTheme/save`](domains/tag-222e43ed.md#op-f8fc1ce27ebf) | saveUsingPOST_12 | 保存 |
| POST | [`/api/v1/appIndicator/appIndicatorTheme/saveIndicatorSeqNo`](domains/tag-222e43ed.md#op-084d9583cfae) | saveIndicatorSeqNoUsingPOST | 保存应用指标顺序 |
| POST | [`/api/v1/appIndicator/appIndicatorTheme/saveThemeIndicator`](domains/tag-222e43ed.md#op-f95e6ac90df1) | saveThemeIndicatorUsingPOST | 保存主题查询指标 |

## 应用主题管理（7）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/appApplicationTheme/delete/{id}`](domains/tag-3bebe72c.md#op-a55836563427) | deleteUsingPOST | 删除 |
| GET | [`/api/v1/appIndicator/appApplicationTheme/get/{id}`](domains/tag-3bebe72c.md#op-66abc44aa228) | getByIdUsingGET | 获取单个信息 |
| GET | [`/api/v1/appIndicator/appApplicationTheme/getThemeTree`](domains/tag-3bebe72c.md#op-9de571f203f4) | getThemeTreeUsingGET | 获取主题树形结构 |
| POST | [`/api/v1/appIndicator/appApplicationTheme/list`](domains/tag-3bebe72c.md#op-da008169e71a) | pageListUsingPOST | 分页查询 |
| GET | [`/api/v1/appIndicator/appApplicationTheme/queryMobileThemeList`](domains/tag-3bebe72c.md#op-5d4b4e0a8a37) | queryMobileThemeListUsingGET | 获取移动端主题列表 |
| POST | [`/api/v1/appIndicator/appApplicationTheme/save`](domains/tag-3bebe72c.md#op-f6473a7378ad) | saveUsingPOST | 保存 |
| POST | [`/api/v1/appIndicator/appApplicationTheme/setThemeIcon`](domains/tag-3bebe72c.md#op-9ade27547e9a) | setThemeIconUsingPOST | 设置移动主题icon |

## 指标（8）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/getData`](domains/tag-1dfc810a.md#op-92444f2d31a6) | 指标 | 指标:主题计算 |
| POST | [`/api/v1/indicator/calc`](domains/tag-1dfc810a.md#op-f718290e750e) | indicatorSsCalcUsingPOST_1 | :实时指标计算 |
| POST | [`/api/v1/list`](domains/tag-1dfc810a.md#op-b6c9ea2f1efc) | pageListUsingPOST_15 | :分页查询 |
| POST | [`/api/v1/listall`](domains/tag-1dfc810a.md#op-7a7745ccd588) | listUsingPOST_2 | :列表查询 |
| POST | [`/api/v1/pageListByTheme`](domains/tag-1dfc810a.md#op-28baab9dc6e6) | pageListByThemeUsingPOST_2 | 根据主题分页查询指标 |
| POST | [`/api/v1/portal/indicator_gather_index/calc/by_example`](domains/tag-1dfc810a.md#op-a40b5e284a1e) | indicatorCalcUsingPOST_1 | :指标计算 |
| POST | [`/api/v1/portal/indicator_gather_index/drill_down/by_example`](domains/tag-1dfc810a.md#op-07222d308b6a) | indicatorDrillDownUsingPOST | :指标计算 |
| POST | [`/api/v1/portal/indicator_gather_index/get/by_indicator_gather_index_id`](domains/tag-1dfc810a.md#op-687eac2f3b39) | getIndicatorGatherDetailUsingPOST_1 | :指标详情 |

## 指标ADS表关系（5）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/appIndicatorAdsRelation/delete/{ids}`](domains/ads-3aa1bb7c.md#op-588996814c72) | dv_347 | dv:删除 |
| GET | [`/api/v1/appIndicator/appIndicatorAdsRelation/get/{id}`](domains/ads-3aa1bb7c.md#op-6356e9fcae70) | dv_348 | dv:获取单个信息 |
| GET | [`/api/v1/appIndicator/appIndicatorAdsRelation/getByIndicatorBusinessCode`](domains/ads-3aa1bb7c.md#op-d67098eff93a) | dv_349 | dv:根据指标代码查询ADS关系 |
| POST | [`/api/v1/appIndicator/appIndicatorAdsRelation/list`](domains/ads-3aa1bb7c.md#op-891807f38145) | dv_350 | dv:分页查询 |
| POST | [`/api/v1/appIndicator/appIndicatorAdsRelation/save`](domains/ads-3aa1bb7c.md#op-76cb0e7148ba) | dv_351 | dv:保存 |

## 指标v2（11）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v2/appIndicator/exception/notify`](domains/v2-b534b80f.md#op-7847a0029edc) | notifyUsingPOST | 异常指标上报 |
| POST | [`/api/v2/appIndicator/limitAuth`](domains/v2-b534b80f.md#op-4223a5772dd4) | limitAuthUsingPOST | 指标鉴权 |
| POST | [`/api/v2/appIndicator/limitCalculation`](domains/v2-b534b80f.md#op-099ffcf8ca79) | calculationUsingPOST_1 | 指标鉴权-有范围的指标计算 |
| POST | [`/api/v2/getIndicatorListByPermission`](domains/v2-b534b80f.md#op-ec19187a641e) | getIndicatorListByPermissionUsingPOST | 根据菜单权限查询指标 |
| POST | [`/api/v2/indicator/calc`](domains/v2-b534b80f.md#op-a630029fd801) | indicatorSsCalcUsingPOST | :实时指标计算 |
| POST | [`/api/v2/indicator/getIndicatorDetail`](domains/v2-b534b80f.md#op-4c203a5cf6a3) | getIndicatorDetailUsingPOST | 指标信息 |
| POST | [`/api/v2/listall`](domains/v2-b534b80f.md#op-5fa72b6fbfbb) | listUsingPOST_1 | 查询所有指标列表 |
| POST | [`/api/v2/pageList`](domains/v2-b534b80f.md#op-1ea55255aaaf) | pageListUsingPOST_14 | 分页查询指标 |
| POST | [`/api/v2/pageListByTheme`](domains/v2-b534b80f.md#op-43afc9bd7ee8) | pageListByThemeUsingPOST_1 | 根据主题分页查询指标 |
| POST | [`/api/v2/portal/indicator_gather_index/calc/by_example`](domains/v2-b534b80f.md#op-afb125008f2f) | indicatorCalcUsingPOST | 指标计算 |
| POST | [`/api/v2/portal/indicator_gather_index/get/by_indicator_gather_index_id`](domains/v2-b534b80f.md#op-678330706641) | getIndicatorGatherDetailUsingPOST | :指标详情 |

## 指标体系（1）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| GET | [`/api/v1/appIndicator/appCategory/list`](domains/tag-192cf6d0.md#op-7534c72ae855) | dv_138 | dv:查询所有体系 |

## 指标信息（31）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/appendIndicatorDimension`](domains/tag-dda04384.md#op-3d15ac25ae9f) | appendIndicatorDimensionUsingPOST | 批量更新指标维度 |
| POST | [`/api/v1/appIndicator/caliber/detail`](domains/tag-dda04384.md#op-8aeb4286862f) | getIndicatorCaliberDetailUsingPOST | 指标口径详情 |
| POST | [`/api/v1/appIndicator/caliberDefine/import`](domains/tag-dda04384.md#op-b9e6fd71fb9f) | caliberDefineImportUsingPOST | 口径导入 |
| POST | [`/api/v1/appIndicator/downLoad/indicatorCaliberInfo`](domains/tag-dda04384.md#op-6dbb3cdded95) | downIndicatorCaliberInfoUsingPOST | 下载指标信息Excel |
| GET | [`/api/v1/appIndicator/get/{id}`](domains/tag-dda04384.md#op-191279051bbc) | dv_381 | dv:获取单个信息 |
| GET | [`/api/v1/appIndicator/getDependExpressInfo/{caliberCode}`](domains/tag-dda04384.md#op-ab5694b936da) | getDependExpressInfoUsingGET | 复合指标计算公式转换 |
| POST | [`/api/v1/appIndicator/getDimValueByDimName`](domains/tag-dda04384.md#op-6a7c92a29e6b) | getDimValueByDimNameUsingPOST | 根据维度名称获取维度值 |
| GET | [`/api/v1/appIndicator/getIndicatorConfig/{caliberCodes}`](domains/tag-dda04384.md#op-06a6e90789bc) | getIndicatorConfigUsingGET | 指标对应总览信息 |
| GET | [`/api/v1/appIndicator/getIndicatorOverview/config`](domains/tag-dda04384.md#op-daef9c5f263e) | getIndicatorOverviewConfigUsingGET | 获取指标总览-配置信息 |
| GET | [`/api/v1/appIndicator/getIndicatorOverview/saveSchedulingResultY`](domains/tag-dda04384.md#op-0f5a283eedc1) | saveSchedulingResultYUsingGET | 指标总览-指定年份，计算该年度的概览数据 |
| GET | [`/api/v1/appIndicator/getIndicatorOverview/specifiedYearResult/{year}`](domains/tag-dda04384.md#op-fc6894d5b048) | specifiedYearResultUsingGET | 指标总览-指定年份，计算该年度的概览数据 |
| GET | [`/api/v1/appIndicator/getIndicatorOverviewConfigInfo/{themeType}`](domains/tag-dda04384.md#op-81e56adc7bb7) | getIndicatorOverviewConfigInfoUsingGET | 指标总览配置信息 |
| POST | [`/api/v1/appIndicator/getIndicatorOverviewDataByParentCode`](domains/tag-dda04384.md#op-82b8ca8cf537) | getIndicatorOverviewDataByParentCodeUsingPOST | 获取指标总览节点指标数据 |
| GET | [`/api/v1/appIndicator/getIndicatorOverviewMenuByParentCode/{pCode}/{themeType}`](domains/tag-dda04384.md#op-19717de58674) | getIndicatorOverviewMenuByParentCodeUsingGET | 获取指标总览子菜单 |
| POST | [`/api/v1/appIndicator/indicator/dkjUpdateMapping`](domains/tag-dda04384.md#op-46461331ec18) | dkjUpdateMappingUsingPOST | 升级多口径版本新旧指标映射 |
| POST | [`/api/v1/appIndicator/indicator/export/`](domains/tag-dda04384.md#op-ad0fd400f7a1) | exportUsingPOST | 导出 |
| POST | [`/api/v1/appIndicator/indicator/exportBatch/`](domains/tag-dda04384.md#op-bd9676f7f671) | batchExportUsingPOST | 批量导出 |
| POST | [`/api/v1/appIndicator/indicator/exportCaliberDefines`](domains/tag-dda04384.md#op-4f26da22ae32) | exportCaliberDefinesUsingPOST | 导出口径 |
| POST | [`/api/v1/appIndicator/indicator/exportNew/`](domains/tag-dda04384.md#op-43ebe72c6559) | exportNewUsingPOST | 导出 |
| GET | [`/api/v1/appIndicator/indicator/generate/{ids}`](domains/tag-dda04384.md#op-f8c246b4f10a) | generateSqlUsingGET | 生成增量指标sql语句 |
| POST | [`/api/v1/appIndicator/indicator/import`](domains/tag-dda04384.md#op-978da6a288c2) | uploadResourceZipUsingPOST | 导入 |
| POST | [`/api/v1/appIndicator/indicator/internal/exportBatch`](domains/tag-dda04384.md#op-c821015a16d4) | internalBatchExportUsingPOST | 内部使用-批量导出(逗号分隔-两层zip) |
| POST | [`/api/v1/appIndicator/overview/calc`](domains/tag-dda04384.md#op-c82773dd760b) | calcUsingPOST | 指标计算-指标总览使用 |
| POST | [`/api/v1/appIndicator/overview/calc2`](domains/tag-dda04384.md#op-344dc0165dde) | calc2UsingPOST | 指标计算-指标总览使用 |
| POST | [`/api/v1/appIndicator/queryAllIndicatorDefines`](domains/tag-dda04384.md#op-5e6595d3b43c) | queryAllIndicatorsUsingPOST | 查询所有指标及口径 |
| POST | [`/api/v1/appIndicator/queryAtomicRelations`](domains/tag-dda04384.md#op-2d7c6e9c951b) | queryAtomicRelationsUsingPOST | 分页查询指标原子关联 |
| POST | [`/api/v1/appIndicator/queryIndicatorRolesPaged`](domains/tag-dda04384.md#op-e83fb7643c61) | queryIndicatorRolesPagedUsingPOST | 查找指标角色信息列表 |
| POST | [`/api/v1/appIndicator/saveBlIndicator`](domains/tag-dda04384.md#op-c85c494d1090) | saveIndicatorInfoUsingPOST_2 | 更新补录指标 |
| POST | [`/api/v1/appIndicator/saveIndicatorRole`](domains/tag-dda04384.md#op-0b18ddd733db) | saveIndicatorRoleUsingPOST | 保存指标补录角色 |
| POST | [`/api/v1/appIndicator/searchIndicator`](domains/tag-dda04384.md#op-56210d35b854) | searchIndicatorUsingPOST | 检索知识库指标 |
| GET | [`/api/v1/appIndicator/test/generateCode`](domains/tag-dda04384.md#op-206579f3947c) | testUsingGET | test |

## 指标口径名称定义（10）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/appIndicatorCaliberDefine/delete/{ids}`](domains/tag-749b71dd.md#op-115dd8f23898) | dv_368 | dv:删除 |
| GET | [`/api/v1/appIndicator/appIndicatorCaliberDefine/get/{id}`](domains/tag-749b71dd.md#op-c91a7a592866) | dv_369 | dv:获取单个信息 |
| GET | [`/api/v1/appIndicator/appIndicatorCaliberDefine/getCaliberDependencyGraph`](domains/tag-749b71dd.md#op-a01a78421ddb) | dv_370 | dv:获取口径依赖图（扁平化节点+连线格式，递归查询复合口径的所有子级） |
| GET | [`/api/v1/appIndicator/appIndicatorCaliberDefine/getDfTableLineage`](domains/tag-749b71dd.md#op-140d15bdcb2a) | getDfTableLineageUsingGET | 更新口径引导式交付-数据来源 |
| POST | [`/api/v1/appIndicator/appIndicatorCaliberDefine/getDimFieldMappingList`](domains/tag-749b71dd.md#op-7378169a6538) | dv_371 | dv:获取口径的维度字段 |
| GET | [`/api/v1/appIndicator/appIndicatorCaliberDefine/getTableLineageGraph`](domains/tag-749b71dd.md#op-ee5a2c21fc0f) | dv_372 | dv:获取口径的血缘图（扁平化节点+连线格式） |
| POST | [`/api/v1/appIndicator/appIndicatorCaliberDefine/list`](domains/tag-749b71dd.md#op-77e4e3afd614) | dv_373 | dv:分页查询 |
| POST | [`/api/v1/appIndicator/appIndicatorCaliberDefine/save`](domains/tag-749b71dd.md#op-fd3b7f8377c9) | dv_374 | dv:保存 |
| POST | [`/api/v1/appIndicator/appIndicatorCaliberDefine/screenIndicator/downLoad`](domains/tag-749b71dd.md#op-e236c48da73a) | exportIndicatorDataUsingPOST | 导出Excel指标数据 |
| POST | [`/api/v1/appIndicator/appIndicatorCaliberDefine/updateCaliberDefineSource`](domains/tag-749b71dd.md#op-11cc58b9d3ac) | dv_375 | dv:更新口径引导式交付-数据来源 |

## 指标域管理（11）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| GET | [`/api/v1/appIndicator/domain/delete/{id}`](domains/tag-3454eca3.md#op-30ce887783fe) | dv_376 | dv:删除 |
| GET | [`/api/v1/appIndicator/domain/get/{id}`](domains/tag-3454eca3.md#op-67a6dc708f23) | dv_377 | dv:获取单个信息 |
| POST | [`/api/v1/appIndicator/domain/getDomainCode`](domains/tag-3454eca3.md#op-240e40f7ca30) | dv_378 | dv:生成域编码 |
| GET | [`/api/v1/appIndicator/domain/getDomainsByIndicatorId`](domains/tag-3454eca3.md#op-b1289a9c74a2) | getDomainsByIndicatorIdUsingGET | 根据指标查询所属的域 |
| POST | [`/api/v1/appIndicator/domain/getIndicatorListByBusiDomain`](domains/tag-3454eca3.md#op-965a42c6ba4a) | getIndicatorListByBusiDomainUsingPOST | 根据业务域查询指标列表，标识已选指标 |
| POST | [`/api/v1/appIndicator/domain/getIndicatorListByDomain`](domains/tag-3454eca3.md#op-cea2e3b6a4f3) | getIndicatorListByDomainUsingPOST | 根据域查询指标列表 |
| GET | [`/api/v1/appIndicator/domain/queryList`](domains/tag-3454eca3.md#op-a74957a91642) | dv_379 | dv:查询域结构树数据 |
| POST | [`/api/v1/appIndicator/domain/save`](domains/tag-3454eca3.md#op-7d71a8f37f3b) | dv_380 | dv:保存 |
| POST | [`/api/v1/appIndicator/domain/saveDomainIndicators`](domains/tag-3454eca3.md#op-4b6ad43e8a94) | saveDomainIndicatorsUsingPOST | 更新规范域的指标 |
| POST | [`/api/v1/appIndicator/domain/saveIndicatorDomain`](domains/tag-3454eca3.md#op-099b351b8fbc) | saveIndicatorDomainUsingPOST | 更新指标的规范域 |
| POST | [`/api/v1/appIndicator/domain/saveIndicatorStandardName`](domains/tag-3454eca3.md#op-fef3b3ad51f4) | saveIndicatorStandardNameUsingPOST | 保存指标的标准名称 |

## 指标异常管理（9）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/exception/batchSaveConfig`](domains/tag-d9d99bf9.md#op-38991549332c) | batchSaveConfigUsingPOST | 批量设置展示信息 |
| POST | [`/api/v1/appIndicator/exception/batchSaveHandleStatus`](domains/tag-d9d99bf9.md#op-308ade46152c) | saveHandleStatusUsingPOST | 批量设置处理状态 |
| POST | [`/api/v1/appIndicator/exception/delete/{ids}`](domains/tag-d9d99bf9.md#op-c841322ff81e) | deleteUsingPOST_6 | 删除 |
| GET | [`/api/v1/appIndicator/exception/get/{id}`](domains/tag-d9d99bf9.md#op-3168c3337497) | getByIdUsingGET_5 | 获取单个信息 |
| GET | [`/api/v1/appIndicator/exception/getConfig`](domains/tag-d9d99bf9.md#op-890b950c1a34) | getConfigUsingGET | 获取配置信息 |
| GET | [`/api/v1/appIndicator/exception/getErrorIndicator`](domains/tag-d9d99bf9.md#op-3dbaafe424b7) | getErrorIndicatorUsingGET | 获取指标异常信息 |
| POST | [`/api/v1/appIndicator/exception/list`](domains/tag-d9d99bf9.md#op-5e55e403269f) | pageListUsingPOST_7 | 分页查询 |
| POST | [`/api/v1/appIndicator/exception/save`](domains/tag-d9d99bf9.md#op-9426bfe212d5) | saveUsingPOST_8 | 保存 |
| POST | [`/api/v1/appIndicator/exception/saveConfig`](domains/tag-d9d99bf9.md#op-719b19dad451) | saveUsingPOST_9 | 保存配置信息 |

## 指标总览（11）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/overview/cancelGroup`](domains/tag-3841187c.md#op-0ff48c77a805) | cancelGroupUsingPOST | 取消分组 |
| POST | [`/api/v1/appIndicator/overview/config/import`](domains/tag-3841187c.md#op-084cf0675e0f) | importConfigUsingPOST | 导入Excel配置 |
| POST | [`/api/v1/appIndicator/overview/delete`](domains/tag-3841187c.md#op-b367e85e7caf) | deleteUsingPOST_8 | 删除 |
| POST | [`/api/v1/appIndicator/overview/getIndicatorInfo`](domains/tag-3841187c.md#op-7366762386e9) | getIndicatorInfoUsingPOST | 获取指标信息 |
| GET | [`/api/v1/appIndicator/overview/getOverviewIndicatorAndDirConfig/{menuCode}/{themeType}`](domains/tag-3841187c.md#op-622a9b187162) | getOverviewIndicatorAndDirConfigUsingGET | 根据菜单id获取菜单下指标和目录信息 |
| GET | [`/api/v1/appIndicator/overview/getOverviewIndicatorConfig/{menuCode}/{themeType}`](domains/tag-3841187c.md#op-362f8a0f937e) | getOverviewIndicatorConfigUsingGET | 根据菜单id获取菜单下指标信息 |
| POST | [`/api/v1/appIndicator/overview/save`](domains/tag-3841187c.md#op-4d22a7a2667b) | saveUsingPOST_11 | 更新 |
| POST | [`/api/v1/appIndicator/overview/saveGroup`](domains/tag-3841187c.md#op-21ce569319bb) | saveGroupUsingPOST | 保存指标分组 |
| POST | [`/api/v1/appIndicator/overview/savePlatMenuIndicatorConfig`](domains/tag-3841187c.md#op-81ab381fd844) | savePlatMenuIndicatorConfigUsingPOST | 保存权限平台菜单 |
| GET | [`/api/v1/appIndicator/overview/systemTheme`](domains/tag-3841187c.md#op-9e3e8c987894) | systemThemeUsingGET | systemTheme |
| POST | [`/api/v1/appIndicator/overview/updateMark`](domains/tag-3841187c.md#op-4b18480f3c80) | updateMarkUsingPOST | 更新指标标识名称 |

## 指标数据备份记录（5）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/frozen/backupRecord/callback`](domains/tag-e2ccbf15.md#op-8c986eeb93a4) | dv_323 | dv:ETL回写备份结果 |
| GET | [`/api/v1/appIndicator/frozen/backupRecord/latest`](domains/tag-e2ccbf15.md#op-600678d99e39) | dv_324 | dv:查询最新3条备份记录 |
| POST | [`/api/v1/appIndicator/frozen/backupRecord/list`](domains/tag-e2ccbf15.md#op-5e0aa686b8e0) | dv_326 | dv:查询备份历史记录 |
| GET | [`/api/v1/appIndicator/frozen/backupRecord/stats`](domains/tag-e2ccbf15.md#op-331836560c95) | dv_325 | dv:F1: 查询备份记录统计（总次数、成功、失败、执行中） |
| POST | [`/api/v1/appIndicator/frozen/backupRecord/trigger`](domains/tag-e2ccbf15.md#op-ac5f44c265fd) | dv_327 | dv:手动触发备份 |

## 指标数据备份配置（3）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| GET | [`/api/v1/appIndicator/frozen/backupConfig/get`](domains/tag-b4310261.md#op-993edd82dce5) | dv_320 | dv:获取所有备份配置（每个周期一条） |
| POST | [`/api/v1/appIndicator/frozen/backupConfig/log/list`](domains/tag-b4310261.md#op-43af6729e276) | dv_321 | dv:查询配置变更记录 |
| POST | [`/api/v1/appIndicator/frozen/backupConfig/save`](domains/tag-b4310261.md#op-2255bef05ea6) | dv_322 | dv:保存备份配置 |

## 指标数据版本对比（3）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/frozen/versionCompare/indicatorList`](domains/tag-8693ae0e.md#op-5dbc40428988) | dv_344 | dv:查询可对比指标列表 |
| POST | [`/api/v1/appIndicator/frozen/versionCompare/versionValue`](domains/tag-8693ae0e.md#op-52b4461002ee) | dv_345 | dv:查询单个版本值 |
| GET | [`/api/v1/appIndicator/frozen/versionCompare/versions`](domains/tag-8693ae0e.md#op-70131d5882b4) | dv_346 | dv:查询最近3条备份记录版本元数据 |

## 指标日志查询（9）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/appIndicatorLog/compare`](domains/tag-86ae0a25.md#op-b873af5bf10e) | compareUsingPOST | compare |
| POST | [`/api/v1/appIndicator/appIndicatorLog/delete/{ids}`](domains/tag-86ae0a25.md#op-8ca8c984dfe7) | deleteUsingPOST_7 | delete |
| GET | [`/api/v1/appIndicator/appIndicatorLog/get/{id}`](domains/tag-86ae0a25.md#op-e27f4dc28709) | getByIdUsingGET_6 | getById |
| POST | [`/api/v1/appIndicator/appIndicatorLog/list`](domains/tag-86ae0a25.md#op-05cb53999fb2) | dv_382 | dv:分页查询 |
| GET | [`/api/v1/appIndicator/appIndicatorLog/queryIndicatorHistoryLog`](domains/tag-86ae0a25.md#op-a3ace3986383) | queryIndicatorHistoryLogUsingGET | 查询指标状态历史 |
| POST | [`/api/v1/appIndicator/appIndicatorLog/restore/execute`](domains/tag-86ae0a25.md#op-40081a24ddf5) | executeUsingPOST | execute |
| POST | [`/api/v1/appIndicator/appIndicatorLog/restore/preview`](domains/tag-86ae0a25.md#op-69303396ea7d) | previewUsingPOST | preview |
| POST | [`/api/v1/appIndicator/appIndicatorLog/save`](domains/tag-86ae0a25.md#op-88f1cd691c16) | saveUsingPOST_10 | save |
| POST | [`/api/v1/appIndicator/appIndicatorLog/versions`](domains/tag-86ae0a25.md#op-fd17ca314f3b) | versionsUsingPOST | versions |

## 指标明细下钻（21）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/appIndicatorDrillDownConfig/delete/{ids}`](domains/tag-d902540b.md#op-984697c0f875) | deleteUsingPOST_5 | 删除 |
| GET | [`/api/v1/appIndicator/appIndicatorDrillDownConfig/get/{id}`](domains/tag-d902540b.md#op-4a9031a3c6ef) | getByIndicatorIdUsingGET | 获取单个信息 |
| GET | [`/api/v1/appIndicator/appIndicatorDrillDownConfig/getAdsColumnList`](domains/tag-d902540b.md#op-9b30e518c955) | getAdsColumnListUsingGET | ads可选下钻字段列表 |
| GET | [`/api/v1/appIndicator/appIndicatorDrillDownConfig/getColumnList`](domains/tag-d902540b.md#op-f3b63e78df6f) | getColumnListUsingGET | 指标可选下钻字段列表-V1 |
| POST | [`/api/v1/appIndicator/appIndicatorDrillDownConfig/getDrillDownList`](domains/tag-d902540b.md#op-4460d439c224) | getDrillDownListUsingPOST | 指标下钻明细查询-V1 |
| POST | [`/api/v1/appIndicator/appIndicatorDrillDownConfig/getDrillDownSql`](domains/tag-d902540b.md#op-02de38e4b84a) | getDrillDownSqlUsingPOST | 指标下钻明细查询sql |
| GET | [`/api/v1/appIndicator/appIndicatorDrillDownConfig/getMultiDrillDownConfig`](domains/tag-d902540b.md#op-f638a8155e11) | getMultiDrillDownConfigUsingGET | 获取指标口径下钻明细-V2 |
| POST | [`/api/v1/appIndicator/appIndicatorDrillDownConfig/getMultiDrillDownList`](domains/tag-d902540b.md#op-0d625ab03f5c) | getMultiDrillDownListUsingPOST | 指标下钻明细查询-多节点-V2 |
| GET | [`/api/v1/appIndicator/appIndicatorDrillDownConfig/getRealTimeDrillDownConfig`](domains/tag-d902540b.md#op-d301dde5f1ef) | getRealTimeDrillDownConfigUsingGET | 查询-实时明细配置-V3 |
| GET | [`/api/v1/appIndicator/appIndicatorDrillDownConfig/getSelectColumnList`](domains/tag-d902540b.md#op-d63fd2ac17b5) | getSelectColumnListUsingGET | 指标已选下钻字段列表 |
| GET | [`/api/v1/appIndicator/appIndicatorDrillDownConfig/initDrillDownConfig`](domains/tag-d902540b.md#op-bca07047a7ee) | initDrillDownConfigUsingGET | 初始化下钻明细 |
| POST | [`/api/v1/appIndicator/appIndicatorDrillDownConfig/list`](domains/tag-d902540b.md#op-d3b7727beaf9) | pageListUsingPOST_6 | 分页查询 |
| POST | [`/api/v1/appIndicator/appIndicatorDrillDownConfig/previewDrillDownSql`](domains/tag-d902540b.md#op-4c5548e38ebb) | previewDrillDownSqlUsingPOST | 指标下钻明细查询sql预览-V1 |
| POST | [`/api/v1/appIndicator/appIndicatorDrillDownConfig/previewMultiDrillDownSql`](domains/tag-d902540b.md#op-85e1ab70dc99) | previewMultiDrillDownSqlUsingPOST | 指标下钻明细查询sql预览-多节点-V2 |
| POST | [`/api/v1/appIndicator/appIndicatorDrillDownConfig/saveDrillDownConfig`](domains/tag-d902540b.md#op-a21e0fbbe198) | saveDrillDownConfigUsingPOST | 保存下钻明细-V1 |
| POST | [`/api/v1/appIndicator/appIndicatorDrillDownConfig/saveMultiDrillDownConfig`](domains/tag-d902540b.md#op-677ec762c1b3) | saveMultiDrillDownConfigUsingPOST | 保存下钻明细-V2 |
| POST | [`/api/v1/appIndicator/appIndicatorDrillDownConfig/saveRealTimeDrillDownConfig`](domains/tag-d902540b.md#op-cd62a0fa48c4) | saveRealTimeDrillDownConfigUsingPOST | 保存-实时明细配置-V3 |
| POST | [`/api/v1/appIndicator/appIndicatorDrillDownConfig/simplifyDrillDownSave`](domains/tag-d902540b.md#op-5adf5fc8cf32) | simplifyDrillDownSaveUsingPOST | 简化指标明细保存-指标 |
| POST | [`/api/v1/appIndicator/appIndicatorDrillDownConfig/sqlConfigCheck`](domains/tag-d902540b.md#op-34fb77c75e79) | sqlConfigCheckUsingPOST_1 | sql校验 |
| POST | [`/api/v1/appIndicator/appIndicatorDrillDownConfig/updateEnable`](domains/tag-d902540b.md#op-043884240a17) | updateEnableUsingPOST | 启用停用下钻明细(enable: 1启用 0停用, indicatorIds指标代码可多个) |
| POST | [`/api/v1/appIndicator/appIndicatorDrillDownConfig/updateEnable/{id}/{enable}`](domains/tag-d902540b.md#op-2a4bfc972e73) | updateEnableUsingPOST_1 | 启用/停用下钻配置 |

## 指标汇总方式映射（5）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/appIndicatorSumWayMapping/delete/{ids}`](domains/tag-982f8f02.md#op-cbe5eb4b896b) | dv_386 | dv:删除 |
| GET | [`/api/v1/appIndicator/appIndicatorSumWayMapping/get/{id}`](domains/tag-982f8f02.md#op-eda4e34b5fdd) | dv_388 | dv:获取单个信息 |
| GET | [`/api/v1/appIndicator/appIndicatorSumWayMapping/getAllMappingList`](domains/tag-982f8f02.md#op-706e7928c12d) | dv_387 | dv:查询全部有效映射 |
| POST | [`/api/v1/appIndicator/appIndicatorSumWayMapping/list`](domains/tag-982f8f02.md#op-d89748eb33b5) | dv_389 | dv:分页查询 |
| POST | [`/api/v1/appIndicator/appIndicatorSumWayMapping/save`](domains/tag-982f8f02.md#op-5cef73794384) | dv_390 | dv:保存 |

## 指标流程管理（14）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/appIndicatorApplyInfo/batchUpdate`](domains/tag-3e8de9dc.md#op-de1bc928ab6c) | batchUpdateUsingPOST | 批量上线，受控变更 |
| POST | [`/api/v1/appIndicator/appIndicatorApplyInfo/delete/{ids}`](domains/tag-3e8de9dc.md#op-d6ee7b3903bf) | dv_352 | dv:删除 |
| GET | [`/api/v1/appIndicator/appIndicatorApplyInfo/get/{id}`](domains/tag-3e8de9dc.md#op-9915158f927e) | dv_353 | dv:获取单个信息 |
| GET | [`/api/v1/appIndicator/appIndicatorApplyInfo/getIndicatorCount`](domains/tag-3e8de9dc.md#op-9d11517767f6) | getIndicatorCountUsingGET | 获取指标统计数量 |
| GET | [`/api/v1/appIndicator/appIndicatorApplyInfo/getIndicatorDir`](domains/tag-3e8de9dc.md#op-6194450ffcdb) | getIndicatorDirUsingGET | 获取指标目录 |
| POST | [`/api/v1/appIndicator/appIndicatorApplyInfo/getIndicatorList`](domains/tag-3e8de9dc.md#op-96d2069c5924) | getIndicatorListUsingPOST | 指标查询 |
| POST | [`/api/v1/appIndicator/appIndicatorApplyInfo/getRecommendInfo`](domains/tag-3e8de9dc.md#op-9944bcf7f6ba) | dv_354 | dv:获取指标推荐信息 |
| GET | [`/api/v1/appIndicator/appIndicatorApplyInfo/getSearchList/{keyWord}`](domains/tag-3e8de9dc.md#op-6194ddd05405) | getSearchListUsingGET | 总览页获取关键字搜索结果 |
| GET | [`/api/v1/appIndicator/appIndicatorApplyInfo/getViewList/{type}`](domains/tag-3e8de9dc.md#op-b93869778dea) | getViewListUsingGET | 获取浏览的指标 |
| POST | [`/api/v1/appIndicator/appIndicatorApplyInfo/keyWordList`](domains/tag-3e8de9dc.md#op-08ad3321dfff) | dv_355 | dv:关键字查询 |
| POST | [`/api/v1/appIndicator/appIndicatorApplyInfo/list`](domains/tag-3e8de9dc.md#op-f24477570dfe) | dv_356 | dv:分页查询 |
| POST | [`/api/v1/appIndicator/appIndicatorApplyInfo/save`](domains/tag-3e8de9dc.md#op-4f4aeed844e6) | dv_357 | dv:保存 |
| POST | [`/api/v1/appIndicator/appIndicatorApplyInfo/saveCaliberDetail`](domains/tag-3e8de9dc.md#op-037eca0fd191) | saveCaliberDetailUsingPOST | 保存口径明细 |
| POST | [`/api/v1/appIndicator/appIndicatorApplyInfo/saveIndicatorInfo`](domains/tag-3e8de9dc.md#op-6fc080c95fc4) | saveIndicatorInfoUsingPOST | 保存指标 |

## 指标流程管理日志（1）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/appIndicatorApplyLog/save`](domains/tag-0ec7cd98.md#op-48e4cbc37601) | dv_358 | dv:保存 |

## 指标管理（59）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| GET | [`/api/v1/appIndicator/assembleIndicatorCaliberByPublicCaliber`](domains/tag-05d741ad.md#op-3f36e4a26546) | assembleIndicatorCaliberByPublicCaliberUsingGET | 指标公共口径条件组装公共口径说明 |
| POST | [`/api/v1/appIndicator/copyIndicatorInfo`](domains/tag-05d741ad.md#op-d83fa3785d5f) | copyIndicatorInfoUsingPOST | 复制指标（指定类型和分类） |
| POST | [`/api/v1/appIndicator/customSql/syncFields`](domains/tag-05d741ad.md#op-795fc43abcdb) | syncLocalCustomSqlFieldsUsingPOST | 解析ODR60自定义SQL输出字段 |
| POST | [`/api/v1/appIndicator/defaultCalc`](domains/tag-05d741ad.md#op-bb785018e023) | defaultCalcUsingPOST | 指标校验-根据指标id进行默认计算 |
| GET | [`/api/v1/appIndicator/deleteCaliberDetail`](domains/tag-05d741ad.md#op-e7b0f43fae4c) | deleteCaliberDetailUsingGET | 删除子口径 |
| GET | [`/api/v1/appIndicator/deleteIndicator`](domains/tag-05d741ad.md#op-729d58af1fc3) | deleteIndicatorUsingGET | 删除指标 |
| GET | [`/api/v1/appIndicator/deleteIndicatorCaliberDefine`](domains/tag-05d741ad.md#op-23bf0e6fac69) | deleteIndicatorCaliberDefineUsingGET | 删除口径 |
| GET | [`/api/v1/appIndicator/generateIndicatorCaliberDesc`](domains/tag-05d741ad.md#op-76b7d8ef544c) | generateIndicatorCaliberDescUsingGET | generateIndicatorCaliberDesc |
| GET | [`/api/v1/appIndicator/getAreaFilterCondition`](domains/tag-05d741ad.md#op-63e108d020c4) | getAreaFilterConditionUsingGET | 获取维度过滤条件(下拉框选择,区域) |
| GET | [`/api/v1/appIndicator/getCaliberDefineDetail`](domains/tag-05d741ad.md#op-f09cefd16d37) | getCaliberDefineDetailUsingGET | 查询口径详情 |
| GET | [`/api/v1/appIndicator/getCaliberDetails`](domains/tag-05d741ad.md#op-ceab4822499f) | getCaliberDetailsUsingGET | 查询口径及明细详情 |
| POST | [`/api/v1/appIndicator/getCaliberPublishStatus`](domains/tag-05d741ad.md#op-2b7203281cb0) | getCaliberPublishStatusUsingPOST | 批量查询口径发布状态 |
| GET | [`/api/v1/appIndicator/getDependCaliberDefineList`](domains/tag-05d741ad.md#op-ab90d489148f) | getDependCaliberDefineListUsingGET | 根据口径代码查找所有依赖的口径 |
| GET | [`/api/v1/appIndicator/getDependIndicatorList`](domains/tag-05d741ad.md#op-bd81aa146db0) | getDependIndicatorListUsingGET | 根据指标ID查找所有依赖的指标 |
| POST | [`/api/v1/appIndicator/getDimDrillDownSeqList`](domains/tag-05d741ad.md#op-59909c70d4e4) | getDimDrillDownSeqListUsingPOST | 获取维度下钻顺序 |
| GET | [`/api/v1/appIndicator/getFactTableDl`](domains/tag-05d741ad.md#op-61bfe09656de) | getFactTableDlUsingGET | 获取事实表度量(下拉框) |
| GET | [`/api/v1/appIndicator/getFilterCondition`](domains/tag-05d741ad.md#op-f3c54b6a2e3f) | getFilterConditionUsingGET | 获取维度过滤条件(下拉框选择) |
| GET | [`/api/v1/appIndicator/getIndicatorBasicDetail`](domains/tag-05d741ad.md#op-231ea72f0937) | getIndicatorBasicDetailUsingGET | 根据口径编码查询指标基础详情 |
| GET | [`/api/v1/appIndicator/getIndicatorDefine/{indicatorId}`](domains/tag-05d741ad.md#op-76203205d7b4) | getIndicatorDefineUsingGET | 查询指标对应的口径 |
| GET | [`/api/v1/appIndicator/getIndicatorDependReference/{indicatorId}`](domains/tag-05d741ad.md#op-dd44a6f5b112) | getIndicatorDependReferenceUsingGET | 获取指标依赖引用 |
| GET | [`/api/v1/appIndicator/getIndicatorDependReference2/{indicatorId}`](domains/tag-05d741ad.md#op-e1d485c78bf9) | getIndicatorDependReference2UsingGET | 获取指标依赖引用2 |
| GET | [`/api/v1/appIndicator/getIndicatorDetail`](domains/tag-05d741ad.md#op-545e2ee9ba98) | getIndicatorDetailUsingGET | 查询指标详情 |
| GET | [`/api/v1/appIndicator/getIndicatorDimMapping`](domains/tag-05d741ad.md#op-68f2d89d8b67) | getIndicatorDimMappingUsingGET | 获取指标维度 |
| POST | [`/api/v1/appIndicator/indicatorsMerge`](domains/tag-05d741ad.md#op-d2bc979acd72) | indicatorsMergeUsingPOST | 多口径指标合并 |
| GET | [`/api/v1/appIndicator/initSupplementData`](domains/tag-05d741ad.md#op-ff4b6110be31) | initSupplementDataUsingGET | 口径初始化增加补录数据 |
| POST | [`/api/v1/appIndicator/previewSql`](domains/tag-05d741ad.md#op-bdbcde8f863e) | previewSqlUsingPOST_1 | sql预览 |
| POST | [`/api/v1/appIndicator/previewSql2`](domains/tag-05d741ad.md#op-a695dfe52562) | previewSql2UsingPOST | sql预览2-根据指标id查询配置sql |
| GET | [`/api/v1/appIndicator/queryAreaFactTableList`](domains/tag-05d741ad.md#op-fdeb7a05ed33) | queryAreaFactTableListUsingGET | 获取所有事实表(下拉框,区域) |
| GET | [`/api/v1/appIndicator/queryAreaFactTableWd`](domains/tag-05d741ad.md#op-dfd724f2d368) | queryAreaFactTableWdUsingGET | 获取事实表维度(下拉框,区域) |
| GET | [`/api/v1/appIndicator/queryFactTableDimTableAndColumns`](domains/tag-05d741ad.md#op-b45bea14ccc8) | queryFactTableDimTableAndColumnsUsingGET | 查询事实表对应的维度表和维度表的列名 |
| GET | [`/api/v1/appIndicator/queryFactTableList`](domains/tag-05d741ad.md#op-e79ac6b750ff) | queryFactTableListUsingGET | 获取所有事实表(下拉框) |
| GET | [`/api/v1/appIndicator/queryFactTableWd`](domains/tag-05d741ad.md#op-7462d747547d) | queryFactTableWdUsingGET | 获取事实表维度(下拉框) |
| POST | [`/api/v1/appIndicator/queryIndicatorList`](domains/tag-05d741ad.md#op-024827120875) | queryIndicatorListUsingPOST | 指标列表分页查询 |
| POST | [`/api/v1/appIndicator/saveCaliberDetail`](domains/tag-05d741ad.md#op-f6e4956dad7c) | saveCaliberDetailUsingPOST_1 | 保存口径明细 |
| POST | [`/api/v1/appIndicator/saveDimDrillDownSeq`](domains/tag-05d741ad.md#op-97191a84f28f) | saveDimDrillDownSeqUsingPOST | 保存维度下钻顺序 |
| POST | [`/api/v1/appIndicator/saveIndicatorInfo`](domains/tag-05d741ad.md#op-364e4044d611) | saveIndicatorInfoUsingPOST_1 | 保存指标 |
| POST | [`/api/v1/appIndicator/sqlConfigCheck`](domains/tag-05d741ad.md#op-6eb27df1fb88) | sqlConfigCheckUsingPOST | sql配置接口-sql校验 |
| POST | [`/api/v1/appIndicator/sqlConfigTemplate`](domains/tag-05d741ad.md#op-c31c309deaeb) | sqlConfigTemplateUsingPOST | sql配置接口 |
| GET | [`/api/v1/appIndicator/updateCompositeIndicator`](domains/tag-05d741ad.md#op-6457b6acd77c) | updateCompositeIndicatorUsingGET | 根据复合指标ID更新指标的sql口径 |
| POST | [`/api/v1/appIndicator/updateIndicatorStatus`](domains/tag-05d741ad.md#op-fbedd61f54f9) | updateIndicatorStatusUsingPOST | 修改指标状态 |
| GET | [`/api/v1/appIndicator/v2/deleteIndicatorByBusinessCode`](domains/tag-05d741ad.md#op-a6e5a5ece000) | deleteIndicatorByBusinessCodeV2UsingGET | 新指标体系-删除指标(按指标外码) |
| POST | [`/api/v1/appIndicator/v2/exportIndicatorBatch`](domains/tag-05d741ad.md#op-d241709f1df9) | exportIndicatorBatchV2UsingPOST | 新指标体系-指标列表批量导出(补齐依赖原子指标) |
| POST | [`/api/v1/appIndicator/v2/exportIndicatorBatchInternal`](domains/tag-05d741ad.md#op-14d483efe430) | exportIndicatorBatchInternalV2UsingPOST | 新指标体系-指标列表批量导出(两层zip,补齐依赖原子指标) |
| POST | [`/api/v1/appIndicator/v2/exportIndicatorList`](domains/tag-05d741ad.md#op-9612c3f3b118) | exportIndicatorListV2UsingPOST | 新指标体系-指标列表导出 |
| POST | [`/api/v1/appIndicator/v2/generateIndicatorBusinessCode`](domains/tag-05d741ad.md#op-fa588a23b1c9) | generateIndicatorBusinessCodeV2UsingPOST | 新指标体系-生成指标业务代码(原子/派生/复合) |
| POST | [`/api/v1/appIndicator/v2/generateIndicatorBusinessName`](domains/tag-05d741ad.md#op-802dac1c311d) | generateIndicatorBusinessNameV2UsingPOST | 新指标体系-生成指标中文名称(原子/派生/复合) |
| POST | [`/api/v1/appIndicator/v2/importIndicatorList/import`](domains/tag-05d741ad.md#op-40970ad4337b) | importIndicatorListV2UsingPOST | 新指标体系-指标导入 |
| POST | [`/api/v1/appIndicator/v2/previewSql`](domains/tag-05d741ad.md#op-6d51a3b74ff3) | previewSqlV2UsingPOST | sql预览 |
| GET | [`/api/v1/appIndicator/v2/queryAtomIndicatorByBusinessCode`](domains/tag-05d741ad.md#op-811d220819ad) | queryAtomIndicatorByBusinessCodeUsingGET | 新指标体系-按指标外码查询指标完整信息(指标+口径定义+口径明细) |
| GET | [`/api/v1/appIndicator/v2/queryAtomIndicatorList`](domains/tag-05d741ad.md#op-954505405bf3) | queryAtomIndicatorListV2UsingGET | 新指标体系-查询所有原子指标 |
| POST | [`/api/v1/appIndicator/v2/queryIncrementIndicatorList`](domains/tag-05d741ad.md#op-0fdd3360ce29) | queryIncrementIndicatorListUsingPOST | 新指标体系-按更新时间增量查询管理指标 |
| GET | [`/api/v1/appIndicator/v2/queryIndicatorDetailByBusinessCode`](domains/tag-05d741ad.md#op-54aa550e93c8) | queryIndicatorDetailByBusinessCodeUsingGET | 新指标体系-按指标外码查询指标详情(基础信息+业务路径+口径定义+口径明细) |
| POST | [`/api/v1/appIndicator/v2/queryIndicatorDetailList`](domains/tag-05d741ad.md#op-d91dcb321d70) | queryIndicatorDetailListUsingPOST | 新指标体系-按指标外码或指标ID查询指标详情 |
| POST | [`/api/v1/appIndicator/v2/queryIndicatorList`](domains/tag-05d741ad.md#op-2473220a0a45) | queryIndicatorListV2UsingPOST | 新指标体系-指标列表分页查询 |
| POST | [`/api/v1/appIndicator/v2/queryIndicatorSimplePageList`](domains/tag-05d741ad.md#op-758d5804e09f) | queryIndicatorSimplePageListV2UsingPOST | 新指标体系-指标精简列表分页查询 |
| POST | [`/api/v1/appIndicator/v2/queryReconcileIndicatorList`](domains/tag-05d741ad.md#op-e06fcd2b333d) | queryReconcileIndicatorListUsingPOST | 新指标体系-按开始/结束日期增量对账查询指标清单 |
| POST | [`/api/v1/appIndicator/v2/saveCaliberDetail`](domains/tag-05d741ad.md#op-8f804225d276) | saveCaliberDetailV2UsingPOST | 保存口径明细 |
| POST | [`/api/v1/appIndicator/v2/saveIndicatorConfig`](domains/tag-05d741ad.md#op-ad384c54be96) | saveIndicatorConfigUsingPOST | saveIndicatorConfig |
| POST | [`/api/v1/appIndicator/v2/saveIndicatorInfo`](domains/tag-05d741ad.md#op-36f1636927ef) | saveIndicatorInfoV2UsingPOST | 新指标体系-保存指标 |

## 指标血缘分析（6）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| GET | [`/api/v2/appIndicator/appBloodAnalysisResult/blood_analysis_calculate`](domains/tag-0a1434e8.md#op-9365a1f925bc) | dv_11 | dv:血缘分析：指标值，ADS表结果值、DWS表结果值检测和计算 |
| POST | [`/api/v2/appIndicator/appBloodAnalysisResult/delete/{ids}`](domains/tag-0a1434e8.md#op-7517af963a4d) | dv_12 | dv:删除 |
| GET | [`/api/v2/appIndicator/appBloodAnalysisResult/get/{id}`](domains/tag-0a1434e8.md#op-366d47a1e25f) | dv_13 | dv:获取单个信息 |
| POST | [`/api/v2/appIndicator/appBloodAnalysisResult/list`](domains/tag-0a1434e8.md#op-83604de8760a) | dv_14 | dv:分页查询 |
| POST | [`/api/v2/appIndicator/appBloodAnalysisResult/save`](domains/tag-0a1434e8.md#op-04bcd73f53fd) | dv_15 | dv:保存 |
| GET | [`/api/v2/appIndicator/appBloodAnalysisResult/testDws`](domains/tag-0a1434e8.md#op-8c81dc1aa038) | testDwsUsingGET | testDws |

## 指标计算V3（2）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v3/indicator/calculation`](domains/v3-0316a781.md#op-92b3370e0b95) | calculationUsingPOST | 指标计算-获取结果 |
| POST | [`/api/v3/indicator/medicalRecord/detail`](domains/v3-0316a781.md#op-9cbc6ab27663) | medicalRecordUsingPOST | 病案-获取明细 |

## 指标计算方式映射（5）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/appIndicatorCalculateMapping/delete/{ids}`](domains/tag-45bdfa9c.md#op-f99bedf6b52f) | dv_359 | dv:删除 |
| GET | [`/api/v1/appIndicator/appIndicatorCalculateMapping/get/{id}`](domains/tag-45bdfa9c.md#op-c00f03f7333d) | dv_361 | dv:获取单个信息 |
| GET | [`/api/v1/appIndicator/appIndicatorCalculateMapping/getAllMappingList`](domains/tag-45bdfa9c.md#op-41fe82aa3ba0) | dv_360 | dv:查询全部有效映射 |
| POST | [`/api/v1/appIndicator/appIndicatorCalculateMapping/list`](domains/tag-45bdfa9c.md#op-6e2ab1e7cbf7) | dv_362 | dv:分页查询 |
| POST | [`/api/v1/appIndicator/appIndicatorCalculateMapping/save`](domains/tag-45bdfa9c.md#op-03072ef0d3ff) | dv_363 | dv:保存 |

## 指标评分批次监控（11）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| GET | [`/api/v1/appIndicator/indicatorScore/batch/page`](domains/tag-b8edfbe3.md#op-1ae08b8e1dd2) | score_17 | score:批次分页列表 |
| POST | [`/api/v1/appIndicator/indicatorScore/batch/run`](domains/tag-b8edfbe3.md#op-4714869de780) | score_23 | score:手动触发评分批次 |
| GET | [`/api/v1/appIndicator/indicatorScore/batch/{batchNo}`](domains/tag-b8edfbe3.md#op-27661160b90a) | score_13 | score:批次详情 |
| GET | [`/api/v1/appIndicator/indicatorScore/batch/{batchNo}/cancel`](domains/tag-b8edfbe3.md#op-e2d54c5fe4f0) | score_21 | score:取消批次 |
| GET | [`/api/v1/appIndicator/indicatorScore/batch/{batchNo}/hospitals`](domains/tag-b8edfbe3.md#op-f81c6c53f100) | score_14 | score:批次院区进度 |
| GET | [`/api/v1/appIndicator/indicatorScore/batch/{batchNo}/logs`](domains/tag-b8edfbe3.md#op-a3e68f53ebbc) | score_15 | score:批次运行日志 |
| GET | [`/api/v1/appIndicator/indicatorScore/batch/{batchNo}/nodes`](domains/tag-b8edfbe3.md#op-bd5a219fe917) | score_16 | score:批次节点进度 |
| GET | [`/api/v1/appIndicator/indicatorScore/batch/{batchNo}/progress`](domains/tag-b8edfbe3.md#op-c22b537023ae) | score_18 | score:批次进度（轮询） |
| POST | [`/api/v1/appIndicator/indicatorScore/batch/{batchNo}/rerun`](domains/tag-b8edfbe3.md#op-a1589963842f) | score_22 | score:重跑批次 |
| GET | [`/api/v1/appIndicator/indicatorScore/batch/{batchNo}/results`](domains/tag-b8edfbe3.md#op-4bd5e9570502) | score_19 | score:批次指标结果 |
| GET | [`/api/v1/appIndicator/indicatorScore/batch/{batchNo}/summaries`](domains/tag-b8edfbe3.md#op-95ac983c3879) | score_20 | score:批次汇总结果 |

## 指标评分结果查询（7）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| GET | [`/api/v1/appIndicator/indicatorScore/result/history`](domains/tag-aed7cb4f.md#op-2ad05669d846) | score_24 | score:历史评分（按月倒序，含各专题得分） |
| GET | [`/api/v1/appIndicator/indicatorScore/result/indicators`](domains/tag-aed7cb4f.md#op-3c1b09799123) | score_25 | score:指标明细（本期值/目标值/命中分段/得分/贡献分） |
| GET | [`/api/v1/appIndicator/indicatorScore/result/latest`](domains/tag-aed7cb4f.md#op-7b1c7333d3b1) | score_26 | score:最近一期统计期 |
| GET | [`/api/v1/appIndicator/indicatorScore/result/moduleDetail`](domains/tag-aed7cb4f.md#op-593b87a46fce) | score_27 | score:模块评分明细（模块得分 + 指标明细 + 模块得分汇总公式） |
| GET | [`/api/v1/appIndicator/indicatorScore/result/modules`](domains/tag-aed7cb4f.md#op-cde8056e6d8c) | score_28 | score:模块列表（名称/得分/权重/贡献分） |
| GET | [`/api/v1/appIndicator/indicatorScore/result/overview`](domains/tag-aed7cb4f.md#op-602e267a55a9) | score_29 | score:评分总览（综合得分 + 各专题得分） |
| GET | [`/api/v1/appIndicator/indicatorScore/result/topics`](domains/tag-aed7cb4f.md#op-8312cd7f1573) | score_30 | score:专题列表（名称/得分/权重/贡献分） |

## 指标评分配置（13）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| GET | [`/api/v1/appIndicator/indicatorScore/hospital/list`](domains/tag-d2fcb4c1.md#op-a1b47e36f74c) | score_3 | score:院区列表（含全院） |
| GET | [`/api/v1/appIndicator/indicatorScore/node/delete/{id}`](domains/tag-d2fcb4c1.md#op-a94205b433a5) | score_1 | score:删除评分节点 |
| POST | [`/api/v1/appIndicator/indicatorScore/node/save`](domains/tag-d2fcb4c1.md#op-a7ffa4e43da8) | score_5 | score:新增/修改评分节点 |
| GET | [`/api/v1/appIndicator/indicatorScore/rule/delete/{id}`](domains/tag-d2fcb4c1.md#op-29c988883bd5) | score_2 | score:删除评分规则 |
| GET | [`/api/v1/appIndicator/indicatorScore/rule/list`](domains/tag-d2fcb4c1.md#op-87e4e2daeeae) | score_4 | score:评分规则列表 |
| POST | [`/api/v1/appIndicator/indicatorScore/rule/save`](domains/tag-d2fcb4c1.md#op-3575d4ccba01) | score_6 | score:新增/修改评分规则 |
| POST | [`/api/v1/appIndicator/indicatorScore/rule/trial`](domains/tag-d2fcb4c1.md#op-db181ed44991) | score_12 | score:评分规则试算 |
| GET | [`/api/v1/appIndicator/indicatorScore/scheme/page`](domains/tag-d2fcb4c1.md#op-9ce8f106a091) | score_11 | score:方案列表 |
| POST | [`/api/v1/appIndicator/indicatorScore/scheme/save`](domains/tag-d2fcb4c1.md#op-870a390290ae) | score_7 | score:新增/修改评分方案 |
| GET | [`/api/v1/appIndicator/indicatorScore/scheme/{schemeId}`](domains/tag-d2fcb4c1.md#op-f1c870024387) | score_9 | score:方案详情 |
| GET | [`/api/v1/appIndicator/indicatorScore/scheme/{schemeId}/activate`](domains/tag-d2fcb4c1.md#op-de19f56bfde4) | score | score:启用方案版本 |
| GET | [`/api/v1/appIndicator/indicatorScore/scheme/{schemeId}/nodes`](domains/tag-d2fcb4c1.md#op-9d8963d3fbdc) | score_10 | score:方案的节点树 |
| POST | [`/api/v1/appIndicator/indicatorScore/scheme/{schemeId}/weights`](domains/tag-d2fcb4c1.md#op-85ad9e28a8f3) | score_8 | score:保存权重（默认原地更新当前版本） |

## 指标链路（5）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/appIndicatorCaliberChain/delete/{ids}`](domains/tag-384e505a.md#op-e7ed03c082ae) | dv_364 | dv:删除 |
| GET | [`/api/v1/appIndicator/appIndicatorCaliberChain/generateCaliberChain`](domains/tag-384e505a.md#op-3c9802cc310a) | generateCaliberChainUsingGET | generateCaliberChain |
| GET | [`/api/v1/appIndicator/appIndicatorCaliberChain/get/{id}`](domains/tag-384e505a.md#op-34c1b84822a9) | dv_365 | dv:获取单个信息 |
| POST | [`/api/v1/appIndicator/appIndicatorCaliberChain/list`](domains/tag-384e505a.md#op-e1b892cd4bfb) | dv_366 | dv:分页查询 |
| POST | [`/api/v1/appIndicator/appIndicatorCaliberChain/save`](domains/tag-384e505a.md#op-d66868d16225) | dv_367 | dv:保存 |

## 数据看板（8）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/dataBoard/getBusinessReportData`](domains/tag-3724531c.md#op-a952f37d6095) | getBusinessReportDataUsingPOST | 业务通报表格和图表数据 |
| POST | [`/api/v1/appIndicator/dataBoard/getBusinessReportIndicatorList`](domains/tag-3724531c.md#op-8a395b53c175) | getBusinessReportIndicatorListUsingPOST | 业务通报指标列表 |
| POST | [`/api/v1/appIndicator/dataBoard/getBusinessReportReportTypeList`](domains/tag-3724531c.md#op-3909be90f17d) | getBusinessReportReportTypeListUsingPOST | 业务通报报表类型列表 |
| POST | [`/api/v1/appIndicator/dataBoard/getDataBoardList`](domains/tag-3724531c.md#op-7aeee60c5cd2) | getDataBoardListUsingPOST | 科室看板 |
| POST | [`/api/v1/appIndicator/dataBoard/getGKDataBoardList`](domains/tag-3724531c.md#op-a83465f4de0f) | getGKDataBoardListUsingPOST | 国考看板列表查询 |
| POST | [`/api/v1/appIndicator/dataBoard/getGKSupplementVerifyList`](domains/tag-3724531c.md#op-dfbda1699ab0) | getGKSupplementVerifyListUsingPOST | 国考补录审核列表查询 |
| POST | [`/api/v1/appIndicator/dataBoard/getTreeDataBoardList`](domains/tag-3724531c.md#op-69a10c90bf62) | getTreeDataBoardListUsingPOST | 北大科室看板-树形 |
| POST | [`/api/v1/appIndicator/dataBoard/verifyGKData`](domains/tag-3724531c.md#op-874a12c743c1) | verifyGKDataUsingPOST | 国考补录审核 |

## 新指标体系-指标关系（1）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| GET | [`/api/v1/appIndicator/v2/queryIndicatorRelations`](domains/tag-9ded4225.md#op-c4de990e16b4) | queryIndicatorRelationsUsingGET | 按指标外码查询派生关系和公式引用 |

## 日志（2）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/log/queryLogList`](domains/tag-4de50894.md#op-a49e0b234e8d) | queryLogListUsingPOST | 日志分页查询 |
| POST | [`/api/v1/appIndicator/log/saveLog`](domains/tag-4de50894.md#op-754329c71175) | saveLogUsingPOST | 保存日志 |

## 查询临时表（2）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| GET | [`/api/v1/appIndicator/appCaliberColumnTempTableMapping/queryGroupByField`](domains/tag-a6187d95.md#op-5d551f28625f) | queryGroupByFieldUsingGET | 查询临时表默认分组字段 |
| GET | [`/api/v1/appIndicator/appCaliberColumnTempTableMapping/queryTempTable`](domains/tag-a6187d95.md#op-52c648464a82) | queryTempTableUsingGET | 查询所有的临时表 |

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

## 版本发布（8）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| GET | [`/api/v1/appIndicator/appRelease/version/getLastVersionPackageByRelationType`](domains/tag-30bfe2ad.md#op-428c50899118) | getLastVersionPackageByRelationTypeUsingGET | 版本最新包 |
| POST | [`/api/v1/appIndicator/appRelease/version/getList`](domains/tag-30bfe2ad.md#op-9c294ae0f764) | getListUsingPOST | 版本打包列表 |
| POST | [`/api/v1/appIndicator/appRelease/version/getVersionPackageAllRefData`](domains/tag-30bfe2ad.md#op-67a4a8d8936d) | getVersionPackageAllRefDataUsingPOST | 版本打包所有关联数据 |
| POST | [`/api/v1/appIndicator/appRelease/version/getVersionPackageRelation`](domains/tag-30bfe2ad.md#op-5f3ac2e70df3) | getVersionPackageRelationUsingPOST | 获取发布包的关联项 |
| GET | [`/api/v1/appIndicator/appRelease/version/getVersionRecord`](domains/tag-30bfe2ad.md#op-748c387b6504) | getVersionRecordUsingGET | 关联项的历史版本 |
| POST | [`/api/v1/appIndicator/appRelease/version/save`](domains/tag-30bfe2ad.md#op-ddffd5bd3437) | getVersionPackageRelationUsingPOST_1 | 版本打包保存 |
| GET | [`/api/v1/appIndicator/appRelease/version/test`](domains/tag-30bfe2ad.md#op-78e6cd99f5e9) | testUsingGET_1 | test |
| POST | [`/api/v1/appIndicator/appRelease/version/updateVersionPath`](domains/tag-30bfe2ad.md#op-095c7226fb8f) | updateVersionPathUsingPOST | 更新版本打包下载路径 |

## 版本发布升级（11）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/appRelease/upgrade/backUp`](domains/tag-a14408ff.md#op-4491998f3edf) | backUpUsingPOST | 数据备份 |
| GET | [`/api/v1/appIndicator/appRelease/upgrade/contrast`](domains/tag-a14408ff.md#op-317d2ee18f6c) | contrastUsingGET | 进行数据比对 |
| GET | [`/api/v1/appIndicator/appRelease/upgrade/getCategoryList`](domains/tag-a14408ff.md#op-9b6fc7ced1cd) | getCategoryListUsingGET | 获取对应分类下的列表 |
| GET | [`/api/v1/appIndicator/appRelease/upgrade/getDifferentInfo`](domains/tag-a14408ff.md#op-e1d9892c4726) | getDifferentInfoUsingGET | 获取差异信息 |
| GET | [`/api/v1/appIndicator/appRelease/upgrade/getItemDifferentInfo`](domains/tag-a14408ff.md#op-81bf90c16cac) | getItemDifferentInfoUsingGET | 获取列表单项的差异信息 |
| GET | [`/api/v1/appIndicator/appRelease/upgrade/getLogs`](domains/tag-a14408ff.md#op-dae208567e56) | getLogsUsingGET | 获取操作记录 |
| GET | [`/api/v1/appIndicator/appRelease/upgrade/getSummaryInfo`](domains/tag-a14408ff.md#op-c02b1cdfb4cf) | getSummaryInfoUsingGET | 获取概要信息 |
| GET | [`/api/v1/appIndicator/appRelease/upgrade/getUpgradeArchiveInfo`](domains/tag-a14408ff.md#op-0acdd33fa522) | getUpgradeArchiveInfoUsingGET | 获取版本升级详情 |
| POST | [`/api/v1/appIndicator/appRelease/upgrade/getUpgradeArchiveList`](domains/tag-a14408ff.md#op-f2e7c6a0b45d) | getUpgradeArchiveListUsingPOST | 查询版本升级列表 |
| POST | [`/api/v1/appIndicator/appRelease/upgrade/upgradeSelection`](domains/tag-a14408ff.md#op-4bd0be1a21ce) | upgradeSelectionUsingPOST | 升级操作选项 |
| POST | [`/api/v1/appIndicator/appRelease/upgrade/uploadUpgradeFile/import`](domains/tag-a14408ff.md#op-3f1c970a66f7) | uploadUpgradeFileUsingPOST | 上传升级文件 |

## 省中医数据看板（1）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/dataBoard/szy/getDataBoardList`](domains/tag-70749994.md#op-283a658baf9d) | getDataBoardListUsingPOST_1 | 省中科室看板 |

## 知识库检索（1）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/kbSearch/searchIndicator`](domains/tag-9696fdab.md#op-a3f095632dc3) | searchIndicatorUsingPOST_1 | 检索知识库指标 |

## 系统参数（7）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/indicator/sysConfig/add`](domains/tag-9cdf7726.md#op-7d36f4c76702) | addUsingPOST | 新增参数配置 |
| POST | [`/api/v1/indicator/sysConfig/batchSyncConfigData`](domains/tag-9cdf7726.md#op-51f606cc6825) | batchSyncConfigDataUsingPOST | 批量同步参数配置数据 |
| GET | [`/api/v1/indicator/sysConfig/configKey/{configKey}`](domains/tag-9cdf7726.md#op-e9a9b3239a11) | getConfigKeyUsingGET | 根据参数键名查询参数值 |
| POST | [`/api/v1/indicator/sysConfig/refreshCache`](domains/tag-9cdf7726.md#op-5579cb265085) | refreshCacheUsingPOST | 刷新参数缓存 |
| POST | [`/api/v1/indicator/sysConfig/remove`](domains/tag-9cdf7726.md#op-977a810b4520) | removeUsingPOST | 删除参数配置 |
| POST | [`/api/v1/indicator/sysConfig/update`](domains/tag-9cdf7726.md#op-c3d785d27b83) | updateUsingPOST | 修改参数配置 |
| GET | [`/api/v1/sys/config/version`](domains/tag-9cdf7726.md#op-ecd2a41ff1e0) | getVersionUsingGET | 版本号 |

## 维度信息管理（19）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/appDimMapping/applyImportConfig`](domains/tag-f25293b9.md#op-7c53a6572867) | applyImportConfigUsingPOST | 确认导入维度配置 |
| POST | [`/api/v1/appIndicator/appDimMapping/delete/{ids}`](domains/tag-f25293b9.md#op-68e06da4680a) | dv_309 | dv:删除 |
| POST | [`/api/v1/appIndicator/appDimMapping/deleteIndicatorDimLevel`](domains/tag-f25293b9.md#op-91a0e27b643c) | deleteIndicatorDimLevelUsingPOST | 删除下钻维度 |
| GET | [`/api/v1/appIndicator/appDimMapping/dims`](domains/tag-f25293b9.md#op-1b50a3d6ea18) | getIndicatorDrillDimUsingGET | 获取指标分析维度 |
| POST | [`/api/v1/appIndicator/appDimMapping/exportConfig`](domains/tag-f25293b9.md#op-b65c352307e7) | exportSelectedConfigUsingPOST | 导出选中的维度配置 |
| GET | [`/api/v1/appIndicator/appDimMapping/get/{id}`](domains/tag-f25293b9.md#op-6482d7c07644) | dv_311 | dv:获取单个信息 |
| GET | [`/api/v1/appIndicator/appDimMapping/getByDimTable`](domains/tag-f25293b9.md#op-0bf854300b75) | dv_310 | dv:根据维度表获取维度口径 |
| POST | [`/api/v1/appIndicator/appDimMapping/getDimExtendColumn`](domains/tag-f25293b9.md#op-2889fdde59e9) | dv_312 | dv:获取维度扩展字段信息 |
| GET | [`/api/v1/appIndicator/appDimMapping/getDimTableColumns/{tableName}`](domains/tag-f25293b9.md#op-1e6ea2c2c21f) | dv_313 | dv:获取维度表字段 |
| GET | [`/api/v1/appIndicator/appDimMapping/getDimTableColumnsAndDesc/{tableName}`](domains/tag-f25293b9.md#op-b5d54bf77234) | dv_314 | dv:获取维度表字段及表注释 |
| GET | [`/api/v1/appIndicator/appDimMapping/getDimTableList`](domains/tag-f25293b9.md#op-988c62e22e94) | dv_315 | dv:获取维度表 |
| GET | [`/api/v1/appIndicator/appDimMapping/getIndicatorDims`](domains/tag-f25293b9.md#op-0b3cde275c88) | dim | dim:查询指标维度 |
| POST | [`/api/v1/appIndicator/appDimMapping/importConfig`](domains/tag-f25293b9.md#op-6b552fa4e1f6) | previewImportConfigUsingPOST | 校验维度配置 |
| POST | [`/api/v1/appIndicator/appDimMapping/list`](domains/tag-f25293b9.md#op-016ef4f3734d) | dv_316 | dv:分页查询 |
| POST | [`/api/v1/appIndicator/appDimMapping/pageList`](domains/tag-f25293b9.md#op-90b395f803a5) | dv_317 | dv:分页查询2 |
| POST | [`/api/v1/appIndicator/appDimMapping/save`](domains/tag-f25293b9.md#op-514abcf90a8f) | dv_318 | dv:保存 |
| POST | [`/api/v1/appIndicator/appDimMapping/saveIndicatorDimChartType`](domains/tag-f25293b9.md#op-d999057d0979) | saveIndicatorDimChartTypeUsingPOST | 保存下钻维度组件 |
| POST | [`/api/v1/appIndicator/appDimMapping/saveIndicatorDimLevel`](domains/tag-f25293b9.md#op-6dfa23e5cf29) | saveIndicatorFirstDimUsingPOST | 保存下钻维度 |
| POST | [`/api/v1/appIndicator/appDimMapping/updateEnable/{id}/{enable}`](domains/tag-f25293b9.md#op-f3caa5c6805d) | dv_319 | dv:更新状态 |

## 维度季度补录（4）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/appSupplementDimValueQ/delete/{ids}`](domains/tag-fe7dcc62.md#op-eb4568041fa0) | dv_428 | dv:删除 |
| GET | [`/api/v1/appIndicator/appSupplementDimValueQ/get/{id}`](domains/tag-fe7dcc62.md#op-8f74093487ca) | dv_429 | dv:获取单个信息 |
| POST | [`/api/v1/appIndicator/appSupplementDimValueQ/list`](domains/tag-fe7dcc62.md#op-2d1c7055c05a) | dv_430 | dv:分页查询 |
| POST | [`/api/v1/appIndicator/appSupplementDimValueQ/save`](domains/tag-fe7dcc62.md#op-d26b15d3c3b6) | dv_431 | dv:保存 |

## 维度年度补录（14）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/appSupplementDimValueY/cancelAudit`](domains/tag-7de17582.md#op-7e256aa3f79c) | cancelAuditUsingPOST | 撤销审核 |
| POST | [`/api/v1/appIndicator/appSupplementDimValueY/delete/{ids}`](domains/tag-7de17582.md#op-2f9f66ff21da) | dv_436 | dv:删除 |
| POST | [`/api/v1/appIndicator/appSupplementDimValueY/downLoad/exportSupplementCompletionData`](domains/tag-7de17582.md#op-d38672aabdad) | exportSupplementCompletionDataUsingPOST | 导出Excel补录完成情况数据 |
| POST | [`/api/v1/appIndicator/appSupplementDimValueY/downLoad/exportSupplementData`](domains/tag-7de17582.md#op-b274d6b250ab) | exportSupplementDataUsingPOST | 导出Excel补录数据 |
| POST | [`/api/v1/appIndicator/appSupplementDimValueY/getDataAttach`](domains/tag-7de17582.md#op-7d279059f326) | getDataAttachUsingPOST | 查询补录数据的附件 |
| POST | [`/api/v1/appIndicator/appSupplementDimValueY/getDataAttach2`](domains/tag-7de17582.md#op-755f08a2a042) | getDataAttach2UsingPOST | 查询补录数据的附件2-查询时间范围内 |
| POST | [`/api/v1/appIndicator/appSupplementDimValueY/getDetailById`](domains/tag-7de17582.md#op-9bd1527ae6fc) | dv_437 | dv:获取单个信息 |
| POST | [`/api/v1/appIndicator/appSupplementDimValueY/list`](domains/tag-7de17582.md#op-631258150f81) | pageListUsingPOST_11 | 分页查询 |
| GET | [`/api/v1/appIndicator/appSupplementDimValueY/queryRoleSupplementIndicator`](domains/tag-7de17582.md#op-936fbfebfd74) | queryRoleSupplementIndicatorUsingGET | 查询用户拥有补录角色的指标数据 |
| POST | [`/api/v1/appIndicator/appSupplementDimValueY/querySupplementCompletionDataPageList`](domains/tag-7de17582.md#op-35a1d388bed9) | querySupplementCompletionDataPageListUsingPOST | 查询角色补录完成情况分页 |
| POST | [`/api/v1/appIndicator/appSupplementDimValueY/querySupplementCompletionRateList`](domains/tag-7de17582.md#op-2accc27719c0) | querySupplementCompletionRateListUsingPOST | 查询角色补录完成率 |
| POST | [`/api/v1/appIndicator/appSupplementDimValueY/save`](domains/tag-7de17582.md#op-507229700e60) | saveUsingPOST_16 | 保存 |
| POST | [`/api/v1/appIndicator/appSupplementDimValueY/submitAllAudit`](domains/tag-7de17582.md#op-19f1abb98736) | submitAllAuditUsingPOST | 提交全部有权限的数据 |
| POST | [`/api/v1/appIndicator/appSupplementDimValueY/submitAudit`](domains/tag-7de17582.md#op-db1ecd4fb429) | submitAuditUsingPOST | 提交审核 |

## 维度月度补录（4）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/appSupplementDimValueM/delete/{ids}`](domains/tag-4e078cd1.md#op-0d02ce1db8ea) | dv_420 | dv:删除 |
| GET | [`/api/v1/appIndicator/appSupplementDimValueM/get/{id}`](domains/tag-4e078cd1.md#op-b2e2b8d73b82) | dv_421 | dv:获取单个信息 |
| POST | [`/api/v1/appIndicator/appSupplementDimValueM/list`](domains/tag-4e078cd1.md#op-1bf15017612c) | dv_422 | dv:分页查询 |
| POST | [`/api/v1/appIndicator/appSupplementDimValueM/save`](domains/tag-4e078cd1.md#op-183bea0aca2a) | dv_423 | dv:保存 |

## 维度补录季度附件上传（4）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/appSupplementDimValueQAttach/delete/{ids}`](domains/tag-5d9aac58.md#op-757ca951cb4c) | dv_424 | dv:删除 |
| GET | [`/api/v1/appIndicator/appSupplementDimValueQAttach/get/{id}`](domains/tag-5d9aac58.md#op-dea14314cd7d) | dv_425 | dv:获取单个信息 |
| POST | [`/api/v1/appIndicator/appSupplementDimValueQAttach/list`](domains/tag-5d9aac58.md#op-5f24bc61a281) | dv_426 | dv:分页查询 |
| POST | [`/api/v1/appIndicator/appSupplementDimValueQAttach/save`](domains/tag-5d9aac58.md#op-e02642dac67d) | dv_427 | dv:保存 |

## 维度补录年度附件上传（4）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/appSupplementDimValueYAttach/delete/{ids}`](domains/tag-9562cdc9.md#op-df70b9859ed9) | dv_432 | dv:删除 |
| GET | [`/api/v1/appIndicator/appSupplementDimValueYAttach/get/{id}`](domains/tag-9562cdc9.md#op-89ca8aeb1a79) | dv_433 | dv:获取单个信息 |
| POST | [`/api/v1/appIndicator/appSupplementDimValueYAttach/list`](domains/tag-9562cdc9.md#op-5edd0dd1e507) | dv_434 | dv:分页查询 |
| POST | [`/api/v1/appIndicator/appSupplementDimValueYAttach/save`](domains/tag-9562cdc9.md#op-a153e85fdec6) | dv_435 | dv:保存 |

## 维度补录日志（8）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/appSupplementDimValueLog/delete/{ids}`](domains/tag-39c611de.md#op-3d7760335c83) | deleteUsingPOST_10 | 删除 |
| GET | [`/api/v1/appIndicator/appSupplementDimValueLog/get/{id}`](domains/tag-39c611de.md#op-256be90d1837) | getByIdUsingGET_8 | 获取单个信息 |
| POST | [`/api/v1/appIndicator/appSupplementDimValueLog/list`](domains/tag-39c611de.md#op-5dc68684fb5e) | pageListUsingPOST_10 | 分页查询 |
| GET | [`/api/v1/appIndicator/appSupplementDimValueLog/report`](domains/tag-39c611de.md#op-d751d876f6d2) | reportUsingGET | 绩效表单 |
| POST | [`/api/v1/appIndicator/appSupplementDimValueLog/save`](domains/tag-39c611de.md#op-b67f9918c6cc) | saveUsingPOST_15 | 保存 |
| POST | [`/api/v1/appIndicator/appSupplementDimValueLog/verify`](domains/tag-39c611de.md#op-f8cfc6d32304) | verifyUsingPOST | 审核 |
| POST | [`/api/v1/appIndicator/appSupplementDimValueLog/verifyList`](domains/tag-39c611de.md#op-1af9b8b62538) | verifyListUsingPOST | 分页查询审核列表 |
| GET | [`/api/v1/appIndicator/appSupplementDimValueLog/verifyLog`](domains/tag-39c611de.md#op-a4e1f9998f83) | verifyLogUsingGET | 审核历史 |

## 维度补录月度附件上传（4）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/appSupplementDimValueMAttach/delete/{ids}`](domains/tag-65b3828c.md#op-a498426e5895) | dv_416 | dv:删除 |
| GET | [`/api/v1/appIndicator/appSupplementDimValueMAttach/get/{id}`](domains/tag-65b3828c.md#op-bb8056c25234) | dv_417 | dv:获取单个信息 |
| POST | [`/api/v1/appIndicator/appSupplementDimValueMAttach/queryByIndicatorIdMAttach`](domains/tag-65b3828c.md#op-9a4cccefbc59) | dv_418 | dv:附件信息查询 |
| POST | [`/api/v1/appIndicator/appSupplementDimValueMAttach/save`](domains/tag-65b3828c.md#op-6b840bd1b590) | dv_419 | dv:保存 |

## 维度补录附件（4）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/appSupplementDimIndicatorAttach/delete/{ids}`](domains/tag-695b1afe.md#op-c3b656c7d637) | deleteUsingPOST_9 | 删除 |
| GET | [`/api/v1/appIndicator/appSupplementDimIndicatorAttach/getAttach/{ids}`](domains/tag-695b1afe.md#op-ea60078a154c) | pageListUsingGET | 根据口径ID查询所有附件信息 |
| POST | [`/api/v1/appIndicator/appSupplementDimIndicatorAttach/getIndicatorAttach`](domains/tag-695b1afe.md#op-efaed44c739b) | getIndicatorAttachUsingPOST | 根据补录维度和指标获取附件详情 |
| POST | [`/api/v1/appIndicator/appSupplementDimIndicatorAttach/save`](domains/tag-695b1afe.md#op-4656f0329ad5) | saveUsingPOST_14 | 保存指标附件信息 |

## 缓存（1）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/cache/clear`](domains/tag-6cdba4aa.md#op-8bc493d5325f) | pageListUsingPOST_13 | :清楚缓存 |

## 自助分析工具对接（11）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/appCustomAnalyzeInfo/copy/{ids}`](domains/tag-9a9672e8.md#op-05bff4f6ea6c) | dv_139 | dv:复制 |
| POST | [`/api/v1/appIndicator/appCustomAnalyzeInfo/copyOne`](domains/tag-9a9672e8.md#op-c89d28e006ec) | dv_140 | dv:单个复制 |
| GET | [`/api/v1/appIndicator/appCustomAnalyzeInfo/delete/{ids}`](domains/tag-9a9672e8.md#op-3d8a591f5cea) | dv_141 | dv:删除 |
| POST | [`/api/v1/appIndicator/appCustomAnalyzeInfo/export`](domains/tag-9a9672e8.md#op-5b489bde96a5) | dv_148 | dv:导出文件 |
| GET | [`/api/v1/appIndicator/appCustomAnalyzeInfo/get/{id}`](domains/tag-9a9672e8.md#op-683f5762a291) | dv_142 | dv:获取单个信息 |
| POST | [`/api/v1/appIndicator/appCustomAnalyzeInfo/getCustomAnalyzeList`](domains/tag-9a9672e8.md#op-d1b152ac00aa) | dv_143 | dv:获取自定义报表列表 |
| GET | [`/api/v1/appIndicator/appCustomAnalyzeInfo/getMinioUrl/{id}`](domains/tag-9a9672e8.md#op-33b941fef58e) | dv_144 | dv:获取url |
| POST | [`/api/v1/appIndicator/appCustomAnalyzeInfo/import`](domains/tag-9a9672e8.md#op-ff6293b9b2d3) | dv_149 | dv:上传文件 |
| POST | [`/api/v1/appIndicator/appCustomAnalyzeInfo/list`](domains/tag-9a9672e8.md#op-deab25629aac) | dv_145 | dv:分页查询 |
| POST | [`/api/v1/appIndicator/appCustomAnalyzeInfo/save`](domains/tag-9a9672e8.md#op-05dab4cd3e9a) | dv_146 | dv:保存更新 |
| GET | [`/api/v1/appIndicator/appCustomAnalyzeInfo/updateMinioUrl/{id}`](domains/tag-9a9672e8.md#op-0664172b0594) | dv_147 | dv:更新MinioUrl |

## 自定义sql配置口径接口（2）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| GET | [`/api/v1/appIndicator/sqlHandler/queryTableSqlConfigStep`](domains/sql-55030cf6.md#op-f8d3660b0eec) | queryTableSqlConfigStepUsingGET | sql配置步骤查询 |
| POST | [`/api/v1/appIndicator/sqlHandler/saveTableSqlConfigStep`](domains/sql-55030cf6.md#op-96942d9754bd) | saveTableSqlConfigStepUsingPOST | 保存sql配置步骤 |

## 获取HDW表元数据信息（4）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/appCaliberHdwTableMetadata/delete/{ids}`](domains/hdw-cfab376d.md#op-9be80d496855) | dv_64 | dv:删除 |
| GET | [`/api/v1/appIndicator/appCaliberHdwTableMetadata/get/{id}`](domains/hdw-cfab376d.md#op-31364e11c330) | dv_65 | dv:获取单个信息 |
| POST | [`/api/v1/appIndicator/appCaliberHdwTableMetadata/list`](domains/hdw-cfab376d.md#op-6878e5f78257) | dv_66 | dv:分页查询 |
| POST | [`/api/v1/appIndicator/appCaliberHdwTableMetadata/save`](domains/hdw-cfab376d.md#op-e5f03014c110) | dv_67 | dv:保存 |

## 获取HDW表列元数据（4）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/appCaliberHdwTableColumnMetadata/delete/{ids}`](domains/hdw-fb111290.md#op-240b155c2b01) | dv_60 | dv:删除 |
| GET | [`/api/v1/appIndicator/appCaliberHdwTableColumnMetadata/get/{id}`](domains/hdw-fb111290.md#op-6f2ae6c25ff2) | dv_61 | dv:获取单个信息 |
| POST | [`/api/v1/appIndicator/appCaliberHdwTableColumnMetadata/list`](domains/hdw-fb111290.md#op-75b22d85a6b0) | dv_62 | dv:分页查询 |
| POST | [`/api/v1/appIndicator/appCaliberHdwTableColumnMetadata/save`](domains/hdw-fb111290.md#op-988bc82e1f2c) | dv_63 | dv:保存 |

## 血缘字段信息（4）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/appIndicator/appBloodTableColumn/delete/{ids}`](domains/tag-9e263d64.md#op-0b153dabe7b6) | dv_28 | dv:删除 |
| GET | [`/api/v1/appIndicator/appIndicator/appBloodTableColumn/get/{id}`](domains/tag-9e263d64.md#op-e580a1c0d704) | dv_29 | dv:获取单个信息 |
| POST | [`/api/v1/appIndicator/appIndicator/appBloodTableColumn/list`](domains/tag-9e263d64.md#op-0509afc3b1d7) | dv_30 | dv:分页查询 |
| POST | [`/api/v1/appIndicator/appIndicator/appBloodTableColumn/save`](domains/tag-9e263d64.md#op-404a701c62f5) | dv_31 | dv:保存 |

## 血缘日志（4）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/appBloodAnalysisLog/delete/{ids}`](domains/tag-098c1f1f.md#op-f1d17cd7d85b) | dv_7 | dv:删除 |
| GET | [`/api/v1/appIndicator/appBloodAnalysisLog/get/{id}`](domains/tag-098c1f1f.md#op-74d32fc10251) | dv_8 | dv:获取单个信息 |
| POST | [`/api/v1/appIndicator/appBloodAnalysisLog/list`](domains/tag-098c1f1f.md#op-4171621c0ca6) | dv_9 | dv:分页查询 |
| POST | [`/api/v1/appIndicator/appBloodAnalysisLog/save`](domains/tag-098c1f1f.md#op-e608d94b4ad2) | dv_10 | dv:保存 |

## 血缘表信息（8）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| GET | [`/api/v1/appIndicator/appBloodTableInfo/analysisAllSqlChildItemData`](domains/tag-77598d21.md#op-fad600278dd7) | analysisAllSqlChildItemDataUsingGET | 获取单个信息 |
| GET | [`/api/v1/appIndicator/appBloodTableInfo/analysisSql`](domains/tag-77598d21.md#op-62ed3925bcca) | analysisSingleChildItemDataUsingGET | 获取单个信息 |
| POST | [`/api/v1/appIndicator/appBloodTableInfo/delete/{ids}`](domains/tag-77598d21.md#op-2df882a0cdaa) | dv_32 | dv:删除 |
| GET | [`/api/v1/appIndicator/appBloodTableInfo/get/{id}`](domains/tag-77598d21.md#op-3d8dac945aca) | dv_33 | dv:获取单个信息 |
| POST | [`/api/v1/appIndicator/appBloodTableInfo/list`](domains/tag-77598d21.md#op-411553e6e013) | dv_34 | dv:分页查询 |
| GET | [`/api/v1/appIndicator/appBloodTableInfo/queryAnalysisProgress`](domains/tag-77598d21.md#op-dec8196cf808) | queryAnalysisProgressUsingGET | 查询最近解析批次列表 |
| GET | [`/api/v1/appIndicator/appBloodTableInfo/queryProgressByBatchNo`](domains/tag-77598d21.md#op-456b159057bf) | queryProgressByBatchNoUsingGET | 按批次号查询解析进度详情 |
| POST | [`/api/v1/appIndicator/appBloodTableInfo/save`](domains/tag-77598d21.md#op-a7a20debb352) | dv_35 | dv:保存 |

## 补录指标提醒规则配置（3）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| GET | [`/api/v1/appIndicator/appSupplementDimAlterRule/delete/{id}`](domains/tag-b9d36806.md#op-1eaf49370acf) | deleteUsingGET_3 | 删除 |
| POST | [`/api/v1/appIndicator/appSupplementDimAlterRule/list`](domains/tag-b9d36806.md#op-e97ceb930838) | pageListUsingPOST_9 | 分页查询 |
| POST | [`/api/v1/appIndicator/appSupplementDimAlterRule/save`](domains/tag-b9d36806.md#op-856dd0b77d93) | saveDimSupplementAlterRuleUsingPOST | 保存 |

## 补录数据（5）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/appQiHospitalValueY/delete/{ids}`](domains/tag-17b06060.md#op-23d9948c10ba) | dv_401 | dv:删除 |
| POST | [`/api/v1/appIndicator/appQiHospitalValueY/getDetail`](domains/tag-17b06060.md#op-c736a12eadf0) | dv_402 | dv:获取补录详情 |
| POST | [`/api/v1/appIndicator/appQiHospitalValueY/list`](domains/tag-17b06060.md#op-16aa9753b996) | dv_403 | dv:分页查询 |
| GET | [`/api/v1/appIndicator/appQiHospitalValueY/queryDepend/{indicator}`](domains/tag-17b06060.md#op-6a195dda55e8) | dv_404 | dv:查询依赖的指标 |
| POST | [`/api/v1/appIndicator/appQiHospitalValueY/save`](domains/tag-17b06060.md#op-c5dc4cf4342d) | dv_405 | dv:保存 |

## 补录明细数据导入审核（6）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| GET | [`/api/v1/appIndicator/uploadDetail/imports/attachment/download/{recordId}`](domains/tag-0e68b0e7.md#op-e1bfe8da8253) | downloadAttachmentUsingGET | 下载补录明细导入附件 |
| POST | [`/api/v1/appIndicator/uploadDetail/imports/audit`](domains/tag-0e68b0e7.md#op-5618a4640161) | auditUsingPOST | 审核补录明细导入记录 |
| POST | [`/api/v1/appIndicator/uploadDetail/imports/details/page`](domains/tag-0e68b0e7.md#op-52ec0965e80b) | pageDetailUsingPOST | 分页查询补录明细 |
| GET | [`/api/v1/appIndicator/uploadDetail/imports/records`](domains/tag-0e68b0e7.md#op-30f0c6bda172) | listRecordsUsingGET | 查询补录明细导入记录 |
| GET | [`/api/v1/appIndicator/uploadDetail/imports/template/download/{modelId}`](domains/tag-0e68b0e7.md#op-2602c797cab9) | exportTemplateUsingGET | 下载补录明细Excel模板 |
| POST | [`/api/v1/appIndicator/uploadDetail/imports/upload`](domains/tag-0e68b0e7.md#op-6c0832edc53f) | importDataUsingPOST | 导入补录明细数据 |

## 补录明细模型管理（6）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| GET | [`/api/v1/appIndicator/uploadDetail/models/delete/{id}`](domains/tag-3389110a.md#op-01cb225323c5) | deleteModelUsingGET | 删除补录模型和空物理表 |
| GET | [`/api/v1/appIndicator/uploadDetail/models/detail/{id}`](domains/tag-3389110a.md#op-8467ac1c2954) | detailModelUsingGET | 查询补录模型详情 |
| GET | [`/api/v1/appIndicator/uploadDetail/models/list`](domains/tag-3389110a.md#op-abff6d58a355) | listModelsUsingGET | 查询补录模型清单 |
| GET | [`/api/v1/appIndicator/uploadDetail/models/page`](domains/tag-3389110a.md#op-9015fe953a61) | pageModelsUsingGET | 分页查询补录模型清单 |
| POST | [`/api/v1/appIndicator/uploadDetail/models/parse-template/upload`](domains/tag-3389110a.md#op-2f7567ba39d5) | parseTemplateUsingPOST | 解析补录模板 |
| POST | [`/api/v1/appIndicator/uploadDetail/models/save`](domains/tag-3389110a.md#op-055854c41b80) | createModelUsingPOST | 确认创建补录模型 |

## 补录维度关系（5）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/appSupplementDimRelation/delete/{ids}`](domains/tag-491f5189.md#op-f2310fcb8dc7) | dv_411 | dv:删除 |
| GET | [`/api/v1/appIndicator/appSupplementDimRelation/get/{id}`](domains/tag-491f5189.md#op-f0e213502071) | dv_413 | dv:获取单个信息 |
| GET | [`/api/v1/appIndicator/appSupplementDimRelation/getAttach/{id}`](domains/tag-491f5189.md#op-3e7bc426c115) | dv_412 | dv:获取指标维度附件 |
| POST | [`/api/v1/appIndicator/appSupplementDimRelation/list`](domains/tag-491f5189.md#op-a55de0a8ff89) | dv_414 | dv:分页查询 |
| POST | [`/api/v1/appIndicator/appSupplementDimRelation/save`](domains/tag-491f5189.md#op-1e63dcac435d) | dv_415 | dv:保存 |

## 补录维度指标映射（4）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/appSupplementDimIndicator/delete/{ids}`](domains/tag-de22d362.md#op-cb9ec0621f0c) | dv_407 | dv:删除 |
| GET | [`/api/v1/appIndicator/appSupplementDimIndicator/get/{id}`](domains/tag-de22d362.md#op-a798a5d67f98) | dv_408 | dv:获取单个信息 |
| POST | [`/api/v1/appIndicator/appSupplementDimIndicator/list`](domains/tag-de22d362.md#op-5f490167a45f) | dv_409 | dv:分页查询 |
| POST | [`/api/v1/appIndicator/appSupplementDimIndicator/save`](domains/tag-de22d362.md#op-a04404b7ccfb) | dv_410 | dv:保存 |

## 补录维度配置（7）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| GET | [`/api/v1/appIndicator/appSupplementDimConfig/delete/{id}`](domains/tag-5aa846ca.md#op-44aad26090d9) | deleteUsingGET_4 | 删除 |
| GET | [`/api/v1/appIndicator/appSupplementDimConfig/downLoad/excelTemplate/{id}/{supplementFrequency}`](domains/tag-5aa846ca.md#op-cf337e764dc3) | exportIndicatorDataUsingGET_1 | 导出Excel指标数据 |
| POST | [`/api/v1/appIndicator/appSupplementDimConfig/import`](domains/tag-5aa846ca.md#op-50fe0b04dd53) | importDimSupplementDataUsingPOST | 导入Excel补录数据 |
| POST | [`/api/v1/appIndicator/appSupplementDimConfig/list`](domains/tag-5aa846ca.md#op-425aa809bbc0) | dv_406 | dv:分页查询 |
| GET | [`/api/v1/appIndicator/appSupplementDimConfig/queryDimRelation/{dimConfigId}`](domains/tag-5aa846ca.md#op-8acfc05135a2) | queryDimRelationUsingGET | 查询维度关系 |
| GET | [`/api/v1/appIndicator/appSupplementDimConfig/querySupplementConfigById/{id}`](domains/tag-5aa846ca.md#op-677a35f8e828) | querySupplementConfigByIdUsingGET | 获取单个信息 |
| POST | [`/api/v1/appIndicator/appSupplementDimConfig/save`](domains/tag-5aa846ca.md#op-a49ab7937067) | saveUsingPOST_13 | 保存 |

## 补录角色指标管理（14）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/appIndicatorRole/batchSaveRoleIndicatorByCaliberCode`](domains/tag-8b190f06.md#op-88c145130f04) | dv_383 | dv:按口径代码批量保存角色和指标关系 |
| POST | [`/api/v1/appIndicator/appIndicatorRole/deleteRoleIndicator`](domains/tag-8b190f06.md#op-35d96087cb4e) | dv_384 | dv:删除角色和指标关系 |
| POST | [`/api/v1/appIndicator/appIndicatorRole/downLoad/indicatorData`](domains/tag-8b190f06.md#op-b70bfdd84108) | exportIndicatorDataUsingPOST_1 | 导出Excel指标数据 |
| POST | [`/api/v1/appIndicator/appIndicatorRole/getIndicatorListByApplicationTheme`](domains/tag-8b190f06.md#op-1f7b9db848ff) | queryApplicationThemeIndicatorBySupplementRoleUsingPOST | 根据应用主题查询指标列表，标识已选指标 |
| POST | [`/api/v1/appIndicator/appIndicatorRole/getIndicatorListByBusiDomain`](domains/tag-8b190f06.md#op-3bccb70111dc) | getIndicatorListByBusiDomainUsingPOST_1 | 根据业务域查询指标列表，标识已选指标 |
| POST | [`/api/v1/appIndicator/appIndicatorRole/getSupplementRoleSummary`](domains/tag-8b190f06.md#op-dfc3ddd912ce) | getSupplementRoleSummaryUsingPOST | 指标补录角色补录情况概况 |
| GET | [`/api/v1/appIndicator/appIndicatorRole/indicatorCaliberConfirm`](domains/tag-8b190f06.md#op-69301041c1a9) | indicatorCaliberConfirmUsingGET | 确认指标口径数据 |
| GET | [`/api/v1/appIndicator/appIndicatorRole/queryIndicatorConfirmDetail`](domains/tag-8b190f06.md#op-cbf0b28df9d5) | queryIndicatorConfirmDetailUsingGET | 指标确认口径详情 |
| POST | [`/api/v1/appIndicator/appIndicatorRole/queryIndicatorConfirmList`](domains/tag-8b190f06.md#op-7c7d5f88dfa0) | queryIndicatorConfirmListUsingPOST | 指标结果确认列表 |
| POST | [`/api/v1/appIndicator/appIndicatorRole/queryIndicatorList`](domains/tag-8b190f06.md#op-1d172bf8f846) | queryIndicatorListUsingPOST_1 | 指标查询列表 |
| POST | [`/api/v1/appIndicator/appIndicatorRole/queryRolesIndicatorList`](domains/tag-8b190f06.md#op-554d3e4c9517) | querySupplementRolesIndicatorListUsingPOST | 分页查询补录角色指标列表 |
| POST | [`/api/v1/appIndicator/appIndicatorRole/saveRoleIndicator`](domains/tag-8b190f06.md#op-07b4ff4b52b2) | dv_385 | dv:保存角色和指标关系 |
| POST | [`/api/v1/appIndicator/appIndicatorRole/switchSeqNo`](domains/tag-8b190f06.md#op-b9f69bf14868) | switchSeqNoUsingPOST | 通过切换序号改变排序 |
| POST | [`/api/v1/appIndicator/appIndicatorRole/updateIndicatorDeptFilterFlag`](domains/tag-8b190f06.md#op-816e852ec155) | updateIndicatorRoleFilterDeptFlagUsingPOST | 更新指标科室过滤标识 |

## 表信息（4）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/appCaliberTableInfo/delete/{ids}`](domains/tag-c48cadc8.md#op-34df446c03b0) | deleteUsingPOST_4 | 删除 |
| GET | [`/api/v1/appIndicator/appCaliberTableInfo/get/{id}`](domains/tag-c48cadc8.md#op-1a0a7d5f4ab0) | getByIdUsingGET_4 | 获取单个信息 |
| POST | [`/api/v1/appIndicator/appCaliberTableInfo/list`](domains/tag-c48cadc8.md#op-f5c967cbb75c) | pageListUsingPOST_4 | 分页查询 |
| POST | [`/api/v1/appIndicator/appCaliberTableInfo/save`](domains/tag-c48cadc8.md#op-a9ce03df26bd) | saveUsingPOST_5 | 保存 |

## 表关系（4）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| GET | [`/api/v1/appIndicator/appCaliberTableRelationship/delete/{id}`](domains/tag-6ced3f70.md#op-297cc828bde9) | deleteUsingGET_1 | 删除 |
| POST | [`/api/v1/appIndicator/appCaliberTableRelationship/list`](domains/tag-6ced3f70.md#op-ad723b398332) | pageListUsingPOST_5 | 分页查询 |
| GET | [`/api/v1/appIndicator/appCaliberTableRelationship/queryTableRelationDetail/{id}`](domains/tag-6ced3f70.md#op-49fb493a42b6) | queryTableRelationDetailUsingGET | 查询详情 |
| POST | [`/api/v1/appIndicator/appCaliberTableRelationship/save`](domains/tag-6ced3f70.md#op-91678e1978d6) | saveUsingPOST_6 | 保存 |

## 表列信息（4）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/appCaliberTableColumn/delete/{ids}`](domains/tag-93cf6403.md#op-79b9bb35c0c3) | deleteUsingPOST_2 | 删除 |
| GET | [`/api/v1/appIndicator/appCaliberTableColumn/get/{id}`](domains/tag-93cf6403.md#op-3a6656da6b22) | getByIdUsingGET_2 | 获取单个信息 |
| POST | [`/api/v1/appIndicator/appCaliberTableColumn/list`](domains/tag-93cf6403.md#op-fab098fd8cd5) | pageListUsingPOST_2 | 分页查询 |
| POST | [`/api/v1/appIndicator/appCaliberTableColumn/save`](domains/tag-93cf6403.md#op-34ed2ecf8f1b) | saveUsingPOST_3 | 保存 |

## 表列映射信息（4）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/appCaliberTableColumnMapping/delete/{ids}`](domains/tag-49be1cfb.md#op-b280856c19dd) | deleteUsingPOST_3 | 删除 |
| GET | [`/api/v1/appIndicator/appCaliberTableColumnMapping/get/{id}`](domains/tag-49be1cfb.md#op-42e1d519ee25) | getByIdUsingGET_3 | 获取单个信息 |
| POST | [`/api/v1/appIndicator/appCaliberTableColumnMapping/list`](domains/tag-49be1cfb.md#op-730ffb9c3499) | pageListUsingPOST_3 | 分页查询 |
| POST | [`/api/v1/appIndicator/appCaliberTableColumnMapping/save`](domains/tag-49be1cfb.md#op-b96dc2e623d6) | saveUsingPOST_4 | 保存 |

## 表列条件信息（4）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/appCaliberTableColumnCondition/delete/{ids}`](domains/tag-1d8aa3c4.md#op-504d13aac862) | deleteUsingPOST_1 | 删除 |
| GET | [`/api/v1/appIndicator/appCaliberTableColumnCondition/get/{id}`](domains/tag-1d8aa3c4.md#op-fb2ec0bd6ac0) | getByIdUsingGET_1 | 获取单个信息 |
| POST | [`/api/v1/appIndicator/appCaliberTableColumnCondition/list`](domains/tag-1d8aa3c4.md#op-fa60a64ebeda) | pageListUsingPOST_1 | 分页查询 |
| POST | [`/api/v1/appIndicator/appCaliberTableColumnCondition/save`](domains/tag-1d8aa3c4.md#op-cd5db0d09b48) | saveUsingPOST_2 | 保存 |

## 表组字段配置（4）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/appCaliberTableGroupField/delete/{ids}`](domains/tag-9b8fe163.md#op-5b65ef434071) | dv_111 | dv:删除 |
| GET | [`/api/v1/appIndicator/appCaliberTableGroupField/get/{id}`](domains/tag-9b8fe163.md#op-4fb0bcc3280c) | dv_112 | dv:获取单个信息 |
| POST | [`/api/v1/appIndicator/appCaliberTableGroupField/list`](domains/tag-9b8fe163.md#op-184e716e3baf) | dv_113 | dv:分页查询 |
| POST | [`/api/v1/appIndicator/appCaliberTableGroupField/save`](domains/tag-9b8fe163.md#op-aa8b5e7cc877) | dv_114 | dv:保存 |

## 表组管理（7）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/appCaliberTableGroup/delete/{id}`](domains/tag-22b25dd6.md#op-beb4b9e086b3) | dv_106 | dv:删除 |
| GET | [`/api/v1/appIndicator/appCaliberTableGroup/get/{id}`](domains/tag-22b25dd6.md#op-ab73209161bf) | dv_107 | dv:获取单个信息 |
| POST | [`/api/v1/appIndicator/appCaliberTableGroup/getTableGroupCode`](domains/tag-22b25dd6.md#op-8e5d93e2ad8c) | getTableGroupCodeUsingPOST | 生成表组编码 |
| GET | [`/api/v1/appIndicator/appCaliberTableGroup/queryGroupAndTableTree`](domains/tag-22b25dd6.md#op-1460f9a7c102) | dv_108 | dv:查询组和表结构树 |
| GET | [`/api/v1/appIndicator/appCaliberTableGroup/queryGroupField`](domains/tag-22b25dd6.md#op-18a491e6604f) | queryTableGroupTreeUsingGET | 根据组Id查询配置的字段 |
| GET | [`/api/v1/appIndicator/appCaliberTableGroup/queryTableGroupTree`](domains/tag-22b25dd6.md#op-ce7dee70d29e) | dv_109 | dv:查询组结构树 |
| POST | [`/api/v1/appIndicator/appCaliberTableGroup/save`](domains/tag-22b25dd6.md#op-dcfc65b7535d) | dv_110 | dv:保存 |

## 表血缘关系（4）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/appBloodTableRelation/delete/{ids}`](domains/tag-3b593dde.md#op-ca1d72037df4) | dv_36 | dv:删除 |
| GET | [`/api/v1/appIndicator/appBloodTableRelation/get/{id}`](domains/tag-3b593dde.md#op-aa8aa8bb1de3) | dv_37 | dv:获取单个信息 |
| POST | [`/api/v1/appIndicator/appBloodTableRelation/list`](domains/tag-3b593dde.md#op-1b2c9eb94c4a) | dv_38 | dv:分页查询 |
| POST | [`/api/v1/appIndicator/appBloodTableRelation/save`](domains/tag-3b593dde.md#op-2ae4429d67ff) | dv_39 | dv:保存 |

## 过滤条件组映射（4）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appCaliberTableColumnGroupMapping/delete/{ids}`](domains/tag-a11dcbf3.md#op-73c849e28d19) | dv_98 | dv:删除 |
| GET | [`/api/v1/appCaliberTableColumnGroupMapping/get/{id}`](domains/tag-a11dcbf3.md#op-8a557f67e18b) | dv_99 | dv:获取单个信息 |
| POST | [`/api/v1/appCaliberTableColumnGroupMapping/list`](domains/tag-a11dcbf3.md#op-c5f0431f81f4) | dv_100 | dv:分页查询 |
| POST | [`/api/v1/appCaliberTableColumnGroupMapping/save`](domains/tag-a11dcbf3.md#op-b9acb3979b8f) | dv_101 | dv:保存 |

## 重庆军考制式报表（2）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/queryReportData`](domains/tag-b7b068df.md#op-b38cc1339757) | dv | dv:获取数据 |
| POST | [`/api/v1/appIndicator/updateOrSaveReportData`](domains/tag-b7b068df.md#op-a73131d0721a) | dv_1 | dv:更新保存数据 |

## 院区科室（2）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/dimKsxx/fy/list`](domains/tag-46910557.md#op-f24274f06443) | dv_446 | dv:分院 |
| POST | [`/api/v1/dimKsxx/ks/list`](domains/tag-46910557.md#op-64ea1ee575f9) | dv_445 | dv:分页查询 |

## 集团信息（1）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/appIndicator/dimHospitalScope/list`](domains/tag-dcc95bc7.md#op-06465c349a08) | listUsingPOST | 根据集团医院代码 查询集团信息 |
