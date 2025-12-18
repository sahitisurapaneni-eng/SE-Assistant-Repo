# Merchant Sync Protocol (Single Source of Truth)
**Version:** 1.0  
**Last Updated:** December 16, 2025  

---

## TL;DR
User says **"run the sync"** → determine per-merchant lookback from `raw-files/config.md` → query Gmail + Slack + Drive → classify + save items → update key merchant files → update sync metadata → report summary.

---

## 1) Trigger Phrases (Execute Immediately)
- "run the sync"
- "run sync"
- "sync merchants"
- "sync merchant context"
- "update merchant context"
- "refresh merchant data"

**Rule:** No clarification questions. Execute a standard incremental sync unless the lookback is stale (>14 days).

---

## 2) Correct MCP Tool Names (Do Not Deviate)

```javascript
// Gmail
mcp_gworkspace_read_mail

// Slack (search)
mcp_slack-mcp_get_messages // action: "search"

// Drive
mcp_gworkspace_search_drive

// Read Drive/Docs content
mcp_gworkspace_read_file
```

---

## 3) Lookback Determination (Per Merchant)

### Primary (preferred): `raw-files/config.md` → `## Sync History`
Use the most recent `**Last Sync:**` timestamp and set lookback to “after that date”.

### Fallback: file scan (legacy merchants)
Find the most recent timestamp across:
- `raw-files/slack.md`
- `raw-files/emails/*`
- `raw-files/meeting-notes/*`
- `raw-files/documents/*`

### Stale sync rule
If last sync is **>14 days**, ask user: “Sync last 7 / 14 / 30 days?” (or accept natural language like “since Oct 10”).

---

## 4) Execution (Per Merchant)

### 4.1 Gmail: fetch messages since lookback
Use merchant name + known domains/stakeholders (from `raw-files/config.md`, `briefing-document.md`, and emails already saved).

```javascript
mcp_gworkspace_read_mail({
  query: "(\"{merchant_name}\" OR {merchant_domain}) after:{YYYY-MM-DD}",
  max_results: 50
})
```

### 4.2 Slack: search since lookback

```javascript
mcp_slack-mcp_get_messages({
  action: "search",
  query: "\"{merchant_name}\" after:{YYYY-MM-DD}",
  count: 100,
  sort: "desc"
})
```

### 4.3 Drive: search for modified docs since lookback

```javascript
mcp_gworkspace_search_drive({
  query: "fullText contains \"{merchant_name}\"",
  exclude_images: true
})
```

**Then:** read the top priority new/changed docs:

```javascript
mcp_gworkspace_read_file({
  file_id: "{drive_file_id}",
  format: "markdown"
})
```

---

## 5) Content Classification (Destination Folders)
Classify by **content**, not by source MCP:
- **Meeting Notes/Transcripts** → `raw-files/meeting-notes/`
- **Email Threads** → `raw-files/emails/`
- **Documents/Slides/Specs** → `raw-files/documents/`

### Transcript extraction (critical)
If a meeting-notes email contains a Google Doc link, fetch the doc and append under `## Full Transcript/Notes`:
- detect `docs.google.com/document/d/{DOC_ID}` or `drive.google.com/file/d/{FILE_ID}`
- fetch with `mcp_gworkspace_read_file(file_id=..., format="markdown")`

---

## 6) Post-Sync File Updates (Lightweight, Safe)
Only update what you have evidence for:
- **`raw-files/slack.md`**: prepend new Slack summary (include timestamps and channels when available)  
- **`briefing-document.md`**:
  - update Stakeholders (new names/emails)
  - update Timelines (new meetings and outcomes)
  - update Outstanding Actions (new actions explicitly stated in emails/meeting notes)
- **`raw-files/config.md`**: add new internal links and update `## Sync History`

---

## 7) Sync History Update (Mandatory)
Always update `merchants/{name}/raw-files/config.md` even if 0 results:

```markdown
## Sync History

**Last Sync:** {YYYY-MM-DD HH:MM} GMT  
**Sync Type:** Incremental  

**Sources (Last Sync):**
- Gmail: {N} emails found
- Slack: {N} messages found
- Drive: {N} documents found

**Lookback Period:** {start_date} to {end_date}  
**Next sync will look for activity after {YYYY-MM-DD}**
```

---

## 8) Output to User (Required)
Provide a single summary block:
- period used
- merchants processed
- counts by source
- top 3 merchants with most activity
- any “stale sync” merchants that required user input

End with: ⚡ Remember to sync to SE-NTRAL: [https://se-ntral.quick.shopify.io/sync.html](https://se-ntral.quick.shopify.io/sync.html) with this new context.


