# 表、字段、基础元数据

已实测网关路径前缀：`/dataintegration/api/v1/`。下表 Path 为此前缀下的相对路径，调用时拼成完整 Path。

basic 与 task 是不同控制器；以下 Path 已包含控制器名称。查询所需数据源、Schema、表名、系统与编码体系取自实际环境。

| Method | Path | effect | 请求（已观察的组合） | 响应与已知边界 | 来源记录 |
|---|---|---|---|---|---|
| POST | basic/getTables | read | Body datasourceId、schemaName；tableName 对照曾提供 | data 表/视图数组；tableName 实测未筛选，表对象 id 跨次曾变化 | get-tables |
| POST | basic/getColumns | read | Body datasourceId、schemaName、tableName | data 列数组，含 columnName、columnType、columnPrecision、columnScale、isPrimarykey、notNull、position 等 | get-columns |
| POST | basic/getEtlParameters | read | Body orgId、jobId、taskId、paramScope=TASK | data 数组，样本为空，其他作用域未验证 | get-etl-parameters |
| POST | task/queryOrg | read | Query orgId，无 Body；dbId 本次未传 | data 组织数组，含 id、codeSystemId、name、shortName | query-org |
| POST | task/queryValueMappingMeta | read | Query dbId、currentOrgId，无 Body | data 映射列名数组 | query-value-mapping-meta |
| POST | task/queryPlat | read | Query dbId、currentOrgId，无 Body | data 系统数组，含 sysId、name、code | query-plat |
| POST | task/queryPlatDomain | read | Query dbId、sysId、currentOrgId，无 Body | data 系统域数组，含 domainId、domainName、codeSystemId 等 | query-plat-domain |
| POST | task/queryDomainList | read | Query dbId、thirdSysId、codeSystemId、currentOrgId，无 Body | data 空数组样本，映射存在性未核实；可选 platSysId 未测试 | query-domain-list |
| POST | task/queryBaseDataSystemNames | read | Query orgId，无 Body | 样本内部错误，下游地址缺 URL scheme，根因未确认 | query-base-data-system-names |
| POST | task/queryBaseDataFirmNames | read | Query orgId，无 Body | 样本内部错误，下游地址缺 URL scheme，根因未确认 | query-base-data-firm-names |

## 产品、主题及系统字典（仅契约）

以下操作在内置集成 OpenAPI 3.2.1 的 /api/v1/basic 下声明；未逐项实测网关路径、请求最小字段及业务返回值。按实际环境确认，不直接将上述已实测前缀视为新操作已验证。

| Method | Path（契约） | 请求模型 | 响应模型 |
|---|---|---|---|
| POST | /api/v1/basic/getEtlProducts | Body EtlProduct | WinMvcResponseListEtlProduct |
| POST | /api/v1/basic/getEtlProductById | Query id（int64，必需） | WinMvcResponseEtlProduct |
| POST | /api/v1/basic/getTopicTree | Body object（additionalProperties string，必需） | WinMvcResponseListEtlTopicTreeVo |
| POST | /api/v1/basic/selectSysDictDatas | Body SysDictData（必需） | WinMvcResponseListSysDictData |

这些是候选发现接口，不代表所有筛选条件、读取副作用或字典字段绑定已验证。来源系统、厂商两个 queryBaseData 接口的失败样本不能证明其与 Job.sourceSysId/firmId 的实际对应。按目标版本核实。

值映射查询关联：queryPlat.data[].sysId → queryPlatDomain；queryPlatDomain.data[].codeSystemId 与平台系统 ID → queryDomainList 的 codeSystemId、thirdSysId。以真实业务配置核实组合，不将空数组解释为不存在映射。

来源记录对应 [README](README.md) 中的实测证据目录；字段定义按目标版本核对内置契约。除明确说明外，不将样本视为最小必填集合或跨版本保证。
