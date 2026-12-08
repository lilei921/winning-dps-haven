# public.value_set 术语字典知识库

本知识库来自现场 PostgreSQL 表 `public.value_set`，用于指标校验、FLAG 口径修复、源系统编码翻译和字典对照确认。

## 文件

- `metadata.json`：抽取来源、行数、字段和索引清单。
- `value_set.schema.json`：数据库字段结构。
- `value_set.rows.jsonl`：逐行完整记录。
- `value_set.by_<字段>.json`：按常用字段建立的倒排索引。
- `value_set.value_id_to_desc.json`：当表中存在 `value_id` 和 `value_desc` 时，按 `value_id` 快速查描述。

## 使用规则

1. 校验 SQL 或修复脚本中遇到编码字段时，优先使用本知识库解释 `value_id -> value_desc`。
2. 如果同一个 `value_id` 对应多条记录，必须结合其他字段限定业务域、字典类型或来源，不得只按 `value_id` 单字段武断解释。
3. 本知识库反映生成时间点的现场字典状态；现场字典变更后需要重新抽取。
4. 交付校验结果时，“依赖的数据字典”可以引用本知识库中的字段和记录作为证据。
