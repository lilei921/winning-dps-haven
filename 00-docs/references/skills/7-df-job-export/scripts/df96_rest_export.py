"""df-96 MCP 包装层异常时的回退：直接调用 DF 前端 exportJobs REST 接口。

用法示例：
  python df96_rest_export.py --org 490029647110144 --name "WiNEX-患者信息" --out out.xlsx
"""
import argparse
import json
import sys
import urllib.request
from pathlib import Path

from df96_mcp_export import DEFAULT_CONFIG, verify_xlsx


def post(base, headers, path, payload):
    """调用 DF REST 接口，返回原始响应字节。"""
    req = urllib.request.Request(base + path, data=json.dumps(payload).encode('utf-8'),
                                 headers=headers)
    with urllib.request.urlopen(req, timeout=180) as resp:
        return resp.read()


def main():
    ap = argparse.ArgumentParser(description='通过 DF REST 接口导出作业（MCP 回退路径）')
    ap.add_argument('--name', help='作业名称，精确匹配')
    ap.add_argument('--job-id', help='作业 ID，给出后跳过名称查找')
    ap.add_argument('--org', help='机构 ID；用于单次覆盖 Accept-system-org')
    ap.add_argument('--out', help='输出 XLSX 路径')
    ap.add_argument('--config', default=str(DEFAULT_CONFIG), help='.mcp.json 路径')
    args = ap.parse_args()
    if not args.name and not args.job_id:
        ap.error('必须提供 --name 或 --job-id')

    cfg = json.loads(Path(args.config).read_text(encoding='utf-8'))['mcpServers']['df-96']
    base = cfg['url'].rsplit('/mcp', 1)[0]
    headers = dict(cfg['headers'])
    headers['Content-Type'] = 'application/json'
    if args.org:
        headers['Accept-system-org'] = args.org

    # pageEtlJob 返回 {success, data:[作业对象]}，导出接口要求传完整作业对象数组
    raw = post(base, headers, '/api/v1/job/pageEtlJob',
               {'pageIndex': 1, 'pageSize': 50, 'searchKey': args.name or ''})
    page = json.loads(raw.decode('utf-8'))
    if not page.get('success'):
        raise RuntimeError('pageEtlJob 调用失败: ' + str(page.get('errorDetail')))
    jobs = page['data']
    if args.job_id:
        jobs = [j for j in jobs if str(j['id']) == str(args.job_id)]
    else:
        jobs = [j for j in jobs if j['jobName'] == args.name]
    if args.org:
        jobs = [j for j in jobs if str(j['orgId']) == str(args.org)]
    if not jobs:
        raise RuntimeError(f'未找到作业：{args.name or args.job_id}（org={args.org or "当前机构"}）')
    if len(jobs) > 1:
        raise RuntimeError('匹配到多个作业，请用 --org / --job-id 缩小范围: '
                           + ', '.join(f"{j['id']}@{j['orgId']}" for j in jobs))

    data = post(base, headers, '/api/v1/job/exportJobs', jobs[:1])
    if data[:1] == b'{':
        raise RuntimeError('导出接口返回错误: ' + data[:300].decode('utf-8', 'replace'))
    out = Path(args.out) if args.out else Path(f"{args.name or args.job_id}-df96.xlsx")
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_bytes(data)
    print(f"导出成功：id={jobs[0]['id']} org={jobs[0]['orgId']} "
          f"文件={out} 大小={len(data)} 字节")
    verify_xlsx(out)


if __name__ == '__main__':
    try:
        main()
    except Exception as exc:
        print('REST 导出失败:', exc, file=sys.stderr)
        sys.exit(1)
