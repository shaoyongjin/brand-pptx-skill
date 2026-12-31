# SPDX-License-Identifier: MIT
"""豆包技能入口：brand-pptx（自带引擎，可独立运行）。

用法：
    python scripts/cli.py doctor
    python scripts/cli.py extract --name <品牌> --template <模板.pptx>
    python scripts/cli.py generate --name <品牌> --input <idoc.json> --output <deck.pptx>
"""
from __future__ import annotations

import os
import sys
from pathlib import Path

# 技能根目录 = 本文件的上一级（scripts/ 的父目录）
SKILL_ROOT = Path(__file__).resolve().parents[1]


def _root(start: Path) -> Path:
    env_root = os.environ.get("BRAND_DOCS_ROOT")
    if env_root:
        p = Path(env_root).expanduser().resolve()
        if (p / "scripts" / "brandkit").is_dir():
            return p
    if (start / "scripts" / "brandkit").is_dir():
        return start
    for parent in start.parents:
        if (parent / "scripts" / "brandkit").is_dir():
            return parent
    return start


ROOT = _root(SKILL_ROOT)
sys.path.insert(0, str(ROOT / "scripts"))

from brandkit.cli import main  # noqa: E402

if __name__ == "__main__":
    raise SystemExit(main())
