# 接口索引

共 158 个 HTTP 操作、158 个路径；按 Swagger 标签列出。

以 `HTTP 方法 + 路径` 定位接口；operationId 用于检索。

## DataFactory（127）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| GET | [`/api/v1/auth/getInfo`](domains/datafactory-1feebc11.md#op-66efb4aabc87) | auth | auth:获取用户信息 |
| GET | [`/api/v1/auth/getRouters`](domains/datafactory-1feebc11.md#op-84f0cde599d8) | auth_1 | auth:获取路由信息 |
| POST | [`/api/v1/auth/logout`](domains/datafactory-1feebc11.md#op-a8fb4487d01a) | auth_2 | auth:退出登录 |
| POST | [`/api/v1/auth/unified/getUserInfo`](domains/datafactory-1feebc11.md#op-6caf4c83af97) | auth_3 | auth:根据token获取用户信息 |
| POST | [`/api/v1/auth/unified/verify`](domains/datafactory-1feebc11.md#op-79eb911f231a) | auth_4 | auth:token鉴权 |
| POST | [`/api/v1/captchaImage`](domains/datafactory-1feebc11.md#op-37c23cd5d541) | Kaptchar | Kaptchar:获取验证码 |
| GET | [`/api/v1/common/download`](domains/datafactory-1feebc11.md#op-da534a49a66f) | 通用_1 | 通用:通用下载 |
| GET | [`/api/v1/common/download/resource`](domains/datafactory-1feebc11.md#op-4fb2da4eb82c) | 通用_2 | 通用:本地资源通用下载 |
| POST | [`/api/v1/common/upload`](domains/datafactory-1feebc11.md#op-c4373d125db6) | 通用 | 通用:通用上传 |
| POST | [`/api/v1/portal/common/uploadFiles`](domains/datafactory-1feebc11.md#op-11e62d29b050) | 统一权限 | 统一权限:上传文件 |
| POST | [`/api/v1/portal/index/updateUser`](domains/datafactory-1feebc11.md#op-8d250a44da5b) | 统一权限_1 | 统一权限:修改用户信息 |
| POST | [`/api/v1/portal/login/getHospitalInfo`](domains/datafactory-1feebc11.md#op-e3ff69d233b1) | 统一权限_2 | 统一权限:获取登录用户所属院区信息 |
| POST | [`/api/v1/portal/login/getUserInfo`](domains/datafactory-1feebc11.md#op-2cd1f37009a5) | 统一权限_4 | 统一权限:获取登录用户信息 |
| POST | [`/api/v1/portal/login/jcpt/menus`](domains/datafactory-1feebc11.md#op-2901ab8fb2a9) | 统一权限_3 | 统一权限:集成平台获取登录信息 |
| POST | [`/api/v1/sysApp/delete/{ids}`](domains/datafactory-1feebc11.md#op-94114a3f1391) | App | App:删除 |
| GET | [`/api/v1/sysApp/get/{id}`](domains/datafactory-1feebc11.md#op-917316d01aab) | App_1 | App:获取单个信息 |
| POST | [`/api/v1/sysApp/list`](domains/datafactory-1feebc11.md#op-1e4ba791ed3f) | App_2 | App:分页查询 |
| POST | [`/api/v1/sysApp/save`](domains/datafactory-1feebc11.md#op-ff2a3809e477) | App_3 | App:保存 |
| POST | [`/api/v1/sysConfig/delete/{ids}`](domains/datafactory-1feebc11.md#op-92ed325ac88d) | Config | Config:删除 |
| GET | [`/api/v1/sysConfig/get/{id}`](domains/datafactory-1feebc11.md#op-f947da2f6082) | Config_2 | Config:获取单个信息 |
| GET | [`/api/v1/sysConfig/getByKey/{configKey}`](domains/datafactory-1feebc11.md#op-c09e2af96fa9) | Config_1 | Config:根据configKey获取系统参数 |
| POST | [`/api/v1/sysConfig/list`](domains/datafactory-1feebc11.md#op-de3982b505df) | Config_3 | Config:分页查询 |
| POST | [`/api/v1/sysConfig/save`](domains/datafactory-1feebc11.md#op-5d47d1804af4) | Config_4 | Config:保存 |
| POST | [`/api/v1/sysDept/delete/{ids}`](domains/datafactory-1feebc11.md#op-1669b24afd58) | Dept | Dept:删除 |
| GET | [`/api/v1/sysDept/get/{id}`](domains/datafactory-1feebc11.md#op-a57c5d2d7cb8) | Dept_1 | Dept:获取单个信息 |
| POST | [`/api/v1/sysDept/list`](domains/datafactory-1feebc11.md#op-42d5c49cb2e6) | Dept_2 | Dept:分页查询 |
| GET | [`/api/v1/sysDept/roleDeptTreeselect/{roleId}`](domains/datafactory-1feebc11.md#op-b3260cf0b6d8) | Dept_3 | Dept:角色部门列表树 |
| POST | [`/api/v1/sysDept/save`](domains/datafactory-1feebc11.md#op-173c4dc57745) | Dept_4 | Dept:保存 |
| POST | [`/api/v1/sysDept/treeselect`](domains/datafactory-1feebc11.md#op-07242e4ddaf5) | Dept_5 | Dept:部门下拉树列表 |
| POST | [`/api/v1/sysDictData/delete/{ids}`](domains/datafactory-1feebc11.md#op-c75b199e6ff8) | DictData | DictData:删除 |
| GET | [`/api/v1/sysDictData/get/{id}`](domains/datafactory-1feebc11.md#op-858731132a96) | DictData_1 | DictData:获取单个信息 |
| GET | [`/api/v1/sysDictData/get/{type}/{value}`](domains/datafactory-1feebc11.md#op-88a07e8d8cfc) | DictData_2 | DictData:根据字典类别获取单个信信息 |
| POST | [`/api/v1/sysDictData/list`](domains/datafactory-1feebc11.md#op-2a88a69a0904) | DictData_4 | DictData:分页查询 |
| POST | [`/api/v1/sysDictData/list-all/{type}`](domains/datafactory-1feebc11.md#op-89fd83ca66ad) | DictData_3 | DictData:列表查询 |
| POST | [`/api/v1/sysDictData/save`](domains/datafactory-1feebc11.md#op-d311d2bb7eb1) | DictData_5 | DictData:保存 |
| POST | [`/api/v1/sysDictType/delete/{ids}`](domains/datafactory-1feebc11.md#op-b6197f182292) | DictType | DictType:删除 |
| GET | [`/api/v1/sysDictType/get/{id}`](domains/datafactory-1feebc11.md#op-70a2021ede05) | DictType_1 | DictType:获取单个信息 |
| POST | [`/api/v1/sysDictType/list`](domains/datafactory-1feebc11.md#op-fd9be2f32363) | DictType_2 | DictType:分页查询 |
| POST | [`/api/v1/sysDictType/save`](domains/datafactory-1feebc11.md#op-ec74150f8216) | DictType_3 | DictType:保存 |
| POST | [`/api/v1/sysHelpCategory/delete/{id}`](domains/datafactory-1feebc11.md#op-c72400493700) | HelpCategory | HelpCategory:删除 |
| POST | [`/api/v1/sysHelpCategory/save`](domains/datafactory-1feebc11.md#op-d5210a7a5fe5) | HelpCategory_1 | HelpCategory:保存 |
| POST | [`/api/v1/sysHelpCategory/tree`](domains/datafactory-1feebc11.md#op-0fb7484eec48) | HelpCategory_2 | HelpCategory:帮助中心分类树 |
| POST | [`/api/v1/sysHelpDetail/detail/{categoryId}`](domains/datafactory-1feebc11.md#op-12ca57f41415) | SysHelpDetail | SysHelpDetail:详情 |
| POST | [`/api/v1/sysHelpDetail/detailByName/{categoryName}`](domains/datafactory-1feebc11.md#op-b31f08f33e3b) | SysHelpDetail_1 | SysHelpDetail:分类名查找详情 |
| POST | [`/api/v1/sysHelpDetail/list`](domains/datafactory-1feebc11.md#op-0fa33608cec5) | SysHelpDetail_2 | SysHelpDetail:分页查询 |
| POST | [`/api/v1/sysHelpDetail/save`](domains/datafactory-1feebc11.md#op-368c55b49d73) | SysHelpDetail_3 | SysHelpDetail:保存 |
| POST | [`/api/v1/sysHelpDetail/upLoadFile`](domains/datafactory-1feebc11.md#op-1d0aa222a5cb) | SysHelpDetail_4 | SysHelpDetail:上传帮助文档 |
| POST | [`/api/v1/sysJob/delete/{ids}`](domains/datafactory-1feebc11.md#op-f0a97b488c2d) | Job | Job:删除 |
| GET | [`/api/v1/sysJob/get/{id}`](domains/datafactory-1feebc11.md#op-21d092a6ce39) | Job_1 | Job:获取单个信息 |
| POST | [`/api/v1/sysJob/list`](domains/datafactory-1feebc11.md#op-9a549e181838) | Job_2 | Job:分页查询 |
| POST | [`/api/v1/sysJob/save`](domains/datafactory-1feebc11.md#op-0b6c3b484759) | Job_3 | Job:保存 |
| POST | [`/api/v1/sysJobLog/delete/{ids}`](domains/datafactory-1feebc11.md#op-10901058cc0e) | JobLog | JobLog:删除 |
| GET | [`/api/v1/sysJobLog/get/{id}`](domains/datafactory-1feebc11.md#op-c09e4cd5f6dc) | JobLog_1 | JobLog:获取单个信息 |
| POST | [`/api/v1/sysJobLog/list`](domains/datafactory-1feebc11.md#op-5f111ed82a20) | JobLog_2 | JobLog:分页查询 |
| POST | [`/api/v1/sysJobLog/save`](domains/datafactory-1feebc11.md#op-ac8beca40e71) | JobLog_3 | JobLog:保存 |
| POST | [`/api/v1/sysLang/batchSave`](domains/datafactory-1feebc11.md#op-ada60b15ade3) | SysLangDto_4 | SysLangDto:批量保存 |
| POST | [`/api/v1/sysLang/delete/{ids}`](domains/datafactory-1feebc11.md#op-8fdd55309ef7) | SysLangDto | SysLangDto:删除 |
| GET | [`/api/v1/sysLang/get/{id}`](domains/datafactory-1feebc11.md#op-d8397491edfe) | SysLangDto_1 | SysLangDto:获取单个信息 |
| POST | [`/api/v1/sysLang/pageList`](domains/datafactory-1feebc11.md#op-5d74e78dedab) | SysLangDto_2 | SysLangDto:分页列表 |
| POST | [`/api/v1/sysLang/save`](domains/datafactory-1feebc11.md#op-e3a9f50d21f6) | SysLangDto_3 | SysLangDto:保存 |
| POST | [`/api/v1/sysLog/recode`](domains/datafactory-1feebc11.md#op-4765cde028de) | 日志 | 日志:日志记录 |
| POST | [`/api/v1/sysLogininfor/delete/{ids}`](domains/datafactory-1feebc11.md#op-0f50331dc1bf) | Logininfor | Logininfor:删除 |
| GET | [`/api/v1/sysLogininfor/get/{id}`](domains/datafactory-1feebc11.md#op-6e28fcb1c993) | Logininfor_1 | Logininfor:获取单个信息 |
| POST | [`/api/v1/sysLogininfor/list`](domains/datafactory-1feebc11.md#op-4ba6a3575a90) | Logininfor_2 | Logininfor:分页查询 |
| POST | [`/api/v1/sysLogininfor/save`](domains/datafactory-1feebc11.md#op-8670b4e9097c) | Logininfor_3 | Logininfor:保存 |
| GET | [`/api/v1/sysMenu/app/menu/{userId}`](domains/datafactory-1feebc11.md#op-2ec912bc71aa) | Menu_3 | Menu:根据用户ID查询所有app、菜单树 |
| POST | [`/api/v1/sysMenu/batchUpdateByAppId/{appId}`](domains/datafactory-1feebc11.md#op-aff083f20de5) | Menu | Menu:应用菜单批量保存 |
| POST | [`/api/v1/sysMenu/delete/{ids}`](domains/datafactory-1feebc11.md#op-5a4fc1925d15) | Menu_1 | Menu:删除 |
| GET | [`/api/v1/sysMenu/get/{id}`](domains/datafactory-1feebc11.md#op-b6ef17654076) | Menu_4 | Menu:获取单个信息 |
| POST | [`/api/v1/sysMenu/isPermit`](domains/datafactory-1feebc11.md#op-b3a8482d2ea6) | Menu_6 | Menu:按钮权限 |
| POST | [`/api/v1/sysMenu/list`](domains/datafactory-1feebc11.md#op-70f759b7baf1) | Menu_7 | Menu:分页查询 |
| POST | [`/api/v1/sysMenu/list/all`](domains/datafactory-1feebc11.md#op-725450ae395f) | Menu_2 | Menu:查询所有应用及菜单 |
| POST | [`/api/v1/sysMenu/list/{appId}`](domains/datafactory-1feebc11.md#op-f2cbb398c12a) | Menu_8 | Menu:根据应用ID分页查询 |
| GET | [`/api/v1/sysMenu/menuTree/{userId}`](domains/datafactory-1feebc11.md#op-69f06591ffa3) | Menu_5 | Menu:根据用户ID查询树形菜单 |
| POST | [`/api/v1/sysMenu/save`](domains/datafactory-1feebc11.md#op-ab24bf74cf5b) | Menu_9 | Menu:保存 |
| POST | [`/api/v1/sysNotice/delete/{ids}`](domains/datafactory-1feebc11.md#op-e7361308ce42) | Notice | Notice:删除 |
| GET | [`/api/v1/sysNotice/get/{id}`](domains/datafactory-1feebc11.md#op-058d50fb78bc) | Notice_1 | Notice:获取单个信息 |
| POST | [`/api/v1/sysNotice/list`](domains/datafactory-1feebc11.md#op-930641194be6) | Notice_2 | Notice:分页查询 |
| POST | [`/api/v1/sysNotice/save`](domains/datafactory-1feebc11.md#op-8e6fe8109f61) | Notice_3 | Notice:保存 |
| POST | [`/api/v1/sysOperLog/delete/{ids}`](domains/datafactory-1feebc11.md#op-e078a1420b66) | OperLog | OperLog:删除 |
| GET | [`/api/v1/sysOperLog/get/{id}`](domains/datafactory-1feebc11.md#op-7ca1c6012a0e) | OperLog_1 | OperLog:获取单个信息 |
| POST | [`/api/v1/sysOperLog/list/{appName}`](domains/datafactory-1feebc11.md#op-04cb4ad723f7) | OperLog_2 | OperLog:分页查询 |
| POST | [`/api/v1/sysOperLog/save`](domains/datafactory-1feebc11.md#op-7a0099768423) | OperLog_3 | OperLog:保存 |
| POST | [`/api/v1/sysOrg/delete/{ids}`](domains/datafactory-1feebc11.md#op-e1516942740a) | 机构 | 机构:删除 |
| GET | [`/api/v1/sysOrg/get/{id}`](domains/datafactory-1feebc11.md#op-5690166a5f02) | 机构_1 | 机构:获取单个信息 |
| POST | [`/api/v1/sysOrg/getOrgListByOrgId`](domains/datafactory-1feebc11.md#op-2cb18f13fafb) | 机构_2 | 机构:通过机构ID获取机构列表及下级 |
| POST | [`/api/v1/sysOrg/getSysOrg`](domains/datafactory-1feebc11.md#op-dca718618b93) | getSysOrgUsingPOST | 获取机构树 |
| POST | [`/api/v1/sysOrg/list`](domains/datafactory-1feebc11.md#op-626dea4503bb) | 机构_4 | 机构:分页查询，不包含隐藏的根节点 |
| POST | [`/api/v1/sysOrg/public/acceptNotice`](domains/datafactory-1feebc11.md#op-0ae098461e7e) | MDM机构同步 | MDM机构同步:MDM机构同步 |
| POST | [`/api/v1/sysOrg/save`](domains/datafactory-1feebc11.md#op-96d8efa394d3) | 机构_5 | 机构:保存 |
| GET | [`/api/v1/sysOrg/tree/{id}`](domains/datafactory-1feebc11.md#op-cfe0348a2821) | 机构_3 | 机构:获取机构树 |
| POST | [`/api/v1/sysOrg/treeList`](domains/datafactory-1feebc11.md#op-219247c2d5a8) | 机构_6 | 机构:机构数查询,包含隐藏的根节点 |
| POST | [`/api/v1/sysRole/delete/{ids}`](domains/datafactory-1feebc11.md#op-e98eef8a1944) | Role | Role:删除 |
| GET | [`/api/v1/sysRole/get/{id}`](domains/datafactory-1feebc11.md#op-ac2f75d01512) | Role_1 | Role:获取单个信息 |
| POST | [`/api/v1/sysRole/list`](domains/datafactory-1feebc11.md#op-a9d3a38ef6b8) | Role_2 | Role:分页查询 |
| POST | [`/api/v1/sysRole/save`](domains/datafactory-1feebc11.md#op-8239d048c646) | Role_3 | Role:保存 |
| POST | [`/api/v1/sysRoleDept/delete/{ids}`](domains/datafactory-1feebc11.md#op-7b543c793851) | RoleDept | RoleDept:删除 |
| GET | [`/api/v1/sysRoleDept/get/{id}`](domains/datafactory-1feebc11.md#op-3e8afdc1f528) | RoleDept_1 | RoleDept:获取单个信息 |
| POST | [`/api/v1/sysRoleDept/isPermitOperate/{roleId}`](domains/datafactory-1feebc11.md#op-d36cc5827991) | RoleDept_2 | RoleDept:是否容许操作 |
| POST | [`/api/v1/sysRoleDept/list`](domains/datafactory-1feebc11.md#op-8000fee51a21) | RoleDept_3 | RoleDept:分页查询 |
| POST | [`/api/v1/sysRoleDept/save`](domains/datafactory-1feebc11.md#op-0cc7fb381076) | RoleDept_4 | RoleDept:保存 |
| POST | [`/api/v1/sysRoleMenu/delete/{ids}`](domains/datafactory-1feebc11.md#op-9f67c10e23ef) | RoleMenu | RoleMenu:删除 |
| GET | [`/api/v1/sysRoleMenu/get/{id}`](domains/datafactory-1feebc11.md#op-ccbf58cddcbc) | RoleMenu_2 | RoleMenu:获取单个信息 |
| POST | [`/api/v1/sysRoleMenu/list`](domains/datafactory-1feebc11.md#op-1f6b678ea38f) | RoleMenu_3 | RoleMenu:分页查询 |
| POST | [`/api/v1/sysRoleMenu/list/app/menus/{roleId}`](domains/datafactory-1feebc11.md#op-529e941f736e) | RoleMenu_1 | RoleMenu:查询角色下所有应用及菜单 |
| POST | [`/api/v1/sysRoleMenu/save`](domains/datafactory-1feebc11.md#op-26767e6e9b0f) | RoleMenu_4 | RoleMenu:保存 |
| POST | [`/api/v1/sysRoleMenu/save/{roleId}`](domains/datafactory-1feebc11.md#op-5ebf4b332cf3) | RoleMenu_6 | RoleMenu:批量分配应用及其菜单 |
| POST | [`/api/v1/sysRoleMenu/save/{roleId}/{appId}/{menuMapIds}`](domains/datafactory-1feebc11.md#op-c32c9b4d2eec) | RoleMenu_5 | RoleMenu:根据APPID批量保存 |
| POST | [`/api/v1/sysUser/avatar`](domains/datafactory-1feebc11.md#op-cc33f3928646) | User | User:头像上传 |
| POST | [`/api/v1/sysUser/delete/{id}`](domains/datafactory-1feebc11.md#op-ade8d222c81b) | User_1 | User:删除 |
| POST | [`/api/v1/sysUser/forcePassword`](domains/datafactory-1feebc11.md#op-928f2e752fad) | User_4 | User:强制密码 |
| GET | [`/api/v1/sysUser/get/{id}`](domains/datafactory-1feebc11.md#op-8882229abb7b) | User_2 | User:获取单个信息 |
| POST | [`/api/v1/sysUser/getUserInfo`](domains/datafactory-1feebc11.md#op-8098f291b6fe) | User_3 | User:获取登陆用户信息 |
| POST | [`/api/v1/sysUser/list`](domains/datafactory-1feebc11.md#op-babf54b8f0d7) | User_5 | User:分页查询 |
| POST | [`/api/v1/sysUser/list/byrole`](domains/datafactory-1feebc11.md#op-418ebdf03280) | User_6 | User:根据角色分页查询 |
| POST | [`/api/v1/sysUser/remove/department/{id}`](domains/datafactory-1feebc11.md#op-28ebc61da539) | User_7 | User:从部门移除 |
| POST | [`/api/v1/sysUser/save`](domains/datafactory-1feebc11.md#op-79b8b44687de) | User_8 | User:保存 |
| POST | [`/api/v1/sysUser/updatePwd`](domains/datafactory-1feebc11.md#op-483bccaf831f) | User_11 | User:修改密码 |
| POST | [`/api/v1/sysUser/userAll/`](domains/datafactory-1feebc11.md#op-d4017cb24104) | User_9 | User:获取所有用户信息 |
| POST | [`/api/v1/sysUser/userBatch/{userIds}`](domains/datafactory-1feebc11.md#op-73e9ea08b68b) | User_10 | User:通过userId批量获取用户信息 |
| POST | [`/api/v1/sysUser/userdept/batch`](domains/datafactory-1feebc11.md#op-f5a054221695) | User_12 | User:批量绑定用户部门 |
| POST | [`/api/v1/sysUserRole/delete/{ids}`](domains/datafactory-1feebc11.md#op-86902e74b611) | UserRole | UserRole:删除 |
| POST | [`/api/v1/sysUserRole/delete/{roleId}/{userIds}`](domains/datafactory-1feebc11.md#op-fbec000aba9a) | UserRole_1 | UserRole:删除用户 |
| GET | [`/api/v1/sysUserRole/get/{id}`](domains/datafactory-1feebc11.md#op-22178c9421ff) | UserRole_2 | UserRole:获取单个信息 |
| POST | [`/api/v1/sysUserRole/list`](domains/datafactory-1feebc11.md#op-5f64330b1648) | UserRole_3 | UserRole:分页查询 |
| POST | [`/api/v1/sysUserRole/save`](domains/datafactory-1feebc11.md#op-7c1ef02e36fc) | UserRole_4 | UserRole:保存 |
| POST | [`/api/v1/sysUserRole/savebatch`](domains/datafactory-1feebc11.md#op-e1945926cf51) | UserRole_5 | UserRole:批量保存 |

## DataIntegration（16）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/MetaData/realtime/job`](domains/dataintegration-e5222237.md#op-696ef69ac7f8) | 实时元数据 | 实时元数据:实时元数据采集作业 |
| GET | [`/api/v1/MetaData/realtime/refreshDataSourceMeta`](domains/dataintegration-e5222237.md#op-4ca11a9b1a92) | refreshDataSourceMetaUsingGET | 刷新数据源元数据信息 |
| POST | [`/api/v1/dfDiDatasource/delete/{ids}`](domains/dataintegration-e5222237.md#op-758449eb9283) | 数据源 | 数据源:删除 |
| GET | [`/api/v1/dfDiDatasource/detail/{id}`](domains/dataintegration-e5222237.md#op-1fb2db9b3a1a) | 数据源_5 | 数据源:获取单个详情，带加密密码 |
| GET | [`/api/v1/dfDiDatasource/get/original/{id}`](domains/dataintegration-e5222237.md#op-647b578a5270) | 数据源_2 | 数据源:获取单个信息(不隐藏密码) |
| GET | [`/api/v1/dfDiDatasource/get/{id}`](domains/dataintegration-e5222237.md#op-3ae65f392b94) | 数据源_1 | 数据源:获取单个信息 |
| GET | [`/api/v1/dfDiDatasource/getClusterList`](domains/dataintegration-e5222237.md#op-76cbf376d10f) | 数据源_3 | 数据源:获取集群列表 |
| POST | [`/api/v1/dfDiDatasource/list`](domains/dataintegration-e5222237.md#op-23460be5af1d) | 数据源_4 | 数据源:分页查询 |
| POST | [`/api/v1/dfDiDatasource/save`](domains/dataintegration-e5222237.md#op-32de373886d5) | 数据源_6 | 数据源:保存 |
| POST | [`/api/v1/dfDiDatasource/testConnection`](domains/dataintegration-e5222237.md#op-65de0a747fc6) | 测试数据源联通性 | 测试数据源联通性:测试数据源联通性 |
| POST | [`/api/v1/dfDiSys/list`](domains/dataintegration-e5222237.md#op-de531c8322c0) | 系统函数 | 系统函数:系统函数列表 |
| POST | [`/api/v1/dfDiSys/listGroup`](domains/dataintegration-e5222237.md#op-ac1ddc264213) | 系统函数分组 | 系统函数分组:系统函数分组列表 |
| POST | [`/api/v1/jobGroup/delete/{ids}`](domains/dataintegration-e5222237.md#op-7b21e0957b8d) | 执行器 | 执行器:删除 |
| GET | [`/api/v1/jobGroup/get/{id}`](domains/dataintegration-e5222237.md#op-ae3e148f1942) | 执行器_1 | 执行器:获取单个信息 |
| POST | [`/api/v1/jobGroup/list`](domains/dataintegration-e5222237.md#op-b14124d67431) | 执行器_2 | 执行器:分页查询 |
| POST | [`/api/v1/jobGroup/save`](domains/dataintegration-e5222237.md#op-7a2dc389557f) | 执行器_3 | 执行器:保存 |

## DataKnowledge（2）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| GET | [`/api/v1/dkCommon/firmConfigs`](domains/dataknowledge-6adafd7c.md#op-b2b6a66b5a7e) | getFirmConfigsUsingGET | 查询厂商信息 |
| GET | [`/api/v1/dkCommon/sysConfigs`](domains/dataknowledge-6adafd7c.md#op-89f432cfd8c5) | getSysConfigsUsingGET | 查询业务系统信息 |

## QuestionAndAnswers（4）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/solution/importExcel`](domains/questionandanswers-32cfe054.md#op-064c169f6e23) | importExcelUsingPOST | 导入excel帮助知识内容 |
| POST | [`/api/v1/solution/pagedSolutions`](domains/questionandanswers-32cfe054.md#op-f8cb886d00c6) | pagedSolutionListUsingPOST | 帮助知识分页查询 |
| POST | [`/api/v1/solution/saveProblem`](domains/questionandanswers-32cfe054.md#op-cfaa4944f694) | saveUsingPOST | 保存或更新帮助知识 |
| POST | [`/api/v1/solution/searchSolution`](domains/questionandanswers-32cfe054.md#op-1e7d1b65cdae) | searchSolutionUsingPOST | 根据关键字查询帮助知识 |

## 数据库密码加解密工具（2）

| 方法 | 路径 | operationId | 摘要 |
|---|---|---|---|
| POST | [`/api/v1/tools/decrypt`](domains/tag-3b3b02d2.md#op-8bb76c53caa2) | RSA | RSA:解密 |
| POST | [`/api/v1/tools/encrypt`](domains/tag-3b3b02d2.md#op-55dddc7f975f) | RSA_1 | RSA:加密 |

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
