#!/usr/bin/env python3
"""
Normalize merchants/*/raw-files/config.md Sync History blocks for reliable parsing.

Why:
- Some config files have formatting quirks like: '## Sync History**Last Sync:** ...'
- Sync tooling/agents benefit from a stable, regex-friendly shape.

What it does:
- Rewrites the Sync History section to a consistent format:
  ## Sync History

  **Last Sync:** ...
  **Sync Type:** ...
  ...

Notes:
- This does NOT invent data. It preserves existing values where present.
- Safe to run repeatedly (idempotent-ish).
"""

from __future__ import annotations

import os
import re
from dataclasses import dataclass
from typing import Optional


REPO_ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
MERCHANTS_DIR = os.path.join(REPO_ROOT, "merchants")


@dataclass
class SyncHistory:
    last_sync_line: Optional[str] = None
    sync_type_line: Optional[str] = None
    sources_block: Optional[str] = None
    lookback_line: Optional[str] = None
    next_sync_line: Optional[str] = None


def _extract_sync_history_block(text: str) -> Optional[str]:
    m = re.search(r"^## Sync History[\s\S]*$", text, flags=re.M)
    if not m:
        m = re.search(r"^## Sync History\*\*Last Sync:\*\*[\s\S]*$", text, flags=re.M)
    return m.group(0) if m else None


def _parse_sync_history(block: str) -> SyncHistory:
    # Handle both normalized and '## Sync History**Last Sync:** ...' styles.
    block = block.replace("## Sync History**Last Sync:**", "## Sync History\n\n**Last Sync:**")

    def pick_line(prefix: str) -> Optional[str]:
        # Support both legacy and normalized forms:
        # - "**Last Sync:** 2026-01-09 09:34 GMT"
        # - "**Last Sync**: 2026-01-09 09:34 GMT"
        m = re.search(rf"^\*\*{re.escape(prefix)}:\*\*\s*(.+?)\s*$", block, flags=re.M)
        if not m:
            m = re.search(rf"^\*\*{re.escape(prefix)}\*\*:\s*(.+?)\s*$", block, flags=re.M)
        # Normalize to the preferred format (colon inside the bold)
        return f"**{prefix}:** {m.group(1).rstrip()}  " if m else None

    last_sync = pick_line("Last Sync")
    sync_type = pick_line("Sync Type")

    sources = None
    m_sources = re.search(r"^\*\*Sources \(Last Sync\):\*\*\n([\s\S]*?)(?:\n^\*\*Lookback Period\*\*|\Z)", block, flags=re.M)
    if m_sources:
        sources_body = m_sources.group(1).rstrip()
        sources = "**Sources (Last Sync):**\n" + sources_body

    lookback = pick_line("Lookback Period")
    m_next = re.search(r"^\*\*Next sync will look for activity after\s+(.+?)\*\*\s*$", block, flags=re.M)
    next_sync = f"**Next sync will look for activity after {m_next.group(1).rstrip()}**" if m_next else None

    return SyncHistory(
        last_sync_line=last_sync,
        sync_type_line=sync_type,
        sources_block=sources,
        lookback_line=lookback,
        next_sync_line=next_sync,
    )


def _render_sync_history(sh: SyncHistory) -> str:
    lines = ["## Sync History", ""]

    if sh.last_sync_line:
        lines.append(sh.last_sync_line.rstrip())
    if sh.sync_type_line:
        lines.append(sh.sync_type_line.rstrip())
    lines.append("")

    if sh.sources_block:
        lines.append(sh.sources_block.rstrip())
    else:
        lines.append("**Sources (Last Sync):**")
    lines.append("")

    if sh.lookback_line:
        lines.append(sh.lookback_line.rstrip())
    if sh.next_sync_line:
        lines.append(sh.next_sync_line.rstrip())

    return "\n".join(lines).rstrip() + "\n"


def normalize_file(path: str) -> bool:
    with open(path, "r", encoding="utf-8", errors="ignore") as f:
        txt = f.read()

    block = _extract_sync_history_block(txt)
    if not block:
        return False

    sh = _parse_sync_history(block)
    normalized = _render_sync_history(sh)

    updated = re.sub(r"^## Sync History[\s\S]*$", normalized, txt, flags=re.M)
    updated = re.sub(r"^## Sync History\*\*Last Sync:\*\*[\s\S]*$", normalized, updated, flags=re.M)

    if updated == txt:
        return False

    with open(path, "w", encoding="utf-8") as f:
        f.write(updated)

    return True


def main() -> None:
    changed = 0
    scanned = 0

    for merchant in sorted(os.listdir(MERCHANTS_DIR)):
        cfg = os.path.join(MERCHANTS_DIR, merchant, "raw-files", "config.md")
        if not os.path.isfile(cfg):
            continue
        scanned += 1
        if normalize_file(cfg):
            changed += 1

    print(f"Scanned: {scanned} config.md files")
    print(f"Changed: {changed} files normalized")


if __name__ == "__main__":
    main()

