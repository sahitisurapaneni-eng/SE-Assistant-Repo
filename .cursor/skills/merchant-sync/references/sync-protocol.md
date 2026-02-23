# Merchant Sync Protocol

**Detailed execution protocol for merchant context synchronization.**

---

## Content Classification Protocol

### Meeting Note Patterns (Case-Insensitive)

**Subject Patterns:**
- Contains "Meeting Notes"
- Contains "Gemini Notes"
- Contains "Transcript"
- Contains "Call Summary"
- Ends with "Meeting" or "Call"
- Contains "Discovery Call", "Demo", "Workshop", "Touchpoint"

**Content Patterns:**
- Contains structured sections: "TL;DR", "Key Outcomes", "Next Steps"
- Contains "Attendees:", "Participants:", "Attendee List"
- Contains "Action Items:", "Follow-ups:", "Decisions:"
- Contains transcript-like formatting (speaker labels, timestamps)
- Contains "Meeting started", "Meeting ended"

**Detection Algorithm:**
```
IF (subject matches meeting_patterns OR content matches meeting_patterns):
  → Classify as meeting note
  → Save to meeting-notes/YYYY-MM-DD-type.md
```

### Email Patterns

**Thread Indicators:**
- Subject starts with "Re:" or "Fwd:"
- Contains "On [date], [name] wrote:"
- Contains email thread formatting
- Multiple participants in conversation

**Calendar Invite Handling:**
- Meeting invitations without transcripts → `emails/`
- Meeting invitations with transcript links → Extract transcript, save to `meeting-notes/`
- Agenda-only invites → `emails/`

### Content Classification Algorithm

```
FOR each item from MCP results:
  IF matches meeting_note_patterns (case-insensitive):
    → meeting-notes/YYYY-MM-DD-type.md
  ELSE IF calendar_invite AND no_transcript:
    → emails/YYYY-MM-DD-subject.md
  ELSE IF email_thread_patterns:
    → emails/YYYY-MM-DD-subject.md
  ELSE:
    → emails/YYYY-MM-DD-subject.md (default)
```

**Routing Rules:**
- **Content type determines destination**, not source MCP
- Meeting notes from Gmail → `meeting-notes/` (not `emails/`)
- Email threads from Drive → `emails/` (not `documents/`)

---

## Full Transcript Extraction Workflow

### Step 1: Scan for Google Doc Links

**Pattern Detection:**
- `docs.google.com/document/d/[DOC_ID]/`
- `drive.google.com/file/d/[DOC_ID]/`
- Short URLs: `goo.gl/`, `bit.ly/` (may need expansion)

**Extraction:**
```python
import re
doc_pattern = r'docs\.google\.com/document/d/([a-zA-Z0-9_-]+)'
match = re.search(doc_pattern, email_body)
if match:
    doc_id = match.group(1)
```

### Step 2: Extract Document ID

**Valid Document ID Format:**
- Alphanumeric, hyphens, underscores
- Length: Typically 44 characters
- Example: `1aBcD2eFgH3iJkL4mNoP5qRsT6uVwX7yZ8aBcD9eFgH0iJkL`

### Step 3: Fetch Full Content

**MCP Tool:** `mcp_gworkspace_read_file`
- **file_id:** Extracted document ID
- **format:** `markdown` (preferred) or `text`
- **Error handling:** If fetch fails, log error, continue with email summary only

### Step 4: Apply Meeting Notes Template

**Template Structure:**

```markdown
# [Meeting Type] - [Merchant Name] - YYYY-MM-DD

**TL;DR:** [One-sentence summary]

**Sentiment:** [Positive|Neutral|Concerned|Negative]

**SE Next Steps Entry:** [Formatted for Salesforce SE Next Steps field]

**Sources:** Google Meet Transcript + Fellow Notes (if available)

**Key Outcomes:**
- [Outcome 1]
- [Outcome 2]
- [Next steps agreed on]

**Next Steps:**
- [Action item 1] (Owner: [Name])
- [ ] **[@Owner]** [Action item from Fellow] - Due: [date] *(Fellow)*
- [Action item 2] (Owner: [Name])

**Full Transcript:**

> **Gemini Transcript:** [Actual transcript from the meeting itself]

[Complete transcript content from Google Doc]

> **Fellow Note:** [Human context/interpretation added in Fellow manually] *(Fellow)*

[Additional Fellow context if available]

---

**Source:** [Original email subject] | [Transcript URL]
**Synced:** YYYY-MM-DD HH:MM:SS
```

**Fellow Integration Notes:**
- "Sources:" line shows both Gemini transcript and Fellow notes (if available)
- Fellow action items use checkbox format with `*(Fellow)*` marker for provenance
- Transcript content vs. Fellow content clearly distinguished with block quotes
- If Fellow MCP unavailable or no note found, Fellow sections omitted (graceful fallback)
- See [fellow-integration.md](fellow-integration.md) for DIFF/MERGE logic

### Step 5: Save to Meeting Notes Folder

**File Naming:**
- Format: `YYYY-MM-DD-type.md`
- Examples: `2026-02-09-discovery-call.md`, `2026-02-09-demo.md`
- Type extraction: From subject line or meeting title

**Duplication Prevention:**
- Check if file already exists
- If exists: Append new transcript section (if different content)
- If not exists: Create new file

---

## Post-Meeting Auto-Processing

### Save Meeting Notes

1. **Apply template** (see above)
2. **Extract TL;DR** from transcript (first paragraph or AI summary)
3. **Detect sentiment** from transcript content
4. **Extract key outcomes** (structured sections or AI extraction)
5. **Extract next steps** (action items, owners)

### Update Briefing Document

**Executive Summary:**
- Append latest meeting summary
- Update merchant status if changed
- Add new stakeholders if mentioned

**Timelines:**
- Add meeting date entry
- Update milestone dates if discussed
- **CRITICAL:** Only add actual interactions, not external research

### Draft SE Next Steps Entry

**Format for Salesforce:**
```
[YYYY-MM-DD] [Meeting Type] with [Stakeholders]:
- [Key outcome 1]
- [Key outcome 2]
- Next: [Action item] (Due: [date])
```

**Auto-draft:** Create entry, wait for user confirmation before writing to Salesforce.

---

## Gmail Search Execution

### NEW Sync (12-Month Comprehensive)

**Query Generation:**
1. Scan merchant folder files for email addresses/domains
2. Exclude: `@shopify.com`, `@google.com`, `@salesloft.com`
3. Build query: `from:([domain1] OR [domain2]) OR to:([domain1] OR [domain2])`

**Date Range:**
- Start: 12 months ago
- End: Now
- Format: ISO 8601 or relative ("12 months ago")

**Parameters:**
- `include_body: true`
- `max_results: 25` (default)
- `label_ids: []` (optional, filter by labels)

**Adaptive Expansion:**
- If results = 25 (limit hit):
  - Expand date range incrementally (add 1 month)
  - Add additional domain variations
  - Retry query

### INCREMENTAL Sync (Last Sync Date)

**Query Generation:**
- Same as NEW sync
- Date range: Last sync timestamp → Now

**Parameters:**
- `include_body: true`
- `max_results: 25` (standard limit, typically 3-5 days of emails)

**No Expansion:** Standard limits sufficient for incremental syncs.

---

## Slack Search Execution

### NEW Sync (12-Month Comprehensive)

**Query Generation:**
- Merchant name variations
- Account name
- Domain (without @)

**Action:** `search`
- `query: "[merchant name] OR [account name] OR [domain]"`
- `count: 100` (default)
- `sort: desc` (newest first)

**Adaptive Expansion:**
- If results = 100 (limit hit):
  - Expand query with additional keywords
  - Search specific channels if merchant-specific channels exist
  - Retry query

### INCREMENTAL Sync (Last Sync Date)

**Query Generation:**
- Same as NEW sync
- Date filtering: Applied post-query (filter results by timestamp)

**Parameters:**
- `count: 100` (standard limit)

**Consolidation:**
- Save all Slack results to `raw-files/slack.md`
- Format: Thread links, user links, channel links with timestamp conversion
- Group by date, then by channel/thread

---

## Drive Search Execution

### Modification Date Filter

**NEW Sync:**
- Modified date: 12 months ago → Now
- Query: `modifiedTime >= '2025-02-09T00:00:00'`

**INCREMENTAL Sync:**
- Modified date: Last sync timestamp → Now
- Query: `modifiedTime >= '[last_sync_timestamp]'`

### Priority Identification

**High Priority:**
- Files in `[SE Name] SE - Opportunities/[merchant]/` folder
- Files with "transcript", "notes", "meeting" in name
- Recently modified (within 7 days)

**Standard Priority:**
- Other documents in merchant-related folders
- Shared documents with merchant stakeholders

### Document Reading

**Read Documents:**
- Fetch via `mcp_gworkspace_read_file`
- Format: `markdown` (preferred) or `text`
- Apply content classification before saving

**Content Classification:**
- Meeting transcripts → `meeting-notes/`
- Email exports → `emails/`
- Other documents → `documents/` or `key-resources/`

---

## Meeting Transcript Extraction from Drive Folders

### Folder Structure

**Primary Location:**
- `[SE Name] SE - Opportunities/[merchant]/`
- Pattern: `[YYYY-MM-DD]-[meeting-name].md`

### Detection Patterns

**Filename Patterns:**
- `YYYY-MM-DD-transcript.md`
- `YYYY-MM-DD-notes.md`
- `YYYY-MM-DD-meeting.md`
- `YYYY-MM-DD-[type]-call.md`

**Content Patterns:**
- Contains "Meeting Notes", "Transcript", "Call Summary"
- Contains structured sections (TL;DR, Key Outcomes)

### Extraction Workflow

1. **Search Drive** for folder: `[SE Name] SE - Opportunities/[merchant]/`
2. **List files** in folder (filter by modification date)
3. **For each matching file:**
   - Read content via `mcp_gworkspace_read_file`
   - Apply meeting notes template
   - Check if already exists in `meeting-notes/` folder
   - If not exists: Save to `meeting-notes/YYYY-MM-DD-type.md`
   - If exists: Compare content, append if different

---

## Result Processing and File Updates

### Analyze Results

**Cross-Reference Existing Files:**
- Check `meeting-notes/` for existing meeting dates
- Check `emails/` for existing email threads
- Check `raw-files/slack.md` for existing Slack conversations

**Deduplication:**
- Skip if exact content already exists
- Append if partial match (e.g., email thread continuation)
- Create new if no match

### Selective Updates

**Root-Level Files:**
- `briefing-document.md`: Update Executive Summary, Timelines (actual interactions only)
- `discovery-assessment.md`: Update Business Context if new information
- `technical-assessment.md`: Update Current Tech Stack if mentioned

**Raw-Files Updates:**
- `raw-files/slack.md`: Append new Slack conversations
- `raw-files/meeting-notes/`: Create new meeting note files
- `raw-files/emails/`: Create new email thread files
- `raw-files/config.md`: Update sync metadata (MANDATORY)

**Update Rules:**
- **BI Boundaries:** External research ONLY for Overview, Challenges, Stakeholders, Current Tech Stack
- **PROHIBITED:** Timelines, Outstanding Actions, Proposed Solutions (must come from actual interactions)

---

## Sync Metadata Update Format

**Location:** `raw-files/config.md`

**Format (YAML frontmatter or markdown table):**

```yaml
---
# Sync Metadata
Last Sync: 2026-02-09 14:30:00
Sync Type: INCREMENTAL
Sources: Gmail, Slack, Drive
Lookback Period: 5 days
Next sync date: 2026-02-10
Results:
  Gmail: 12 messages → 8 emails, 4 meeting notes
  Slack: 25 messages → 5 threads
  Drive: 3 documents → 2 meeting transcripts, 1 email export
Files Updated: 7
Tasks Created: 2
---
```

**MANDATORY:** Update even if 0 results (record sync attempt, note "No new content").

**Fields:**
- `Last Sync`: Timestamp of sync completion (ISO 8601 or readable format)
- `Sync Type`: NEW, INCREMENTAL, or STALE
- `Sources`: Comma-separated list of MCPs queried
- `Lookback Period`: Human-readable (e.g., "5 days", "12 months")
- `Next sync date`: Calculated next recommended sync date
- `Results`: Breakdown by source
- `Files Updated`: Count of files created/updated
- `Tasks Created`: Count of tasks detected and created

---

## PDF Processing

**Batch Processing:**
```bash
python3 .cursor/skills/merchant-sync/scripts/pdf-to-markdown.py --batch
```

**Input:** PDFs in `raw-files/key-resources/` or `raw-files/documents/`
**Output:** Markdown files in same location
**Error Handling:** Log failures, continue with other PDFs

**Integration:**
- Run after Drive sync if PDFs detected
- Process all PDFs in merchant folder
- Update file references in briefing document if needed

---

## Sync Output Format

### Full Summary

```
[Account Manager] Sync Complete

═══════════════════════════════════════════════════════════════
Merchant: [Merchant Name]
Sync Type: [NEW|INCREMENTAL|STALE]
Lookback: [X] days/months
Started: [timestamp]
Completed: [timestamp]
Duration: [X] seconds
═══════════════════════════════════════════════════════════════

Results:
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Source      │ Found │ Classified              │ Updated Files
────────────┼───────┼─────────────────────────┼──────────────
Gmail       │  [N]  │ [X] emails, [Y] meeting │ [Z]
            │       │ notes                   │
Slack       │  [N]  │ [X] threads            │ [Z]
Drive       │  [N]  │ [X] documents          │ [Z]
Transcripts │  [N]  │ [X] extracted          │ [Z]
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Files Updated:
• briefing-document.md (Executive Summary, Timelines)
• meeting-notes/YYYY-MM-DD-type.md ([N] new, [M] updated)
• emails/YYYY-MM-DD-subject.md ([N] new)
• raw-files/slack.md (updated)
• raw-files/config.md (sync metadata updated)

Tasks Created: [N]
• [Task 1 description]
• [Task 2 description]

Archive Status: [Active|Closed - prompt for archive]

Next Sync: [calculated date]
SENTRAL Sync: https://se-ntral.quick.shopify.io/sync.html
```

### Statistics Table Format

**Markdown Table:**
- Columns: Source | Found | Classified | Updated Files
- Rows: Gmail, Slack, Drive, Transcripts
- Totals row (optional)

---

## Slack Reference Formatting

### Thread Links

**Format:** `[Thread: #channel-name](slack://channel?team=T...&id=C...&thread_ts=1234567890.123456)`

**Conversion:**
- Slack timestamp → readable date/time
- Channel ID → channel name (if available)
- Thread timestamp → thread link

### User Links

**Format:** `[@username](slack://user?team=T...&id=U...)`

**Extraction:**
- User ID from message
- Username lookup (if available)
- Fallback: User ID only

### Channel Links

**Format:** `[#channel-name](slack://channel?team=T...&id=C...)`

**Timestamp Conversion:**
- Unix timestamp → ISO 8601 or readable format
- Include timezone if available

---

## Troubleshooting

### No Sync Evidence

**Symptoms:**
- No timestamp in `raw-files/config.md`
- Invalid timestamp format
- Timestamp in future

**Resolution:**
- Treat as NEW sync if no timestamp
- Ask user for clarification if invalid format
- Correct timestamp if in future (likely error)

### Auth Failures

**Symptoms:**
- MCP returns authentication error
- 401/403 HTTP status codes

**Resolution:**
1. Check `~/.cursor/mcp.json` configuration
2. Verify MCP credentials are valid
3. Test MCP connection independently
4. Prompt user to re-authenticate if needed

### Email Previews Only

**Symptoms:**
- Gmail results contain previews, not full content
- `include_body: true` not working

**Resolution:**
- Verify `include_body: true` parameter
- Check Gmail MCP permissions (may need full mailbox access)
- Fallback: Use preview, note limitation in output

### No Merchant Results

**Symptoms:**
- 0 results from all MCPs
- Merchant folder exists but no content found

**Resolution:**
1. Verify merchant folder exists in `merchants/` directory
2. Check query terms (merchant name, domain variations)
3. Expand search criteria:
   - Try account name variations
   - Try domain without TLD
   - Try company name variations
4. Check if merchant uses different email domain
5. Verify MCPs have access to relevant data sources

---

## Security

### No Stored Credentials

**Principle:** All credentials stored in `~/.cursor/mcp.json`, never in merchant folders or skill files.

**Implementation:**
- MCP authentication handled by Cursor/MCP framework
- No API keys or tokens in code
- No credentials in sync metadata

### Local Storage

**Principle:** All synced content stored locally in merchant folders.

**Implementation:**
- Files created in `merchants/[name]/raw-files/`
- No cloud storage of synced content
- User controls local file access

### Source Attribution

**Principle:** Always attribute content to original source.

**Implementation:**
- Include source URL/link in file metadata
- Document MCP source in sync metadata
- Preserve original timestamps when available

---

## Query Generation

### Email Address/Domain Extraction

**Scan Files For:**
- Email addresses in `briefing-document.md`
- Email addresses in `raw-files/config.md`
- Domain names from merchant name/account name

**Exclude:**
- `@shopify.com` (internal only)
- `@google.com` (service accounts)
- `@salesloft.com` (internal tooling)

**Build Query:**
```
from:([domain1] OR [domain2] OR [email1] OR [email2]) 
OR 
to:([domain1] OR [domain2] OR [email1] OR [email2])
```

**Domain Variations:**
- Try with/without TLD
- Try common variations (e.g., "example.com" → "example", "example-inc.com")

---

**Version:** 1.0.0 — Extracted from account-manager.mdc v10.0
