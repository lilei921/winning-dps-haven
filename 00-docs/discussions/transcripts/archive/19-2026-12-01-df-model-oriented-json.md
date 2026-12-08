# 19 · DF 作业模型化 JSON 存储 · 讨论记录

## 用户

08-knowledge\df\models\df-tables.md 这个是df作业 的模型，
05-etl\hdw\winex\WiNEX-患者信息\WiNEX-患者信息.json 这个作业json 和模型存在对应关系，
  我在想 json文件的内容是不是可以 简化存储，第二，目前我看的json格式有些也不对，比如说 long 类型，但是json 存储的是 0.0

## 助手（结论摘要，完整分析见本次聊天）

建议直接复用 DF 关系表模型，整数与 bigint 按类型规范化，省略 columns 和空表，原始 Excel 保留。先无损转换 WiNEX 样例，默认值、环境、运行状态和全局变量后续按实际导入语义评估，不引入自定义 DSL。

## 用户

我觉得可以，我看了导入的功能，也就是从作业 id 出发，把所有相关的表都单独一个sheet 页，然后行列格式保存。
