# 现场实施上下文（Site Context）

现场目录按实际医院或获准现场标识聚合：

```text
<site-id>/
├── systems.md     # 现场业务系统清单
├── prod.yaml      # 生产环境及数据源、MCP、资源绑定
└── uat.yaml       # 测试环境及数据源、MCP、资源绑定（按需）
```

以上仅为逻辑示意，真实目录在获准私有环境维护；不为假设现场建目录。通用环境仍归 ../env/。

## Site System Inventory

使用 [systems.template.md](systems.template.md)；已有可靠清单可直接引用。维护实际系统、厂商、产品、版本、实例、范围、数据提供方式及核实依据，使用 [医院系统字典](../../03-sources/医院系统字典.md) 的正式系统代码。数据提供方式可描述原始业务库、第三方中间库或接口等，不重复维护实际数据源 ID 和连接参数。完整契约、维护责任和选型使用见 [现场与环境上下文](../README.md)中的清单契约。

现场准备是显式资产检索、部署应用及现场回流的前置工作，由实施验证角色组织，可由获准 Agent 完成调查及整理。按本次建设、部署或回流范围核实必要系统、厂商、版本、实例、供数方式和依据；不要求全院无关系统全部调查。已有有效清单直接引用，缺失项或现场变化按实际影响补充，未知不等同未建设或兼容。正式检索前检查清单是否足以支持候选判断；缺失可先做获准初步探索，不得将不确定候选标为最终适用。具体就绪及选型规则见 [06 实施可信业务交付](../../00-docs/design/06-implementation-delivery.md)。

## Environment Profile

现场专属 Profile 与清单就近组织，沿用 mcpServers、dataSources、resources 三层职责。以下是非运行的引用示意，所有名称虚构；inventory_ref、instance_id、connection_ref 等关联字段为候选表达，须核实实际工具契约后使用，不强制新增 Schema 或假定 Runtime 支持。

```yaml
id: site-a-prod
type: prod
inventory_ref: ./systems.md

mcpServers: {} # 由实际获准原生配置提供

dataSources:
  winex:
    connection_ref: winex-prod
  medical-records:
    connection_ref: mr-prod
  upload:
    connection_ref: upload-prod
  hdw:
    connection_ref: hdw-prod

resources:
  his:
    system: HIS
    instance_id: his-main
    datasource_ref: winex
  emr:
    system: EMR
    instance_id: emr-main
    datasource_ref: winex
  medical-records:
    system: MR
    instance_id: mr-main
    datasource_ref: medical-records
  lis:
    system: LIS
    instance_id: lis-main
    datasource_ref: upload
  hdw:
    datasource_ref: hdw
```

示意 HIS、EMR 共用一份数据源，病案独立供数，LIS 经中间库供数。若一个实例对应多个数据源，按实际已支持的资源表达或多个逻辑资源映射，不规定未经验证的数组字段。Profile 引用清单及实例，清单不重复资源绑定；不同环境只在部署事实及适用范围相同的情况下共享清单。实际配置、认证及权限由原生工具或授权机制落实。

Source Model 不足时，从适用 Profile 定位获准 Data Source，执行 [现场与环境上下文](../README.md)所列 Source Discovery 专业规则，可复用源模型与语义归 03-sources，不把知识和实际连接混存。每次现场相关任务引用适用清单版本及必要目标/执行环境；系统变化后按实际影响核实受影响资产。环境绑定见 [10-config](../README.md#任务环境绑定)，不在清单重复维护执行配置。

公共仓库仅维护非敏感模板及示意，不提交真实现场清单、医院可识别信息、网络地址、凭据、敏感证据或患者数据。不建立现场资产数据库、统一 Schema 或配置代理。
