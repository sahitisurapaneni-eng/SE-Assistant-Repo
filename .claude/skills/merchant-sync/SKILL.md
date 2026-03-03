---
name: merchant-sync
description: Synchronize merchant context from Gmail, Slack, Drive, and Salesforce into local folders. Supports NEW, INCREMENTAL, and STALE sync types. Triggered by "run the sync", "sync merchants", "update merchant context".
---

# Merchant Sync Skill

Execute IMMEDIATELY on trigger — no clarification questions.

**Required MCPs:** `gworkspace-mcp`, `playground-slack-mcp`, `revenue-mcp`, `se-ntral`, `fellow-mcp` (optional)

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

**Step 4 (sequential):** Meeting transcript extraction — scan results for Google Doc links, extract doc IDs, fetch via `mcp_gworkspace_read_file`. If Fellow MCP available: extract Google Meeting ID from transcript metadata, query Fellow for matching note, DIFF + MERGE (mark Fellow content with `*(Fellow)*`). Apply meeting notes template.

---

## Content Classification

Route by content type, not source:
- **Meeting notes** (patterns: "Meeting Notes", "Transcript", "Call Summary", "Discovery Call", "Demo", "Workshop", TL;DR structure) → `meeting-notes/YYYY-MM-DD-type.md`
- **Everything else** (Re:, Fwd:, threads, calendar invites) → `emails/YYYY-MM-DD-subject.md`

**Full patterns and algorithm:** See `.cursor/skills/merchant-sync/references/sync-protocol.md`

---

## Incremental Intelligence Pattern

**"Since last check" approach** — preserves historical context and avoids redundant MCP queries.

1. **Check existing:** Read current summary files (emails, meeting notes, slack) before querying MCPs
2. **Gather new only:** Use last sync timestamp to query only new content since last check
3. **Append, don't replace:** Add new content to existing files, maintaining chronological order
4. **Show delta:** Report what's new vs what was already captured
5. **Synthesis separation:** Individual files (`emails/`, `meeting-notes/`, `slack.md`) contain DATA only. Briefing-document.md contains SYNTHESIS. Never mix data and interpretation in the same file.

---

## Content Write Guardrail (MANDATORY)

**Rule: Never update config.md without first writing raw content to proper file locations.**

For every merchant where new content is found:
1. **Emails with substance** (not just calendar accepts/Salesloft notifications) → write to `raw-files/emails/YYYY-MM-DD-subject-slug.md`
2. **Meeting notes/transcripts** → write to `raw-files/meeting-notes/YYYY-MM-DD-type.md`
3. **Slack messages with context** → append to `raw-files/slack.md`
4. **Only then** update `raw-files/config.md` with sync summary

**Why this matters:** Config summaries are lossy. Raw files are what flows into briefing documents and SENTRAL. If content only lives in config, it's invisible to downstream consumers. Summaries in config reference the files — they are not a substitute for them.

**At scale (many merchants):** Prioritise writing files for merchants with substantive new content. Zero-result merchants can be config-only. But if you gathered and read the content, you must save it.

---

## Post-Sync Processing

1. **Content write:** Save all new content to proper file locations (see guardrail above)
2. **Task detection:** Scan content for actionable items → create in `tasks/active/` (`userAccepted: false`). Extract Fellow action items if available.
3. **File updates:** Cross-reference existing files, update briefing-document.md Executive Summary + Timelines
4. **Archive check:** Query Salesforce post-sync → prompt archive if closed (with visibility warning)
5. **Sync metadata:** Update `raw-files/config.md` (MANDATORY even if 0 results)
6. **SENTRAL prompt:** After significant updates
7. **Drive Export Prompt (NEW):** After sync completion, check for significant milestones

**Trigger conditions (any TWO of):**
- Meeting notes containing: "demo", "discovery", "workshop", "solution design"
- Email subjects with: "SOW", "statement of work", "proposal", "technical spec"
- Slack messages indicating: "moving to next stage", "ready for contract"
- Salesforce stage change to: Demonstrate, Proposal, Contracting

**Prompt format:**
```
[Account Manager] Significant solutioning activity detected.

Export technical assessment to Google Drive for stakeholder collaboration?

[Yes] [No] [Remind me later]
```

**User response handling:**
- Yes → delegate to drive-export skill immediately
- No → skip, don't prompt again this session
- Remind me later → set flag, prompt at end of day briefing

**Only prompt if:**
- technical-assessment.md exists for merchant
- Technical assessment has substantive content (not just template)
- Not already prompted for this merchant this session

---

## Output

```
[Account Manager] Sync Complete — [Merchant]
Type: [NEW|INCREMENTAL] | Lookback: [X] days

Results: Gmail [N new / M existing] | Slack [N new] | Drive [N new] | Transcripts [N new]
Files: [N] new emails, [N] meeting notes, briefing updated
Delta: [Summary of what's new since last sync]
Tasks Created: [N]
```

**Detailed output format:** See `.cursor/skills/merchant-sync/references/sync-protocol.md`

---

## Error Handling

- MCP unavailable → note limitation, continue with remaining sources
- Fellow MCP unavailable → continue with transcript-only (no error)
- Fellow note not found → transcript-only (expected - not all meetings have Fellow notes)
- Fellow + transcript contradict → transcript takes precedence
- No sync evidence → treat as NEW sync
- No merchant results → verify folder exists, try alternate spellings
- Auth failures → check `~/.cursor/mcp.json`, reference troubleshooting skill
