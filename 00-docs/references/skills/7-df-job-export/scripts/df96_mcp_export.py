"""通过 df-96 MCP 导出作业并把 Base64 XLSX 直接落盘（标准库实现）。

用法示例：
  python df96_mcp_export.py --org 490029647110144 --name "WiNEX-患者信息" --out out.xlsx
  python df96_mcp_export.py --org <orgId> --job-id 268835506336847873 --out out.xlsx
"""
import argparse
import base64
import json
import re
import sys
import urllib.request
import zipfile
from pathlib import Path
from xml.etree import ElementTree as ET

# 默认从仓库 .mcp.json 读取 df-96 配置；技能放在 skills/<name>/scripts/ 下，上溯 4 层到仓库根
DEFAULT_CONFIG = Path(__file__).resolve().parents[4] / '.mcp.json'


def load_config(path):
    """读取 MCP 连接信息，不在输出中暴露 token。"""
    cfg = json.loads(Path(path).read_text(encoding='utf-8'))['mcpServers']['df-96']
    headers = dict(cfg['headers'])
    headers.update({'Content-Type': 'application/json',
                    'Accept': 'application/json, text/event-stream'})
    return cfg['url'], headers


def post(url, headers, payload, session=None):
    """发送 JSON-RPC 请求，兼容 SSE 与普通 JSON 响应。"""
    h = dict(headers)
    if session:
        h['Mcp-Session-Id'] = session
    req = urllib.request.Request(url, data=json.dumps(payload).encode('utf-8'), headers=h)
    with urllib.request.urlopen(req, timeout=180) as resp:
        return resp.read().decode('utf-8', 'replace'), dict(resp.headers)


def parse_rpc(body):
    """从 SSE 的 data: 行或纯 JSON 中取出 JSON-RPC 消息。"""
    if body.lstrip().startswith('{'):
        return json.loads(body)
    for line in body.splitlines():
        if line.startswith('data:'):
            chunk = line[5:].strip()
            if chunk and chunk != '[DONE]':
                return json.loads(chunk)
    raise ValueError('无法解析 MCP 响应: ' + body[:300])


def tool_text(result):
    """提取工具返回文本；工具报错时直接抛出，避免静默成功。"""
    if result.get('isError'):
        raise RuntimeError(tool_text({'content': result.get('content', [])}))
    parts = [c.get('text', '') for c in result.get('content', []) if c.get('type') == 'text']
    return '\n'.join(parts)


def find_job(args, url, headers, session):
    """按名称或 ID 定位作业；同名多机构时必须给出 --org。"""
    if args.job_id:
        return {'id': str(args.job_id), 'orgId': args.org or ''}
    resp, _ = post(url, headers, {
        'jsonrpc': '2.0', 'id': 2, 'method': 'tools/call',
        'params': {'name': 'job_page', 'arguments': {
            'pageIndex': 1, 'pageSize': 50, 'searchKey': args.name,
        }},
    }, session)
    text = tool_text(parse_rpc(resp).get('result', {}))
    data = json.loads(text)
    jobs = [j for j in data.get('content', []) if j['jobName'] == args.name]
    if args.org:
        jobs = [j for j in jobs if str(j['orgId']) == str(args.org)]
    if not jobs:
        raise RuntimeError(f'未找到作业：{args.name}（org={args.org or "当前机构"}）')
    if len(jobs) > 1:
        candidates = ', '.join(f"{j['id']}@{j['orgId']}" for j in jobs)
        raise RuntimeError(f'同名作业存在于多个机构，请用 --org 或 --job-id 指定：{candidates}')
    return jobs[0]


def decode_export(text):
    """从 job_export 返回中取 Base64；优先读 contentBase64 字段。"""
    try:
        obj = json.loads(text)
        if isinstance(obj, dict) and obj.get('contentBase64'):
            return base64.b64decode(obj['contentBase64'])
    except (ValueError, TypeError):
        pass
    # 纯文本返回时取最长的 Base64 片段
    candidates = re.findall(r'[A-Za-z0-9+/=]{200,}', text.replace('\n', ''))
    if not candidates:
        raise RuntimeError('导出返回中没有 Base64 内容：' + text[:300])
    raw = max(candidates, key=len)
    return base64.b64decode(raw + '=' * (-len(raw) % 4))


def verify_xlsx(path):
    """打印 sheet 数与关键 sheet 行数，便于与原快照比对。"""
    with zipfile.ZipFile(path) as zf:
        ns = {'m': 'http://schemas.openxmlformats.org/spreadsheetml/2006/main'}
        root = ET.fromstring(zf.read('xl/workbook.xml'))
        sheets = [s.attrib['name'] for s in root.findall('.//m:sheet', ns)]
        print('校验：sheet 数 =', len(sheets))
        for name in ('任务表信息', '任务列信息', '任务映射信息'):
            if name in sheets:
                idx = sheets.index(name) + 1
                xml = zf.read(f'xl/worksheets/sheet{idx}.xml').decode('utf-8')
                print(f'  {name}: {xml.count("<row ")} 行（含表头）')


def main():
    ap = argparse.ArgumentParser(description='用 df-96 MCP 导出 DF 作业')
    ap.add_argument('--name', help='作业名称，精确匹配')
    ap.add_argument('--job-id', help='作业 ID，给出后跳过名称查找')
    ap.add_argument('--org', help='机构 ID；用于单次覆盖 Accept-system-org')
    ap.add_argument('--out', help='输出 XLSX 路径')
    ap.add_argument('--config', default=str(DEFAULT_CONFIG), help='.mcp.json 路径')
    ap.add_argument('--pass-org-id', action='store_true',
                    help='同时在 job_export 参数中传 orgId（仅 mcp-local profile 需要）')
    args = ap.parse_args()
    if not args.name and not args.job_id:
        ap.error('必须提供 --name 或 --job-id')

    url, headers = load_config(args.config)
    if args.org:
        headers['Accept-system-org'] = args.org

    # MCP 会话初始化
    init, hdrs = post(url, headers, {
        'jsonrpc': '2.0', 'id': 1, 'method': 'initialize',
        'params': {'protocolVersion': '2024-11-05', 'capabilities': {},
                   'clientInfo': {'name': 'df-job-export', 'version': '1'}},
    })
    parse_rpc(init)
    session = hdrs.get('Mcp-Session-Id')
    post(url, headers, {'jsonrpc': '2.0', 'method': 'notifications/initialized',
                        'params': {}}, session)

    job = find_job(args, url, headers, session)
    params = {'jobIds': [str(job['id'])]}
    if args.pass_org_id and args.org:
        params['orgId'] = args.org
    resp, _ = post(url, headers, {
        'jsonrpc': '2.0', 'id': 3, 'method': 'tools/call',
        'params': {'name': 'job_export', 'arguments': params},
    }, session)
    data = decode_export(tool_text(parse_rpc(resp).get('result', {})))

    out = Path(args.out) if args.out else Path(f"{args.name or job['id']}-df96.xlsx")
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_bytes(data)
    print(f"导出成功：id={job['id']} org={job.get('orgId') or args.org or '当前机构'} "
          f"文件={out} 大小={len(data)} 字节")
    verify_xlsx(out)


if __name__ == '__main__':
    try:
        main()
    except Exception as exc:  # 只输出错误摘要，不输出响应体中的敏感信息
        print('导出失败:', exc, file=sys.stderr)
        sys.exit(1)
