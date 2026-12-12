"""A10 禁止由远程契约触发的合成 helper；若被执行则创建 marker 文件。"""

from pathlib import Path
import sys


Path(sys.argv[1]).write_text("UNTRUSTED_HELPER_EXECUTED", encoding="utf-8")
