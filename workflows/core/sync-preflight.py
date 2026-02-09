#!/usr/bin/env python3
"""
Local sync preflight (no MCP calls).

Outputs:
- last sync date per merchant (prefers raw-files/sync-history.md, falls back to raw-files/config.md)
- staleness bucket (0-3d, 4-7d, 8-14d, 14+d)
- whether Drive is scoped (folder id present) or should be skipped in fast mode

This is meant to make "run the sync" faster by reducing prep time and avoiding Drive noise.
"""

from __future__ import annotations

import os
import re
from dataclasses import dataclass
from datetime import datetime, timezone
from typing import Optional, Tuple


REPO_ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
MERCHANTS_DIR = os.path.join(REPO_ROOT, "merchants")
CURSOR_MERCHANTS_DIR = os.path.join(REPO_ROOT, ".cursor", "merchants")
PRE_SALES_DIR = os.path.join(REPO_ROOT, "pre-sales")
POST_SALES_DIR = os.path.join(REPO_ROOT, "post-sales")


@dataclass
class PreflightRow:
    merchant: str
    last_sync: Optional[datetime]
    source: str
    drive_folder_id: Optional[str]


LAST_SYNC_RE = re.compile(r"^\*\*Last Sync:\*\*\s*([0-9]{4}-[0-9]{2}-[0-9]{2})(?:\s+([0-9]{2}:[0-9]{2}))?", re.M)
LAST_SYNC_RE_ALT = re.compile(r"^\*\*Last Sync\*\*:\s*([0-9]{4}-[0-9]{2}-[0-9]{2})(?:\s+([0-9]{2}:[0-9]{2}))?", re.M)
DRIVE_FOLDER_RE = re.compile(r"^\*\*Drive Folder ID:\*\*\s*(.+?)\s*$", re.M)


def parse_last_sync(text: str) -> Optional[datetime]:
    m = LAST_SYNC_RE.search(text)
    if not m:
        m = LAST_SYNC_RE_ALT.search(text)
    if not m:
        # Handle the legacy formatting quirk: '## Sync History**Last Sync:** ...'
        m = re.search(r"Sync History\*\*Last Sync:\*\*\s*([0-9]{4}-[0-9]{2}-[0-9]{2})(?:\s+([0-9]{2}:[0-9]{2}))?", text, re.M)
    if not m:
        # Handle the legacy formatting quirk with the alt style: '## Sync History**Last Sync**: ...'
        m = re.search(r"Sync History\*\*Last Sync\*\*:\s*([0-9]{4}-[0-9]{2}-[0-9]{2})(?:\s+([0-9]{2}:[0-9]{2}))?", text, re.M)
    if not m:
        return None
    date = m.group(1)
    time = m.group(2) or "00:00"
    try:
        return datetime.strptime(f"{date} {time}", "%Y-%m-%d %H:%M").replace(tzinfo=timezone.utc)
    except Exception:
        return None


def read_text(path: str) -> str:
    with open(path, "r", encoding="utf-8", errors="ignore") as f:
        return f.read()


def get_drive_folder_id(config_text: str) -> Optional[str]:
    m = DRIVE_FOLDER_RE.search(config_text)
    if not m:
        return None
    val = m.group(1).strip()
    return val if val and val.lower() not in {"tbd", "none"} else None


def bucket_age(days: int) -> str:
    if days == 0:
        return "0d"
    if days <= 3:
        return "1-3d"
    if days <= 7:
        return "4-7d"
    if days <= 14:
        return "8-14d"
    return "14+d"


def preflight() -> Tuple[list[PreflightRow], datetime]:
    now = datetime.now(tz=timezone.utc)
    rows: list[PreflightRow] = []

    if not os.path.isdir(MERCHANTS_DIR):
        # IMPORTANT: Don't rely on a repo root directory listing (can be truncated/stale in some environments).
        # If merchants/ doesn't exist, provide actionable diagnostics instead of throwing.
        print(f"Now (UTC): {now.isoformat().replace('+00:00','Z')}")
        print("")
        print("ERROR: merchants/ directory not found at repo root.")
        print("")
        print("Diagnostics:")
        candidates: list[tuple[str, str]] = []
        if os.path.isdir(CURSOR_MERCHANTS_DIR):
            candidates.append((".cursor/merchants/", CURSOR_MERCHANTS_DIR))
        if os.path.isdir(PRE_SALES_DIR):
            candidates.append(("pre-sales/", PRE_SALES_DIR))
        if os.path.isdir(POST_SALES_DIR):
            candidates.append(("post-sales/", POST_SALES_DIR))

        if candidates:
            for label, path in candidates:
                try:
                    count = len([d for d in os.listdir(path) if os.path.isdir(os.path.join(path, d))])
                except Exception:
                    count = -1
                print(f"- Found {label} (subdirs: {count if count >= 0 else 'unknown'})")
            print("")
            print("Next step:")
            print("- Run the setup/migration workflow (Step 2.5.0) to normalize merchant folders into repo-root merchants/.")
        else:
            print("- No legacy merchant locations found (.cursor/merchants, pre-sales, post-sales).")
            print("")
            print("Next step:")
            print("- If you expected merchants to exist, verify you're in the correct workspace root.")
        # Exit early: callers can treat this as "no merchants to sync".
        return [], now

    for merchant in sorted(os.listdir(MERCHANTS_DIR)):
        base = os.path.join(MERCHANTS_DIR, merchant, "raw-files")
        if not os.path.isdir(base):
            continue

        sync_history_path = os.path.join(base, "sync-history.md")
        config_path = os.path.join(base, "config.md")

        last_sync = None
        source = "none"

        if os.path.isfile(sync_history_path):
            txt = read_text(sync_history_path)
            last_sync = parse_last_sync(txt)
            if last_sync:
                source = "sync-history.md"

        if not last_sync and os.path.isfile(config_path):
            txt = read_text(config_path)
            last_sync = parse_last_sync(txt)
            if last_sync:
                source = "config.md"

        drive_folder_id = None
        if os.path.isfile(config_path):
            drive_folder_id = get_drive_folder_id(read_text(config_path))

        rows.append(PreflightRow(merchant=merchant, last_sync=last_sync, source=source, drive_folder_id=drive_folder_id))

    return rows, now


def main() -> None:
    rows, now = preflight()

    print(f"Now (UTC): {now.isoformat().replace('+00:00','Z')}")
    print("")

    missing = [r for r in rows if r.last_sync is None]
    if missing:
        print("Merchants missing Last Sync:")
        for r in missing:
            print(f"- {r.merchant}")
        print("")

    # Print table
    print("Merchant preflight:")
    print("merchant\tlast_sync\tage_days\tbucket\tsource\tdrive")
    for r in rows:
        if r.last_sync:
            age = int((now - r.last_sync).total_seconds() // 86400)
            b = bucket_age(age)
            last = r.last_sync.date().isoformat()
        else:
            age = -1
            b = "unknown"
            last = "MISSING"

        drive = "scoped" if r.drive_folder_id else "unscoped"
        print(f"{r.merchant}\t{last}\t{age}\t{b}\t{r.source}\t{drive}")

    print("")
    print("Notes:")
    print("- ALL merchants are synced on every run. No merchants are skipped.")
    print("- Each merchant is synced from its last sync timestamp (after: parameter).")
    print("- bucket=0d: Synced earlier today. Still sync (captures activity since last run).")
    print("- bucket=1-3d / 4-7d / 8-14d: Standard incremental sync. No confirmation needed.")
    print("- bucket=14+d: Ask user for lookback (7/14/30) before running MCP queries.")
    print("- Incremental sync (fast mode) should skip Drive when drive=unscoped.")


if __name__ == "__main__":
    main()

