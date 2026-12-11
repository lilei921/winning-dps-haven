#!/usr/bin/env python3
"""根据保存的 OpenAPI 快照生成可检索文档，不访问服务。"""
import hashlib
import json
import re
from collections import defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parent
doc = json.loads((ROOT / 'openapi/openapi.json').read_text(encoding='utf-8'))
schemas = doc.get('components', {}).get('schemas', {})
methods = {'get', 'put', 'post', 'delete', 'options', 'head', 'patch', 'trace'}


def write(path, content):
    path = ROOT / path
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(content.rstrip() + '\n', encoding='utf-8')


def cell(value):
    if value is None:
        return '未声明'
    if isinstance(value, (dict, list)):
        value = json.dumps(value, ensure_ascii=False, separators=(',', ':'))
    return str(value).replace('|', '&#124;').replace('\n', '<br>')


def model_file(name):
    initial = name[:1].upper()
    return initial if initial.isascii() and initial.isalpha() else 'other'


def model_link(name, prefix='../'):
    return f'[{name}]({prefix}models/{model_file(name)}.md#schema-{name})'


def refs(value):
    found = set()
    def walk(node):
        if isinstance(node, dict):
            ref = node.get('$ref', '')
            if ref.startswith('#/components/schemas/'):
                found.add(ref.rsplit('/', 1)[-1])
            for item in node.values():
                walk(item)
        elif isinstance(node, list):
            for item in node:
                walk(item)
    walk(value)
    return sorted(found)


def jsonblock(obj):
    return '```json\n' + json.dumps(obj, ensure_ascii=False, indent=2) + '\n```\n'


def tag_file(tag):
    slug = re.sub(r'[^a-z0-9]+', '-', tag.lower()).strip('-') or 'tag'
    return slug[:55] + '-' + hashlib.sha1(tag.encode('utf-8')).hexdigest()[:8] + '.md'


ops = []
for path, path_item in doc['paths'].items():
    for method, op in path_item.items():
        if method not in methods:
            continue
        tags = op.get('tags') or ['未分类']
        ops.append({'path': path, 'method': method.upper(), 'op': op, 'tags': tags,
                    'path_params': path_item.get('parameters', [])})

groups = defaultdict(list)
for item in ops:
    # 多标签接口只生成一份正文，索引中的其他标签链接到同一正文。
    groups[item['tags'][0]].append(item)

for tag, items in sorted(groups.items()):
    out = [f'# {tag}', '', '> 自动整理自 OpenAPI 快照；未实测。缺失信息见 [使用约定](../conventions.md)。', '']
    for item in items:
        op, path, method = item['op'], item['path'], item['method']
        anchor = 'op-' + hashlib.sha1((method + ' ' + path).encode()).hexdigest()[:12]
        item['anchor'] = anchor
        out += [f'<a id="{anchor}"></a>', f'## {method} {path}', '',
                f'- operationId：`{op.get("operationId", "未声明")}`',
                f'- 摘要：{op.get("summary", "未声明")}',
                f'- 描述：{op.get("description", "未声明")}',
                f'- 标签：{cell(item["tags"])}',
                f'- 弃用：{cell(op.get("deprecated"))}',
                f'- 安全声明：{cell(op.get("security", doc.get("security")))}', '']
        params = item['path_params'] + op.get('parameters', [])
        out += ['### 参数', '']
        if params:
            out += ['| 名称 | 位置 | 必填 | 说明 | 完整定义 |', '|---|---|---|---|---|']
            for p in params:
                out.append(f'| {cell(p.get("name", p.get("$ref")))} | {cell(p.get("in"))} | {cell(p.get("required"))} | {cell(p.get("description"))} | `{cell(p)}` |')
            out.append('')
        else:
            out += ['OpenAPI 未声明参数。', '']
        for key, title in [('requestBody', '请求体'), ('responses', '响应')]:
            out += [f'### {title}', '']
            obj = op.get(key)
            if obj is None:
                out += ['OpenAPI 未声明。', '']
            else:
                linked = refs(obj)
                if linked:
                    out += ['引用模型：' + '、'.join(model_link(n) for n in linked), '']
                out += [jsonblock(obj), '']
        # 将完整 operation 保留在原始 JSON；这列出其他有意义的声明。
        extra = {k: v for k, v in op.items() if k not in {'tags', 'summary', 'description', 'operationId', 'parameters', 'requestBody', 'responses', 'deprecated', 'security'}}
        if extra:
            out += ['### 其他声明', '', jsonblock(extra), '']
    write('domains/' + tag_file(tag), '\n'.join(out))

model_groups = defaultdict(list)
for name in schemas:
    model_groups[model_file(name)].append(name)
for group, names in sorted(model_groups.items()):
    out = [f'# Schema 模型：{group}', '', '> 字段与约束来自 OpenAPI；未声明不等于运行时没有约束。', '']
    for name in sorted(names):
        schema = schemas[name]
        out += [f'<a id="schema-{name}"></a>', f'## {name}', '',
                f'说明：{schema.get("description", "未声明")}', '']
        props = schema.get('properties', {})
        if props:
            out += ['| 字段 | 类型及约束 | 必填 | 说明 |', '|---|---|---|---|']
            required = schema.get('required', [])
            for field, spec in props.items():
                links = refs(spec)
                detail = cell(spec)
                detail = f'`{detail}`'
                if links:
                    detail += '<br>模型：' + '、'.join(model_link(n) for n in links)
                flag = '是' if field in required else '未列为必填'
                out.append(f'| `{cell(field)}` | {detail} | {flag} | {cell(spec.get("description"))} |')
            out.append('')
        out += ['完整 Schema：', '', jsonblock(schema), '']
    write('models/' + group + '.md', '\n'.join(out))

index = ['# 接口索引', '', f'共 {len(ops)} 个 HTTP 操作、{len(doc["paths"])} 个路径；按 OpenAPI 标签列出。', '',
         '接口正文以 `HTTP 方法 + 路径` 为唯一定位，operationId 仅用于检索。', '']
by_tag = defaultdict(list)
for item in ops:
    for tag in item['tags']:
        by_tag[tag].append(item)
for tag, items in sorted(by_tag.items()):
    index += [f'## {tag}（{len(items)}）', '', '| 方法 | 路径 | operationId | 摘要 |', '|---|---|---|---|']
    for item in sorted(items, key=lambda x: (x['path'], x['method'])):
        target = f'domains/{tag_file(item["tags"][0])}#{item["anchor"]}'
        op = item['op']
        index.append(f'| {item["method"]} | [`{cell(item["path"])}`]({target}) | {cell(op.get("operationId"))} | {cell(op.get("summary"))} |')
    index.append('')
write('api-index.md', '\n'.join(index))
model_index = ['# 模型索引', '', f'共 {len(schemas)} 个 Schema；按名称检索。', '']
for group, names in sorted(model_groups.items()):
    model_index += [f'## {group}', ''] + [f'- {model_link(name, "")}' for name in sorted(names)] + ['']
write('model-index.md', '\n'.join(model_index))
print(f'已生成 {len(ops)} 个接口、{len(schemas)} 个模型、{len(groups)} 个标签文档')
