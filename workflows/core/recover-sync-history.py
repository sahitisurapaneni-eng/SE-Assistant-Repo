#!/usr/bin/env python3
"""
Recover merchants/*/raw-files/sync-history.md from existing config.md hints.

Why:
- A prior normalization pass may have removed `**Last Sync:**` lines from some `raw-files/config.md`.
- Preflight prefers `raw-files/sync-history.md` for lookback calculation.

What it does:
- For each merchant:
  - If `raw-files/sync-history.md` already exists and contains a Last Sync date, leave it alone.
  - Else, attempt to infer last sync from `config.md`:
    - Prefer: "**Next sync will look for activity after YYYY-MM-DD**"
    - Else: "**Last Sync:** YYYY-MM-DD" or "**Last Sync:** Month DD, YYYY"
    - Else: filesystem mtime fallback (latest file under raw-files/)
  - Writes `raw-files/sync-history.md` in the standard format.

This script is designed to be safe and idempotent.
"""

from __future__ import annotations

import os
import re
from dataclasses import dataclass
from datetime import datetime, timezone
from typing import Optional, Tuple


REPO_ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
MERCHANTS_DIR = os.path.join(REPO_ROOT, "merchants")


@dataclass
class Recovered:
    merchant: str
    last_sync: datetime
    sync_type: str
    sources: Tuple[Optional[int], Optional[int], Optional[int]]  # gmail, slack, drive
    lookback: Optional[str]
    method: str


NEXT_SYNC_AFTER_RE = re.compile(r"Next sync will look for activity after\s+([0-9]{4}-[0-9]{2}-[0-9]{2})")
LAST_SYNC_ISO_RE = re.compile(r"\*\*Last Sync:\*\*\s*([0-9]{4}-[0-9]{2}-[0-9]{2})(?:\s+([0-9]{2}:[0-9]{2}))?")
LAST_SYNC_WORDY_RE = re.compile(r"\*\*Last Sync:\*\*\s*([A-Za-z]+)\s+([0-9]{1,2}),\s*([0-9]{4})")
SYNC_TYPE_RE = re.compile(r"\*\*Sync Type:\*\*\s*([A-Za-z]+)")
LOOKBACK_RE = re.compile(r"\*\*Lookback Period:\*\*\s*([0-9]{4}-[0-9]{2}-[0-9]{2}\s+to\s+[0-9]{4}-[0-9]{2}-[0-9]{2})")
GMAIL_COUNT_RE = re.compile(r"-\s*Gmail:\s*([0-9]+)\s+emails?", re.I)
SLACK_COUNT_RE = re.compile(r"-\s*Slack:\s*([0-9]+)\s+messages?", re.I)
DRIVE_COUNT_RE = re.compile(r"-\s*Drive:\s*([0-9]+)\s+documents?", re.I)


def read_text(path: str) -> str:
    with open(path, "r", encoding="utf-8", errors="ignore") as f:
        return f.read()


def parse_counts(txt: str) -> Tuple[Optional[int], Optional[int], Optional[int]]:
    gmail = slack = drive = None
    m = GMAIL_COUNT_RE.search(txt)
    if m:
        gmail = int(m.group(1))
    m = SLACK_COUNT_RE.search(txt)
    if m:
        slack = int(m.group(1))
    m = DRIVE_COUNT_RE.search(txt)
    if m:
        drive = int(m.group(1))
    return gmail, slack, drive


def latest_mtime_under(path: str) -> Optional[datetime]:
    latest = None
    for root, _, files in os.walk(path):
        for fn in files:
            # Avoid self-referential timestamps from bookkeeping files.
            if fn in {"config.md", "sync-history.md"}:
                continue
            p = os.path.join(root, fn)
            try:
                ts = os.path.getmtime(p)
            except OSError:
                continue
            if latest is None or ts > latest:
                latest = ts
    if latest is None:
        return None
    return datetime.fromtimestamp(latest, tz=timezone.utc)


def infer_from_config(config_txt: str, raw_files_dir: str) -> Optional[Recovered]:
    now = datetime.now(tz=timezone.utc)

    # 1) Preferred: "Next sync will look for activity after YYYY-MM-DD"
    m = list(NEXT_SYNC_AFTER_RE.finditer(config_txt))
    if m:
        date_s = m[-1].group(1)
        dt = datetime.strptime(date_s + " 00:00", "%Y-%m-%d %H:%M").replace(tzinfo=timezone.utc)
        sync_type = "Incremental"
        m_type = SYNC_TYPE_RE.search(config_txt)
        if m_type:
            sync_type = m_type.group(1)
        lookback = None
        m_lb = LOOKBACK_RE.search(config_txt)
        if m_lb:
            lookback = m_lb.group(1)
        return Recovered(
            merchant=os.path.basename(os.path.dirname(raw_files_dir)),
            last_sync=dt,
            sync_type=sync_type,
            sources=parse_counts(config_txt),
            lookback=lookback,
            method="next_sync_after",
        )

    # 2) ISO Last Sync
    m = LAST_SYNC_ISO_RE.search(config_txt)
    if m:
        date_s = m.group(1)
        time_s = m.group(2) or "00:00"
        dt = datetime.strptime(f"{date_s} {time_s}", "%Y-%m-%d %H:%M").replace(tzinfo=timezone.utc)
        sync_type = "Incremental"
        m_type = SYNC_TYPE_RE.search(config_txt)
        if m_type:
            sync_type = m_type.group(1)
        m_lb = LOOKBACK_RE.search(config_txt)
        lookback = m_lb.group(1) if m_lb else None
        return Recovered(
            merchant=os.path.basename(os.path.dirname(raw_files_dir)),
            last_sync=dt,
            sync_type=sync_type,
            sources=parse_counts(config_txt),
            lookback=lookback,
            method="last_sync_iso",
        )

    # 3) Wordy Last Sync (e.g., "December 11, 2025")
    m = LAST_SYNC_WORDY_RE.search(config_txt)
    if m:
        month, day, year = m.group(1), int(m.group(2)), int(m.group(3))
        try:
            dt = datetime.strptime(f"{month} {day} {year} 00:00", "%B %d %Y %H:%M").replace(tzinfo=timezone.utc)
        except Exception:
            dt = now
        sync_type = "Incremental"
        m_type = SYNC_TYPE_RE.search(config_txt)
        if m_type:
            sync_type = m_type.group(1)
        m_lb = LOOKBACK_RE.search(config_txt)
        lookback = m_lb.group(1) if m_lb else None
        return Recovered(
            merchant=os.path.basename(os.path.dirname(raw_files_dir)),
            last_sync=dt,
            sync_type=sync_type,
            sources=parse_counts(config_txt),
            lookback=lookback,
            method="last_sync_wordy",
        )

    # 4) Filesystem fallback
    mtime = latest_mtime_under(raw_files_dir)
    if mtime:
        return Recovered(
            merchant=os.path.basename(os.path.dirname(raw_files_dir)),
            last_sync=mtime,
            sync_type="Incremental",
            sources=(None, None, None),
            lookback=None,
            method="mtime_fallback",
        )

    return None


def has_last_sync(sync_history_txt: str) -> bool:
    return bool(re.search(r"\*\*Last Sync:\*\*\s*[0-9]{4}-[0-9]{2}-[0-9]{2}", sync_history_txt))


def render_sync_history(rec: Recovered) -> str:
    last_sync_s = rec.last_sync.astimezone(timezone.utc).strftime("%Y-%m-%d %H:%M")
    gmail, slack, drive = rec.sources
    def fmt(n: Optional[int]) -> str:
        return "unknown" if n is None else str(n)

    lines = [
        "## Sync History",
        "",
        f"**Last Sync:** {last_sync_s} GMT  ",
        f"**Sync Type:** {rec.sync_type}  ",
        "",
        "**Sources (Last Sync):**",
        f"- Gmail: {fmt(gmail)} emails found",
        f"- Slack: {fmt(slack)} messages found",
        f"- Drive: {fmt(drive)} documents found",
        "",
    ]
    if rec.lookback:
        lines.append(f"**Lookback Period:** {rec.lookback}  ")
    next_after = rec.last_sync.date().isoformat()
    lines.append(f"**Next sync will look for activity after {next_after}**")
    lines.append("")
    lines.append(f"*Recovered by `{os.path.basename(__file__)}` (method: {rec.method})*")
    lines.append("")
    return "\n".join(lines)


def main() -> None:
    written = 0
    skipped = 0
    failed = 0

    for merchant in sorted(os.listdir(MERCHANTS_DIR)):
        raw_dir = os.path.join(MERCHANTS_DIR, merchant, "raw-files")
        if not os.path.isdir(raw_dir):
            continue

        sync_history_path = os.path.join(raw_dir, "sync-history.md")
        config_path = os.path.join(raw_dir, "config.md")

        if os.path.isfile(sync_history_path):
            try:
                if has_last_sync(read_text(sync_history_path)):
                    skipped += 1
                    continue
            except Exception:
                # If sync-history.md cannot be read or parsed, ignore the error
                # and fall back to inferring sync history from config.md instead.
                pass

        if not os.path.isfile(config_path):
            failed += 1
            continue

        rec = infer_from_config(read_text(config_path), raw_dir)
        if not rec:
            failed += 1
            continue

        with open(sync_history_path, "w", encoding="utf-8") as f:
            f.write(render_sync_history(rec))
        written += 1

    print(f"Written: {written}")
    print(f"Skipped (already had sync-history): {skipped}")
    print(f"Failed (could not infer): {failed}")


if __name__ == "__main__":
    main()

