import json
import re
import urllib.parse
import urllib.request
from pathlib import Path


BASE_URL = "http://172.17.1.80:8888/webui-datafactory/"
OUT = Path("runs/df_theme_category_sync_20260706/frontend")


def fetch(url: str) -> str:
    with urllib.request.urlopen(url, timeout=30) as response:
        return response.read().decode("utf-8", errors="replace")


def main() -> int:
    OUT.mkdir(parents=True, exist_ok=True)
    index = fetch(BASE_URL)
    (OUT / "index.html").write_text(index, encoding="utf-8")
    scripts = re.findall(r'<script[^>]+src="([^"]+\.js[^"]*)"', index)
    css = re.findall(r'<link[^>]+href="([^"]+\.css[^"]*)"', index)
    assets = scripts + css
    downloaded = []
    endpoint_hits = []
    for asset in assets:
        url = urllib.parse.urljoin(BASE_URL, asset)
        text = fetch(url)
        name = re.sub(r"[^A-Za-z0-9_.-]+", "_", asset.strip("/"))[-180:]
        path = OUT / name
        path.write_text(text, encoding="utf-8")
        downloaded.append({"url": url, "file": str(path), "chars": len(text)})
        if "dfDiJobGroup" in text or "JobGroup" in text or "groupTheme" in text:
            hits = sorted(set(re.findall(r'["\']([^"\']*(?:dfDiJobGroup|GroupTheme|groupTheme)[^"\']*)["\']', text)))
            endpoint_hits.append({"url": url, "file": str(path), "hits": hits[:200]})
    (OUT / "downloaded.json").write_text(json.dumps(downloaded, ensure_ascii=False, indent=2), encoding="utf-8")
    (OUT / "endpoint_hits.json").write_text(json.dumps(endpoint_hits, ensure_ascii=False, indent=2), encoding="utf-8")
    print(json.dumps({"assetCount": len(assets), "hitFiles": len(endpoint_hits), "out": str(OUT / "endpoint_hits.json")}, ensure_ascii=False, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
