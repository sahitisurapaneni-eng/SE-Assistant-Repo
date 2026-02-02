# Merchant Sync Protocol (Single Source of Truth)
**Version:** 1.1  
**Last Updated:** January 12, 2026  

---

## TL;DR
User says **"run the sync"** → determine per-merchant lookback from `raw-files/config.md` → query Gmail + Slack + Drive → classify + save items → update key merchant files → **sync tasks from SE-NTRAL** → update sync metadata → report summary.

---

## 0) v8.18 Sync Hardening (What Changed)
This protocol was hardened in **v8.18** to reduce sync latency and reduce noisy/slow queries.

**Key improvements:**
- **Normalized Sync History formatting**: avoid “format quirks” that break lookback parsing (see `workflows/core/normalize-sync-history.py`).
- **Drive query strategy hardened**: default incremental sync is **scoped Drive** only (folder-based) to avoid huge global `fullText` result sets.
- **Fast vs Audit mode**: default behavior favors speed and minimal file writes.
- **Protected file awareness**: treat `raw-files/config.md` as “high friction” to edit; prefer a dedicated sync metadata file going forward.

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

## 1.1) Preflight Guardrail (Avoid “missing merchants/” false negatives)
Some environments/tools can show a **truncated or stale** workspace root listing. Do **not** conclude that `merchants/` is missing based on a generic root directory snapshot.

**Always do one of:**
- Run: `python3 workflows/core/sync-preflight.py` (preferred)  
- Or explicitly check `merchants/` directly (not via a broad tree listing).

**If `merchants/` truly doesn’t exist:** check legacy locations (`.cursor/merchants/`, `pre-sales/`, `post-sales/`) and normalize via the setup workflow migration (Step 2.5.0).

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

### Primary (preferred): `raw-files/sync-history.md` → `## Sync History`
Use the most recent `**Last Sync:**` timestamp and set lookback to “after that date”.

### Secondary (legacy): `raw-files/config.md` → `## Sync History`
Supported for legacy merchants, but **not preferred** (format quirks and file-protection friction are more common).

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

### 4.3 Drive: search for modified docs since lookback (Hardened)

**Problem (v8.17 and earlier):**
Global Drive searches like `fullText contains "{merchant_name}"` can return **thousands** of results, many unrelated (slow + noisy).

**Default (v8.18):** **Scoped Drive only** for incremental sync:
- If merchant has a known Drive folder ID, query within that folder.
- If no folder ID exists, **skip Drive** in fast mode and record `Drive: skipped (unscoped)` in the sync summary.

#### 4.3.1 Preferred: folder-scoped Drive query (fast, accurate)
Store a folder id in the merchant’s tooling config (see “Sync Inputs” below), then query:

```javascript
mcp_gworkspace_search_drive({
  query: "'{drive_folder_id}' in parents and modifiedTime > '{YYYY-MM-DD}T00:00:00Z'",
  exclude_images: true
})
```

#### 4.3.2 Legacy fallback (slow): global `fullText` query (audit only)
Only use when explicitly requested (“deep Drive scan”) or for NEW merchant creation.

```javascript
mcp_gworkspace_search_drive({
  query: "fullText contains \"{merchant_name}\" and modifiedTime > '{YYYY-MM-DD}T00:00:00Z'",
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
- **`tasks/`**:
  - create tasks only when actions are explicitly stated (or clearly implied by evidence)
  - follow `workflows/core/task-sync-protocol.md` for schema, storage, and `userAccepted` rules (auto-detected tasks → `userAccepted: false`; explicit user requests → `userAccepted: true`)
- **`raw-files/config.md`**: add new internal links (avoid frequent edits where possible)
- **`raw-files/sync-history.md`**: update `## Sync History` (preferred)

---

## 6.1) Task Sync from SE-NTRAL (MANDATORY)

**Task sync is part of every merchant sync execution.** Pull user's tasks from SE-NTRAL and reconcile with local `tasks/` files.

### Execution Steps

1. **Query SE-NTRAL tasks:**
   ```javascript
   mcp_se-ntral_query_collection({
     collection: "user_tasks",
     filter: { owner: "{user_email_from_personal-config}" },
     sort: "-updated",
     limit: 100
   })
   ```

2. **Reconcile with local tasks:**
   - SE-NTRAL has newer `updated` → overwrite local
   - Local has newer `updated` → keep local
   - Exists in SE-NTRAL but not locally → create local file
   - Exists locally but not in SE-NTRAL → keep local (created offline)

3. **Update file locations based on status:**
   - `todo`, `in-progress`, `blocked` → `tasks/active/`
   - `done`, `archived` → `tasks/archive/YYYY/MM/`

4. **Detect new actions during sync:**
   - Scan synced meeting notes and emails for action items
   - Create tasks for explicit actions (see `workflows/core/task-sync-protocol.md`)
   - Set `userAccepted: false` for auto-detected tasks (user hasn't explicitly endorsed yet)

### Report in Sync Summary
```
📋 Tasks Synced:
- Pulled: {N} tasks from SE-NTRAL
- Updated: {N} local tasks
- Created: {N} new tasks (from SE-NTRAL + detected actions)
```

**Full protocol:** See `workflows/core/task-sync-protocol.md`

---

## 6.2) PDF Document Processing (AUTOMATIC)

**Purpose:** Convert PDF files to markdown during sync to enable Cursor Chat analysis with any LLM model.

**Why:** Cursor Chat supports multiple LLM models (GPT-4, Claude, etc.). Not all have native PDF reading. Converting to markdown makes PDFs readable by any LLM.

**When to Execute:**
- During every merchant sync (full or incremental)
- Triggered automatically after content sync completes
- No user confirmation needed

### Execution Workflow

For each merchant being synced:

```bash
1. Scan for PDFs:
   - raw-files/documents/*.pdf
   - raw-files/key-resources/*.pdf

2. Check conversion need:
   FOR each PDF found:
     IF {filename}.md exists AND is newer than {filename}.pdf:
       → SKIP (already current)
     ELSE:
       → CONVERT (PDF needs processing)

3. Execute conversion:
   # Single file
   python3 workflows/core/pdf-to-markdown.py "{merchant}/raw-files/documents/{file}.pdf"

   # OR batch mode (preferred for multiple PDFs)
   python3 workflows/core/pdf-to-markdown.py --batch "{merchant}/raw-files/documents/"
   python3 workflows/core/pdf-to-markdown.py --batch "{merchant}/raw-files/key-resources/"

4. Handle results:
   - Success: Markdown file created alongside PDF
   - Scanned PDF: Note in summary, recommend Claude for OCR
   - Error: Log and continue (don't block sync)
```

### Output Structure

PDFs converted to `.md` files in same location:
```
merchants/[Company]/raw-files/documents/
├── sow-v1.pdf                    # Original
├── sow-v1.md                     # Auto-generated markdown
├── pricing-proposal.pdf
└── pricing-proposal.md
```

### Sync Summary Reporting

Include PDF processing in sync output:

```markdown
📊 Sync Complete - {merchant-name}:

Sources:
- 📧 5 new emails
- 💬 12 Slack messages
- 📄 2 PDFs converted to markdown:
  - sow-v1.md (42 pages, 5 tables)
  - pricing-proposal.md (8 pages, 3 tables)

✅ All PDFs now readable in Cursor Chat
```

### Error Handling

**Scanned PDFs:**
- Script detects minimal extractable text
- Include in summary: "Scanned PDF - upload to Cursor Chat with Claude for OCR"
- Don't block sync execution

**Conversion failures:**
- Log error message
- Continue with sync
- Report failed conversions in summary

**Missing utility:**
- Should not happen (pdfplumber already installed)
- If occurs: Note in summary, continue sync

### Performance

- PDF conversion runs AFTER all MCP queries complete
- Typical conversion: <5 seconds per PDF
- Batch mode processes multiple PDFs efficiently
- Does not block or slow down core sync operations

### Manual Conversion (Ad-hoc)

Users can also convert PDFs manually outside of sync:
```bash
python3 workflows/core/pdf-to-markdown.py merchants/Acme/raw-files/documents/sow.pdf
```

---

## 7) Sync Metadata + Modes (Fast vs Audit)

### 7.1 Fast mode (default)
Optimized for speed and minimal file writes:
- Update `raw-files/sync-history.md` **only** for merchants where we actually saved new artifacts.
- Do **not** touch other merchants’ files if no activity is found.

### 7.2 Audit mode (optional)
Optimized for traceability:
- Update `raw-files/sync-history.md` for **every** merchant processed, even if 0 results.

### 7.3 Sync History file (preferred destination)
Create/maintain `merchants/{name}/raw-files/sync-history.md`:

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

## 9) Sync Inputs (Recommended to add per merchant)
To make sync faster and reduce false negatives, capture structured inputs in `raw-files/config.md` (static metadata), e.g.:

```markdown
## Sync Inputs

**Merchant Name Variants:** Heal's, Heals, Heals Plc  
**Domains:** heals.co.uk, digitaljuggler.com  
**Drive Folder ID:** <folder_id_here>
```

---

## 8) Output to User (Required)
Provide a single summary block:
- period used
- merchants processed
- counts by source
- top 3 merchants with most activity
- any "stale sync" merchants that required user input

End with: ⚡ Remember to sync to SE-NTRAL: [https://se-ntral.quick.shopify.io/sync.html](https://se-ntral.quick.shopify.io/sync.html) with this new context.

---

## 10) Archive Detection (Post-Sync)

After syncing, check if any merchants have closed Salesforce status using the comprehensive query (account-manager.mdc Section 12.5). If found and still in `merchants/`, prompt SE to move them to `merchants/archive/`.

**Archive Workflow:**
1. Query Salesforce for each merchant
2. Check `merchant_status` field for archived states:
   - "Archived - Closed Lost"
   - "Archived - Launched"
   - "Archived - Closed Other"
3. If archived merchants found in `merchants/` → Prompt SE
4. If approved → Execute archive operations (Section 13)

See account-manager.mdc Section 13 for complete archive workflow.

**Archived Merchant Updates:** When user explicitly requests "Update [merchant]" for archived merchant, use archive date as lookback, check for new activity (emails/Slack/Drive/Salesforce status change), prompt to unarchive if found. See account-manager.mdc Section 13.6.


