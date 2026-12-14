#!/usr/bin/env python3
"""根据本地 Swagger 2.0 快照生成接口及模型文档。"""
import hashlib
import json
import re
from collections import defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parent
doc = json.loads((ROOT / 'openapi/swagger.json').read_text(encoding='utf-8'))
models = doc.get('definitions', {})
methods = {'get', 'put', 'post', 'delete', 'options', 'head', 'patch', 'trace'}


def write(path, content):
    target = ROOT / path
    target.parent.mkdir(parents=True, exist_ok=True)
    target.write_text(content.rstrip() + '\n', encoding='utf-8')


def cell(value):
    if value is None:
        return '未声明'
    if isinstance(value, (dict, list)):
        value = json.dumps(value, ensure_ascii=False, separators=(',', ':'))
    return str(value).replace('|', '&#124;').replace('\n', '<br>')


def digest(value):
    return hashlib.sha1(value.encode('utf-8')).hexdigest()[:12]


def group(name):
    first = name[:1].upper()
    return first if first.isascii() and first.isalpha() else 'other'


def model_link(name, prefix='../'):
    return f'[{name}]({prefix}models/{group(name)}.md#schema-{digest(name)})'


def refs(value):
    found = set()
    def walk(node):
        if isinstance(node, dict):
            ref = node.get('$ref', '')
            if ref.startswith('#/definitions/'):
                found.add(ref[len('#/definitions/'):].replace('~1', '/').replace('~0', '~'))
            for item in node.values():
                walk(item)
        elif isinstance(node, list):
            for item in node:
                walk(item)
    walk(value)
    return sorted(found)


def block(value):
    return '```json\n' + json.dumps(value, ensure_ascii=False, indent=2) + '\n```'


def tag_file(tag):
    slug = re.sub(r'[^a-z0-9]+', '-', tag.lower()).strip('-') or 'tag'
    return f'{slug[:55]}-{digest(tag)[:8]}.md'


ops = []
for path, path_item in doc['paths'].items():
    for method, op in path_item.items():
        if method not in methods:
            continue
        tags = op.get('tags') or ['未分类']
        ops.append({'path': path, 'method': method.upper(), 'op': op, 'tags': tags,
                    'path_params': path_item.get('parameters', []),
                    'anchor': 'op-' + digest(method.upper() + ' ' + path)})

groups = defaultdict(list)
by_tag = defaultdict(list)
for item in ops:
    groups[item['tags'][0]].append(item)
    for tag in item['tags']:
        by_tag[tag].append(item)

for tag, items in sorted(groups.items()):
    out = [f'# {tag}', '', '> 根据 Swagger 2.0 快照整理，未逐项实测；详见 [使用约定](../conventions.md)。', '']
    for item in items:
        op = item['op']
        out += [f'<a id="{item["anchor"]}"></a>', f'## {item["method"]} {item["path"]}', '',
                f'- operationId：`{cell(op.get("operationId"))}`', f'- 摘要：{cell(op.get("summary"))}',
                f'- 描述：{cell(op.get("description"))}', f'- 标签：{cell(item["tags"])}',
                f'- 弃用：{cell(op.get("deprecated"))}',
                f'- consumes：{cell(op.get("consumes", doc.get("consumes")))}',
                f'- produces：{cell(op.get("produces", doc.get("produces")))}',
                f'- 安全声明：{cell(op.get("security", doc.get("security")))}', '', '### 参数', '']
        params = item['path_params'] + op.get('parameters', [])
        if params:
            out += ['| 名称 | 位置 | 必填 | 说明 | 完整定义 |', '|---|---|---|---|---|']
            for p in params:
                out.append(f'| {cell(p.get("name", p.get("$ref")))} | {cell(p.get("in"))} | {cell(p.get("required"))} | {cell(p.get("description"))} | `{cell(p)}` |')
            out.append('')
        else:
            out += ['Swagger 未声明参数。', '']
        for title, value in [('参数引用模型', params), ('响应', op.get('responses'))]:
            out += [f'### {title}', '']
            linked = refs(value)
            if linked:
                out += ['引用模型：' + '、'.join(model_link(n) if n in models else f'`{n}`（未定义）' for n in linked), '']
            if title == '响应':
                out += [block(value) if value is not None else 'Swagger 未声明。', '']
            elif not linked:
                out += ['无模型引用。', '']
        out += ['### 完整操作定义', '', block(op), '']
    write('domains/' + tag_file(tag), '\n'.join(out))

model_groups = defaultdict(list)
for name in models:
    model_groups[group(name)].append(name)
for key, names in sorted(model_groups.items()):
    out = [f'# Schema 模型：{key}', '', '> 内容来自 Swagger definitions；未声明不等于运行时没有约束。', '']
    for name in sorted(names):
        schema = models[name]
        out += [f'<a id="schema-{digest(name)}"></a>', f'## {name}', '', f'说明：{cell(schema.get("description"))}', '']
        props = schema.get('properties', {})
        if props:
            out += ['| 字段 | 类型及约束 | 必填 | 说明 |', '|---|---|---|---|']
            for field, spec in props.items():
                links = refs(spec)
                detail = f'`{cell(spec)}`'
                if links:
                    detail += '<br>模型：' + '、'.join(model_link(n) if n in models else f'`{n}`（未定义）' for n in links)
                flag = '是' if field in schema.get('required', []) else '未列为必填'
                out.append(f'| `{cell(field)}` | {detail} | {flag} | {cell(spec.get("description"))} |')
            out.append('')
        out += ['完整 Schema：', '', block(schema), '']
    write('models/' + key + '.md', '\n'.join(out))

index = ['# 接口索引', '', f'共 {len(ops)} 个 HTTP 操作、{len(doc["paths"])} 个路径；按 Swagger 标签列出。', '',
         '以 `HTTP 方法 + 路径` 定位接口；operationId 用于检索。', '']
for tag, items in sorted(by_tag.items()):
    index += [f'## {tag}（{len(items)}）', '', '| 方法 | 路径 | operationId | 摘要 |', '|---|---|---|---|']
    for item in sorted(items, key=lambda x: (x['path'], x['method'])):
        target = f'domains/{tag_file(item["tags"][0])}#{item["anchor"]}'
        op = item['op']
        index.append(f'| {item["method"]} | [`{cell(item["path"])}`]({target}) | {cell(op.get("operationId"))} | {cell(op.get("summary"))} |')
    index.append('')
write('api-index.md', '\n'.join(index))
index = ['# 模型索引', '', f'共 {len(models)} 个 Schema。', '']
for key, names in sorted(model_groups.items()):
    index += [f'## {key}', ''] + [f'- {model_link(name, "")}' for name in sorted(names)] + ['']
write('model-index.md', '\n'.join(index))
print(f'已生成 {len(ops)} 个接口、{len(models)} 个模型、{len(groups)} 个标签文档')
