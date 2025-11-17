# Merchant Context Sync Protocol - Executable Workflow

**Version:** 1.0  
**Created:** November 17, 2025  
**Purpose:** Automated merchant context synchronization across Gmail, Slack, and Google Drive  
**Owner:** Account Manager Agent

---

## 🚨 TRIGGER DETECTION (Step 0)

**Primary Triggers - Execute Immediately:**
- "run the sync" / "run sync" / "sync merchants"
- "sync merchant context" / "merchant sync"
- "update merchant context" / "get latest merchant updates"
- "check for new merchant activity" / "refresh merchant data"
- "sync all merchants"

**Action When Triggered:**
1. Load Account Manager agent (if not already loaded)
2. Proceed directly to Pre-Flight Checks (Step 1)
3. DO NOT ask for clarification
4. DO NOT prompt user for confirmation (execute automatically)

---

## ⚡ PRE-FLIGHT CHECKS (Step 1)

### 1.1. Verify MCP Availability

**Required MCPs:**
- `gworkspace` - Gmail search and reading
- `slack-mcp` - Slack search
- `gworkspace` - Google Drive search

**Quick Test:**
```javascript
// If any MCP fails, report which ones are unavailable
// Continue with available MCPs, notify user of degraded mode
```

### 1.2. Scan Merchant Folders

**Command:**
```bash
cd /Users/benhomer/.cursor/Merchants/merchants
find . -type f \( -name "slack.md" -o -path "*/emails/*" \) -exec ls -lt {} + | head -5
```

**Extract:**
- Most recent file modification timestamp
- Calculate days since last sync
- Determine sync type (NEW vs INCREMENTAL)

### 1.3. Determine Sync Parameters

**Lookback Period Calculation:**
```javascript
const lastSyncDate = getMostRecentFileTimestamp(); // e.g., "2025-11-14"
const today = "2025-11-17";
const daysSinceSync = calculateDaysDifference(lastSyncDate, today); // e.g., 3

// Sync period rules:
if (daysSinceSync <= 3) {
  lookbackPeriod = lastSyncDate; // Use exact last sync date
  emailLimit = 50;
  slackLimit = 100;
} else if (daysSinceSync <= 7) {
  lookbackPeriod = lastSyncDate; // Use exact last sync date
  emailLimit = 50;
  slackLimit = 100;
} else if (daysSinceSync <= 14) {
  lookbackPeriod = 14 days ago;
  emailLimit = 75;
  slackLimit = 150;
} else {
  // Ask user for appropriate lookback period
  askUser("Last sync was {daysSinceSync} days ago. How far back should I look?");
}
```

**Sync Type:**
- **INCREMENTAL**: Last sync < 14 days ago
- **STALE**: Last sync 14-30 days ago (ask user)
- **NEW OPPORTUNITY**: No existing merchant folder

---

## 📋 MERCHANT LIST GENERATION (Step 2)

### 2.1. Get Active Merchants

**Command:**
```bash
cd /Users/benhomer/.cursor/Merchants/merchants
ls -d */ | sed 's|/||'
```

**Output:** Array of merchant folder names

### 2.2. Build Search Queries

**For Each Merchant:**
```javascript
const merchantQueries = {
  "arsenal": {
    gmail: "(arsenal OR \"arsenal fc\" OR arsenal.com) after:YYYY-MM-DD",
    slack: "arsenal after:YYYY-MM-DD",
    drive: "fullText contains \"arsenal\" and modifiedTime > \"YYYY-MM-DD\""
  },
  "fred-perry": {
    gmail: "(fredperry OR \"fred perry\" OR fredperry.com) after:YYYY-MM-DD",
    slack: "\"fred perry\" after:YYYY-MM-DD",
    drive: "fullText contains \"fred perry\" and modifiedTime > \"YYYY-MM-DD\""
  }
  // ... generate for all merchants
}
```

**Query Generation Rules:**
- Gmail: Include company name, domain, common variations
- Slack: Use exact phrases in quotes for multi-word names
- Drive: Use fullText contains for content search
- Always exclude Shopify internal domains in Gmail (handled by MCP)

---

## 🔧 CORRECT MCP TOOL NAMES (Step 3)

**🚨 CRITICAL - Use These Exact Names:**

### Gmail Search
```javascript
mcp_gworkspace_read_mail({
  query: "(merchant OR domain.com) after:YYYY-MM-DD",
  max_results: 50,
  include_body: true
})
```

### Slack Search
```javascript
mcp_slack-mcp_slack_search({
  query: "merchant after:YYYY-MM-DD",
  count: 100
})
```

### Google Drive Search
```javascript
mcp_gworkspace_search_drive({
  query: "fullText contains \"merchant\" and modifiedTime > \"YYYY-MM-DD\""
})
```

**Common Mistakes to Avoid:**
- ❌ `mcp_gworkspace-mcp_read_mail` (wrong separator)
- ❌ `mcp_playground-slack-mcp_slack_search` (wrong prefix)
- ✅ `mcp_gworkspace_read_mail` (correct)
- ✅ `mcp_slack-mcp_slack_search` (correct)

---

## 🚀 SYNC EXECUTION (Step 4)

### 4.1. Batch Processing Strategy

**Execute in Parallel Batches:**
- Batch Size: 3-4 merchants at a time
- Run Gmail + Slack searches in parallel per merchant
- Wait for batch completion before next batch
- Prevents overwhelming API rate limits

**Example Batch:**
```javascript
// Batch 1: Arsenal, Riverford, Fred Perry
await Promise.all([
  mcp_gworkspace_read_mail({query: "arsenal after:2025-11-13", max_results: 50}),
  mcp_slack-mcp_slack_search({query: "arsenal after:2025-11-13", count: 100}),
  mcp_gworkspace_read_mail({query: "riverford after:2025-11-13", max_results: 50}),
  mcp_slack-mcp_slack_search({query: "riverford after:2025-11-13", count: 100}),
  mcp_gworkspace_read_mail({query: "\"fred perry\" after:2025-11-13", max_results: 50}),
  mcp_slack-mcp_slack_search({query: "\"fred perry\" after:2025-11-13", count: 100})
]);
```

### 4.2. Result Processing

**For Each Merchant:**

**If Results Found:**
1. Parse email results and extract key emails (not marketing/noise)
2. Save emails to `merchants/{name}/raw-files/emails/YYYY-MM-DD-{subject}.md`
3. Update or append to `merchants/{name}/raw-files/slack.md`
4. Track merchant for briefing update queue

**If No Results:**
- Log: "No activity for {merchant}"
- Skip file creation (Core Principle 1)
- Do not update briefing document

### 4.3. Email Filtering Logic

**Save Emails When:**
- ✅ From merchant domain
- ✅ Contains meeting confirmations/notes
- ✅ Contains stakeholder communications
- ✅ Contains technical discussions
- ✅ Contains action items or decisions

**Skip Emails When:**
- ❌ Marketing newsletters from merchant
- ❌ Order confirmation emails (unless testing/demo)
- ❌ Automated notifications
- ❌ GitHub/system notifications
- ❌ Unrelated mentions in broader threads

---

## 📝 FILE UPDATES (Step 5)

### 5.1. Email File Creation

**Template:**
```markdown
# {Subject Line}

**From:** {Sender Name} <{email}>  
**To:** {Recipients}  
**Date:** {Date}  
**Subject:** {Subject}

**Context:** {Brief context/summary}

**Key Points:**
- {Point 1}
- {Point 2}

**Outcome/Next Steps:** {What happened or what's next}
```

**File Naming:**
- Format: `YYYY-MM-DD-{slug-subject}.md`
- Location: `merchants/{name}/raw-files/emails/`
- Slug: Lowercase, hyphens, max 60 chars

### 5.2. Slack File Updates

**Append to Existing slack.md:**
```markdown
## Recent Activity ({Date Range})

### {Channel/DM Name} ({Date})
**{User}** ({Time}): {Message excerpt}

**Context:** {Brief summary}

---

[Previous content below]
```

**Update Format:**
- Prepend new content (most recent first)
- Include date range in section header
- Preserve historical content
- Update "Last Sync" timestamp at bottom

### 5.3. Briefing Document Updates

**Target Sections:**
- **Executive Summary:** Update "Last Updated" date
- **Current Engagement Status:** Add recent timeline entries
- **Timelines & Next Steps:** Add completed items, new meetings
- **Outstanding Actions:** Update with new action items from emails
- **Stakeholders:** Add new contacts discovered

**Update Rules:**
- Only update sections with actual new information
- Mark completed action items with [x]
- Add new meetings to timeline in chronological order
- Update status if engagement phase changed
- Keep historical context (don't delete)

---

## 📊 SYNC SUMMARY GENERATION (Step 6)

### 6.1. Statistics Collection

**Track During Sync:**
```javascript
const syncStats = {
  totalMerchants: 27,
  emailsFound: 0,
  slackMessagesFound: 0,
  filesCreated: 0,
  briefingsUpdated: 0,
  merchantActivity: {}
};

// Update as processing each merchant
syncStats.merchantActivity[merchantName] = {
  emails: emailCount,
  slack: slackCount,
  filesCreated: fileCount
};
```

### 6.2. Summary Format

**Output Template:**
```markdown
## 📊 MERCHANT CONTEXT SYNC COMPLETE

**Sync Period:** {StartDate} - {EndDate} ({X}-day incremental sync)  
**Merchants Processed:** {count}  
**Sync Type:** Incremental/Stale/New

---

### ✅ RESULTS SUMMARY

**📧 Emails Processed:** {count} messages  
**💬 Slack Activity:** {count} merchants with activity  
**📄 Files Created:** {count} email files saved  
**📝 Briefings Updated:** {count} merchant briefing documents updated

---

### 🔥 HIGH-ACTIVITY MERCHANTS ({DateRange})

{List top 5-10 merchants with significant activity}

1. **{Merchant Name} ({email count} emails + Slack)**
   - ✅ {Key development 1}
   - ✅ {Key development 2}
   - **Files:** {count} emails saved, briefing updated

---

### 📅 UPCOMING CRITICAL MEETINGS

**This Week:**
- {Date/Time}: {Merchant} - {Meeting Type}

**Next Week:**
- {Date/Time}: {Merchant} - {Meeting Type}

---

### 🚨 NO ACTIVITY DETECTED ({count} Merchants)

{List merchants with no activity}

---

## ✅ Sync Complete!

All merchant context updated with latest activity from Gmail and Slack.

⚡ **Remember to sync to SE-NTRAL:** https://se-ntral.quick.shopify.io/sync.html
```

---

## 🐛 ERROR HANDLING (Step 7)

### 7.1. Common Errors & Recovery

**MCP Connection Errors:**
```javascript
Error: "Tool mcp_gworkspace_read_mail not found"

Recovery:
1. Check correct tool name: mcp_gworkspace_read_mail (NOT mcp_gworkspace-mcp_read_mail)
2. Verify MCP connected in Cursor settings
3. If persistent, read workflows/reference/mcp-troubleshooting.md
4. Continue with available MCPs, notify user of degraded mode
```

**Auth Failures:**
```javascript
Error: "Permission denied" / "OAuth error"

Recovery:
1. Read workflows/reference/mcp-troubleshooting.md
2. Guide user through re-authentication
3. Continue with working MCPs
```

**Rate Limits:**
```javascript
Error: "Too many requests" / "Rate limit exceeded"

Recovery:
1. Reduce batch size (2 merchants at a time)
2. Add delays between batches (5 seconds)
3. Reduce max_results (25 instead of 50)
4. Continue processing remaining merchants
```

**No Results:**
```javascript
Result: "No messages found"

Action:
1. Log merchant as "No activity"
2. Do NOT create empty files
3. Do NOT update briefing document
4. Continue to next merchant
```

### 7.2. Partial Sync Recovery

**If Sync Fails Mid-Process:**
1. Note which merchants completed successfully
2. Save progress so far
3. Report error details to user
4. Offer to resume from failed merchant
5. User can retry with "continue sync from {merchant}"

---

## 🎯 EXECUTION CHECKLIST (Step 8)

**Before Starting Sync:**
- [ ] Trigger phrase detected correctly
- [ ] Account Manager agent loaded
- [ ] Last sync timestamp calculated from file scan
- [ ] Lookback period determined (automatic)
- [ ] Merchant list generated (27 merchants)
- [ ] MCP tool names verified (correct format)

**During Sync (Per Merchant):**
- [ ] Gmail search executed with correct tool name
- [ ] Slack search executed with correct tool name
- [ ] Results filtered (skip marketing/noise)
- [ ] Email files created (only if actual content)
- [ ] Slack.md updated (only if actual activity)
- [ ] Activity tracked for summary

**After Sync:**
- [ ] Briefing documents updated (only merchants with activity)
- [ ] Statistics collected and formatted
- [ ] Summary generated with top merchants
- [ ] Upcoming meetings extracted
- [ ] SE-NTRAL sync prompt displayed

---

## 📚 REFERENCE: Correct Tool Names

**Gmail/Google Workspace:**
- `mcp_gworkspace_read_mail` ✅
- `mcp_gworkspace_search_drive` ✅
- `mcp_gworkspace_read_file` ✅

**Slack:**
- `mcp_slack-mcp_slack_search` ✅ (note the hyphen after slack)
- `mcp_slack-mcp_slack_my_messages` ✅

**Salesforce (Revenue MCP):**
- `mcp_revenue-mcp_search_salesforce_tool` ✅

**Common Mistakes:**
- ❌ `mcp_gworkspace-mcp_read_mail` (extra separator)
- ❌ `mcp_playground-slack-mcp_slack_search` (wrong prefix)
- ❌ `mcp_slack_search` (missing mcp suffix pattern)

---

## 🔄 INCREMENTAL SYNC LOGIC

### Lookback Period Decision Tree

```
IF no merchant folders exist:
  → NEW OPPORTUNITY CREATION (12-month comprehensive)
  → See Account Manager Section 1.1

ELSE IF most recent file < 3 days old:
  → INCREMENTAL SYNC (since last file date)
  → Limits: Gmail 50, Slack 100
  → after:{last_file_date}

ELSE IF most recent file 4-7 days old:
  → INCREMENTAL SYNC (since last file date)
  → Limits: Gmail 50, Slack 100
  → after:{last_file_date}

ELSE IF most recent file 8-14 days old:
  → INCREMENTAL SYNC (since last file date)
  → Limits: Gmail 75, Slack 150
  → after:{last_file_date}

ELSE IF most recent file > 14 days old:
  → ASK USER for appropriate lookback period
  → Options: "7 days", "14 days", "30 days", "full refresh"
```

---

## 🎬 STEP-BY-STEP EXECUTION PROTOCOL

### Step 1: Pre-Flight Checks
```
✅ Scan merchant folders for timestamps
✅ Calculate lookback period: after:YYYY-MM-DD
✅ Verify MCP connections
✅ Generate merchant list (27 merchants)
```

### Step 2: Execute Batch Sync (3-4 merchants at a time)
```
FOR EACH BATCH:
  ✅ Run parallel Gmail searches (correct tool: mcp_gworkspace_read_mail)
  ✅ Run parallel Slack searches (correct tool: mcp_slack-mcp_slack_search)
  ✅ Wait for batch completion
  ✅ Filter results (skip marketing noise)
  ✅ Save email files (merchants/{name}/raw-files/emails/)
  ✅ Update slack.md files (prepend new content)
  ✅ Track statistics
```

### Step 3: Update Briefing Documents
```
FOR EACH MERCHANT WITH ACTIVITY:
  ✅ Read current briefing-document.md
  ✅ Update "Last Updated" date
  ✅ Add timeline entries from emails
  ✅ Add new stakeholders discovered
  ✅ Mark completed action items
  ✅ Add new meetings to Outstanding Actions
```

### Step 4: Generate Summary
```
✅ Calculate total statistics
✅ Identify top 10 active merchants
✅ Extract upcoming meetings from emails
✅ List merchants with no activity
✅ Format CEO-style summary
✅ Display to user
```

### Step 5: Prompt SE-NTRAL Sync
```
✅ Display sync prompt with URL
✅ List key merchants updated
✅ Remind user to execute manual sync
```

---

## 📖 EXAMPLE: Complete Sync Execution

**User Input:** "run the sync"

**AI Response Flow:**

```
1. ✅ Trigger detected: "run the sync"
2. ✅ Loading Account Manager agent...
3. ✅ Scanning merchant folders for last sync timestamp...
   - Most recent file: 2025-11-14 (3 days ago)
   - Sync type: INCREMENTAL
   - Lookback period: after:2025-11-14
   - Result limits: Gmail 50, Slack 100

4. ✅ Executing sync for 27 merchants...
   
   [Processing in batches - no user interaction required]
   
   Batch 1: Arsenal, Riverford, Fred Perry (6 parallel queries)
   Batch 2: Essentiel, Vivobarefoot, Wourth Group (6 parallel queries)
   ... continue through all merchants ...

5. ✅ Results collected:
   - 96 emails found
   - 11 merchants with Slack activity
   - 16 email files created
   - 11 briefings updated

6. ✅ Updating merchant briefing documents...
   - Arsenal: Timeline updated (Nov 27 workshop confirmed)
   - Riverford: Ordergroove partnership added
   - Fred Perry: Nov 25 POS demo added
   ... continue for all active merchants ...

7. ✅ Generating sync summary...

[Display formatted summary to user]

8. ✅ SE-NTRAL sync prompt displayed
```

**Total Time:** 2-5 minutes for incremental sync  
**User Interaction:** ZERO (fully automated)

---

## 🔍 QUALITY ASSURANCE

### Post-Sync Validation

**Verify:**
- [ ] All merchants processed (count matches expected)
- [ ] Email files created with proper format
- [ ] Slack.md files updated (not replaced)
- [ ] Briefing documents show new "Last Updated" dates
- [ ] No empty/placeholder files created
- [ ] Summary statistics accurate
- [ ] Upcoming meetings correctly extracted

### Common Issues

**Issue: Wrong date format**
```
❌ after:11/14/2025 (US format - won't work)
✅ after:2025-11-14 (ISO format - correct)
```

**Issue: Missing merchant variations**
```
❌ query: "fred perry" (misses "fredperry.com")
✅ query: "(fredperry OR \"fred perry\" OR fredperry.com)"
```

**Issue: Over-fetching marketing emails**
```
Solution: Filter in post-processing, only save substantive emails
```

---

## 🚀 OPTIMIZATION TIPS

### Speed Improvements

1. **Parallel Execution:** Run 6-8 tool calls simultaneously (3-4 merchants × 2 sources)
2. **Skip Empty Merchants:** If merchant consistently has no activity, reduce check frequency
3. **Smart Limits:** Adjust max_results based on merchant activity patterns
4. **Cache Queries:** Reuse query patterns across syncs

### Accuracy Improvements

1. **Domain Mapping:** Maintain merchant domain list in config.md
2. **Stakeholder Emails:** Extract stakeholder emails, use in targeted queries
3. **Synonym List:** Include merchant variations (abbreviations, full names)
4. **Slack Channel IDs:** Store in config.md for direct channel searches

---

## 📋 WORKFLOW INTEGRATION

**Integration with Account Manager Agent:**
- This workflow is executed BY Account Manager agent
- Account Manager Section 11 references this workflow
- Orchestrator routes "run the sync" → Account Manager → Executes this protocol

**Integration with Daily Automation:**
- "start my day" can trigger targeted sync (today's merchants only)
- "end my day" can trigger mini-sync (since morning)

**Integration with Merchant Updates:**
- "What's new with {merchant}" can trigger single-merchant sync
- "Update {merchant}" (ambiguous) shows local summary first, offers sync

---

## 🎓 LEARNING FROM THIS SESSION

**What I Did Wrong (Nov 17, 2025):**
1. Asked for clarification instead of executing
2. Used incorrect MCP tool names (extra separators)
3. Used 10-day lookback instead of calculated 4-day
4. Didn't update files during sync (only at end when caught)

**How This Workflow Prevents It:**
1. ✅ Explicit trigger detection → immediate execution
2. ✅ Reference table of correct MCP tool names
3. ✅ Automated lookback calculation from file timestamps
4. ✅ File updates embedded in batch processing (Step 4.2)
5. ✅ Quality assurance checklist (Step 8)

**Success Criteria:**
- User says "run the sync" → Sync executes automatically within 30 seconds
- No clarification questions asked
- Correct date range calculated
- Files and briefings updated during sync (not after)
- Summary displayed with actionable insights

---

**End of Merchant Sync Protocol**

*This workflow should be executed automatically by Account Manager agent when sync triggers are detected. No user confirmation required for standard incremental syncs.*

