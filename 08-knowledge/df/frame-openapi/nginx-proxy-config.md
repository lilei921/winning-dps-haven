# Frame Nginx 代理配置与后端接口清单

> 梳理日期：2026-12-12<br>
> 涉及仓库：`winning-dps-df-frame-web`、`winning-dps-df-frame`
> 代理前缀：`/portalService`、`/userService`

## 1. 清单范围与统计

本文以 `frame-web/src/api` 当前实际调用为清单范围，并与 `frame-rest` 当前 Java 路由注解核对。重复定义、注释掉的 URL 不计入，路径变量统一为 `{id}` 形式。

| 前端代理前缀 | 当前实际调用接口数 | 主要业务 |
| --- | ---: | --- |
| `/portalService` | 47 | 登录、机构、角色、字典、参数、日志、知识库、多语言、数据源 |
| `/userService` | 27 | 用户、部门、菜单、应用、角色菜单授权、帮助中心 |
| **合计** | **74** | — |

**重要说明：这两个前缀都代理到同一个 `frame` 后端服务（51980），Nginx 没有按业务接口设置访问白名单。** 下文分组表示前端当前的使用方式，不代表其他后端接口无法通过这两个前缀访问，也不构成安全隔离。

## 2. Nginx 代理配置

`winning-dps-df-frame-web/187.conf` 中指向 `frame` 的配置为：

```nginx
location ^~/userService/ {
    proxy_pass http://172.16.0.187:51980/;
}

location ^~/portalService/ {
    proxy_pass http://172.16.0.187:51980/api/v1/;
}
```

前端变量定义位于 `winning-dps-df-frame-web/static/config.js`：

```js
portalService: '/portalService',
userService: '/userService',
```

### 2.1 `/portalService` 转换规则

代理目标自带 `/api/v1/`，前端 URL **不再拼接** `/api/v1`：

```text
/portalService/{后端相对路径}
→ http://172.16.0.187:51980/api/v1/{后端相对路径}
```

示例：

```text
/portalService/sysDictData/list
→ /api/v1/sysDictData/list
```

### 2.2 `/userService` 转换规则

代理目标只有 `/`，只移除 `/userService` 前缀，因此前端 URL **必须显式拼接** `/api/v1`：

```text
/userService/api/v1/{后端相对路径}
→ http://172.16.0.187:51980/api/v1/{后端相对路径}
```

示例：

```text
/userService/api/v1/sysUser/list
→ /api/v1/sysUser/list
```

### 2.3 配置环境注意事项

`187.conf` 的其他配置段还存在将 `/portalService/` 指向 `172.17.1.205:8500/` 的配置。本文只梳理上节所列、指向 `51980` 的 `frame` 代理；部署排查时应先确认请求命中了哪个 `server`/`location`，不能仅按前缀判断目标服务。

## 3. `/portalService` 后端接口清单（47 个）

下表“后端接口”均为 Nginx 转发后的实际路径。对应前端路径为：`/portalService` + 后端路径去掉开头的 `/api/v1`。

### 3.1 登录、验证码与个人中心

| 方法 | 后端接口 | 说明 |
| --- | --- | --- |
| POST | `/api/v1/portal/login/getHospitalInfo` | 获取登录用户所属院区 |
| POST | `/api/v1/portal/login/getUserInfo` | 获取登录用户信息 |
| POST | `/api/v1/portal/login/userLogin` | 用户登录；由 `JwtLoginFilter` 处理 |
| POST | `/api/v1/captchaImage` | 获取验证码 |
| POST | `/api/v1/portal/index/updateUser` | 修改当前用户资料 |
| POST | `/api/v1/sysUser/updatePwd` | 修改当前用户密码 |
| POST | `/api/v1/auth/logout` | 退出登录 |

### 3.2 机构管理

| 方法 | 后端接口 | 说明 |
| --- | --- | --- |
| POST | `/api/v1/sysOrg/list` | 机构分页列表 |
| POST | `/api/v1/sysOrg/treeList` | 机构树列表 |
| POST | `/api/v1/sysOrg/getSysOrg` | 获取当前机构及子机构 |
| POST | `/api/v1/sysOrg/save` | 新增或修改机构 |
| POST | `/api/v1/sysOrg/delete/{id}` | 删除机构 |
| GET | `/api/v1/sysOrg/get/{id}` | 获取机构详情 |
| GET | `/api/v1/sysOrg/tree/{id}` | 获取指定机构树 |

### 3.3 系统参数与字典

| 方法 | 后端接口 | 说明 |
| --- | --- | --- |
| POST | `/api/v1/sysConfig/list` | 系统参数分页列表 |
| POST | `/api/v1/sysConfig/save` | 新增或修改系统参数 |
| POST | `/api/v1/sysConfig/delete/{id}` | 删除系统参数 |
| GET | `/api/v1/sysConfig/getByKey/{configKey}` | 按配置键查询参数 |
| POST | `/api/v1/sysDictData/list` | 字典数据分页列表 |
| POST | `/api/v1/sysDictData/save` | 新增或修改字典数据 |
| POST | `/api/v1/sysDictData/delete/{id}` | 删除字典数据 |

### 3.4 角色与用户授权

| 方法 | 后端接口 | 说明 |
| --- | --- | --- |
| POST | `/api/v1/sysRoleDept/list` | 查询角色部门关系 |
| POST | `/api/v1/sysRole/save` | 新增或修改角色 |
| POST | `/api/v1/sysRole/delete/{id}` | 删除角色 |
| POST | `/api/v1/sysUser/list/byrole` | 查询角色下的用户 |
| POST | `/api/v1/sysUserRole/delete/{roleId}/{userIds}` | 移除角色下的用户 |
| POST | `/api/v1/sysUserRole/savebatch` | 批量保存用户角色关系 |

### 3.5 日志

| 方法 | 后端接口 | 说明 |
| --- | --- | --- |
| POST | `/api/v1/sysOperLog/list/{appName}` | 按应用查询操作日志 |
| POST | `/api/v1/sysOperLog/delete/{id}` | 删除操作日志 |
| POST | `/api/v1/sysLogininfor/list` | 登录日志列表 |
| POST | `/api/v1/sysLogininfor/delete/{id}` | 删除登录日志 |

### 3.6 异常知识库与多语言

| 方法 | 后端接口 | 说明 |
| --- | --- | --- |
| POST | `/api/v1/solution/pagedSolutions` | 异常知识分页查询 |
| POST | `/api/v1/solution/saveProblem` | 保存异常知识 |
| POST | `/api/v1/sysLang/pageList` | 多语言分页列表 |
| POST | `/api/v1/sysLang/delete/{ids}` | 删除多语言记录 |
| GET | `/api/v1/sysLang/get/{id}` | 获取多语言详情 |
| POST | `/api/v1/sysLang/save` | 新增或修改多语言记录 |
| POST | `/api/v1/sysLang/batchSave` | 批量保存多语言记录 |

### 3.7 数据源、系统函数与元数据

| 方法 | 后端接口 | 说明 |
| --- | --- | --- |
| POST | `/api/v1/dfDiDatasource/list` | 数据源列表 |
| POST | `/api/v1/dfDiDatasource/save` | 新增或修改数据源 |
| POST | `/api/v1/dfDiDatasource/delete/{ids}` | 删除数据源 |
| POST | `/api/v1/dfDiDatasource/testConnection` | 测试数据源连接 |
| POST | `/api/v1/dfDiSys/listGroup` | 分组查询系统函数 |
| POST | `/api/v1/MetaData/realtime/job` | 提交实时元数据采集作业 |
| GET | `/api/v1/MetaData/realtime/refreshDataSourceMeta` | 刷新数据源元数据 |
| GET | `/api/v1/dkCommon/firmConfigs` | 获取厂商配置 |
| GET | `/api/v1/dkCommon/sysConfigs` | 获取系统配置 |

## 4. `/userService` 后端接口清单（27 个）

下表同时给出浏览器请求路径和 Nginx 转发后的后端路径。

### 4.1 登录菜单

| 方法 | 前端请求路径 | 后端接口 |
| --- | --- | --- |
| GET | `/userService/api/v1/sysMenu/app/menu/{userId}` | `/api/v1/sysMenu/app/menu/{userId}` |
| POST | `/userService/api/v1/portal/login/jcpt/menus` | `/api/v1/portal/login/jcpt/menus` |

### 4.2 用户与部门

| 方法 | 前端请求路径 | 后端接口 |
| --- | --- | --- |
| POST | `/userService/api/v1/sysUser/list` | `/api/v1/sysUser/list` |
| GET | `/userService/api/v1/sysUser/get/{userId}` | `/api/v1/sysUser/get/{userId}` |
| POST | `/userService/api/v1/sysUser/save` | `/api/v1/sysUser/save` |
| POST | `/userService/api/v1/sysUser/delete/{userId}` | `/api/v1/sysUser/delete/{userId}` |
| POST | `/userService/api/v1/sysDept/treeselect` | `/api/v1/sysDept/treeselect` |
| GET | `/userService/api/v1/sysDept/get/{id}` | `/api/v1/sysDept/get/{id}` |
| POST | `/userService/api/v1/sysRoleDept/isPermitOperate/{roleId}` | `/api/v1/sysRoleDept/isPermitOperate/{roleId}` |

### 4.3 应用、菜单与角色菜单授权

| 方法 | 前端请求路径 | 后端接口 |
| --- | --- | --- |
| POST | `/userService/api/v1/sysApp/list` | `/api/v1/sysApp/list` |
| GET | `/userService/api/v1/sysApp/get/{id}` | `/api/v1/sysApp/get/{id}` |
| POST | `/userService/api/v1/sysApp/delete/{id}` | `/api/v1/sysApp/delete/{id}` |
| POST | `/userService/api/v1/sysApp/save` | `/api/v1/sysApp/save` |
| POST | `/userService/api/v1/sysMenu/list` | `/api/v1/sysMenu/list` |
| GET | `/userService/api/v1/sysMenu/get/{id}` | `/api/v1/sysMenu/get/{id}` |
| POST | `/userService/api/v1/sysMenu/delete/{id}` | `/api/v1/sysMenu/delete/{id}` |
| POST | `/userService/api/v1/sysMenu/list/{appId}` | `/api/v1/sysMenu/list/{appId}` |
| POST | `/userService/api/v1/sysMenu/batchUpdateByAppId/{appId}` | `/api/v1/sysMenu/batchUpdateByAppId/{appId}` |
| POST | `/userService/api/v1/sysMenu/list/all` | `/api/v1/sysMenu/list/all` |
| POST | `/userService/api/v1/sysRoleMenu/list/app/menus/{roleId}` | `/api/v1/sysRoleMenu/list/app/menus/{roleId}` |
| POST | `/userService/api/v1/sysRoleMenu/save/{roleId}` | `/api/v1/sysRoleMenu/save/{roleId}` |

### 4.4 帮助中心

| 方法 | 前端请求路径 | 后端接口 |
| --- | --- | --- |
| POST | `/userService/api/v1/sysHelpCategory/tree` | `/api/v1/sysHelpCategory/tree` |
| POST | `/userService/api/v1/sysHelpCategory/save` | `/api/v1/sysHelpCategory/save` |
| POST | `/userService/api/v1/sysHelpCategory/delete/{id}` | `/api/v1/sysHelpCategory/delete/{id}` |
| POST | `/userService/api/v1/sysHelpDetail/detail/{categoryId}` | `/api/v1/sysHelpDetail/detail/{categoryId}` |
| POST | `/userService/api/v1/sysHelpDetail/detailByName/{categoryName}` | `/api/v1/sysHelpDetail/detailByName/{categoryName}` |
| POST | `/userService/api/v1/sysHelpDetail/save` | `/api/v1/sysHelpDetail/save` |

## 5. 前端 API 文件归属

| 前端文件 | 使用前缀 | 说明 |
| --- | --- | --- |
| `src/api/appService/index.js` | 两者均有 | 登录、机构、角色、字典、参数、日志等；目录名不代表唯一前缀 |
| `src/api/appService/dataSource.js` | `/portalService` | 数据源、系统函数、元数据及公共配置 |
| `src/api/userservice/index.js` | 两者均有 | 与 `appService/index.js` 存在重复接口定义，清单已去重 |
| `src/api/systemservice/index.js` | `/userService` | 用户、部门、菜单及角色操作权限 |
| `src/api/apps/index.js` | `/userService` | 应用、应用菜单、角色菜单授权 |
| `src/api/helpCenter/index.js` | `/userService` | 帮助分类与帮助详情 |

## 6. 后端源码索引

后端入口统一位于：

```text
winning-dps-df-frame/winning-dps-df-frame-rest/src/main/java/com/winning/dps/df/frame/rest/
```

主要文件：

- `sys/`：机构、用户、角色、部门、菜单、应用、字典、参数、日志、知识库、多语言、帮助中心、验证码。
- `uniauth/`：门户登录、个人中心、门户公共接口。
- `auth/LoginEndPointImpl.java`：退出登录等认证接口。
- `datatransfer/`：数据源、系统函数、实时元数据。
- `dataknowledge/DkCommonEndPointImpl.java`：厂商和系统公共配置。
- `winning-dps-df-frame-service/.../security/JwtLoginFilter`：`/api/v1/portal/login/userLogin` 登录过滤器。

## 7. 维护注意事项

1. 修改代理目标或路径重写规则时，同步更新第 2 节。
2. `/portalService` 前端 URL 不要重复添加 `/api/v1`，否则会产生 `/api/v1/api/v1/...`。
3. `/userService` 前端 URL 必须保留 `/api/v1`，否则转发后的路径缺少后端根前缀。
4. 新增或删除前端 API 调用时，同步更新接口数量和第 3、4 节清单。
5. 本文是当前前端实际调用清单，不应作为完整后端 OpenAPI 或 Nginx 安全白名单使用。
