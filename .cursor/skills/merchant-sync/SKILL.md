---
name: merchant-sync
description: Synchronize merchant context from Gmail, Slack, Drive, and Salesforce into local folders. Supports NEW, INCREMENTAL, and STALE sync types. Triggered by "run the sync", "sync merchants", "update merchant context".
---

# Merchant Sync Skill

Execute IMMEDIATELY on trigger — no clarification questions.

**Required MCPs:** `gworkspace-mcp`, `playground-slack-mcp`, `revenue-mcp`, `se-ntral`

---

## Pre-Sync Check

1. Read `raw-files/config.md` for each merchant → extract "Last Synced:" timestamp
2. Calculate lookback: `now - timestamp`
3. Determine sync type:
   - **NEW:** No timestamp or >12 months → 12-month comprehensive (adaptive expansion)
   - **INCREMENTAL:** Within 12 months → sync from last timestamp (standard limits)
   - **STALE:** >12 months but <24 months → ask user: full sync or skip?

**Preflight:** Never conclude "no merchant folders" from root listing alone — check `merchants/` explicitly.

---

## Execution (Parallel MCP Queries)

**Steps 1-3 execute simultaneously:**

1. **Gmail** (`mcp_gworkspace_read_mail`): Scan merchant files for email addresses/domains (exclude @shopify.com, @google.com, @salesloft.com). Date range per sync type.
2. **Slack** (`mcp_slack-mcp_get_messages`, action: "search"): Merchant name/domain. Date range per sync type.
3. **Drive** (`mcp_gworkspace_search_drive`): Merchant name. Modification date filter. Exclude images.

**Step 4 (sequential):** Meeting transcript extraction — scan results for Google Doc links, extract doc IDs, fetch via `mcp_gworkspace_read_file`, apply meeting notes template.

---

## Content Classification

Route by content type, not source:
- **Meeting notes** (patterns: "Meeting Notes", "Transcript", "Call Summary", "Discovery Call", "Demo", "Workshop", TL;DR structure) → `meeting-notes/YYYY-MM-DD-type.md`
- **Everything else** (Re:, Fwd:, threads, calendar invites) → `emails/YYYY-MM-DD-subject.md`

**Full patterns and algorithm:** See `references/sync-protocol.md`

---

## Post-Sync Processing

1. **Task detection:** Scan content for actionable items → create in `tasks/active/` (`userAccepted: false`)
2. **File updates:** Cross-reference existing files, update briefing-document.md Executive Summary + Timelines
3. **Archive check:** Query Salesforce post-sync → prompt archive if closed (with visibility warning)
4. **Sync metadata:** Update `raw-files/config.md` (MANDATORY even if 0 results)
5. **SE-NTRAL prompt:** After significant updates

---

## Output

```
[Account Manager] Sync Complete — [Merchant]
Type: [NEW|INCREMENTAL] | Lookback: [X] days

Results: Gmail [N] | Slack [N] | Drive [N] | Transcripts [N]
Files: [N] new emails, [N] meeting notes, briefing updated
Tasks Created: [N]
```

**Detailed output format:** See `references/sync-protocol.md`

---

## Error Handling

- MCP unavailable → note limitation, continue with remaining sources
- No sync evidence → treat as NEW sync
- No merchant results → verify folder exists, try alternate spellings
- Auth failures → check `~/.cursor/mcp.json`, reference troubleshooting skill
