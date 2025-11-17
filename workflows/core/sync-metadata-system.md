# Sync Metadata Tracking System

**Version:** 1.0  
**Created:** November 17, 2025  
**Purpose:** Track per-merchant sync timestamps to prevent duplication and enable accurate incremental syncs

---

## 📋 SYSTEM OVERVIEW

**Problem:** When a merchant is created, Account Manager already performs comprehensive 12-month context scrape. If user immediately runs "sync merchants", we'd duplicate that work.

**Solution:** Track last sync timestamp per merchant. When merchant is created, record creation timestamp as "last sync" so future syncs know where to start.

---

## 📁 METADATA STORAGE

### Storage Location: `merchants/{merchant-name}/raw-files/.sync-metadata.md`

**File Format:**
```yaml
# Sync Metadata - {Merchant Name}

last_sync_date: "2025-11-17"
last_sync_timestamp: "2025-11-17T10:30:00Z"
sync_type: "incremental"  # or "initial", "manual"
created_date: "2025-11-14"
```

**Why in raw-files/:**
- Hidden metadata file (starts with .)
- Lives with other sync artifacts (emails, slack.md)
- Per-merchant tracking (not global)
- Survives folder restructuring

### Alternative: Append to config.md

**Add Sync Section to existing `raw-files/config.md`:**
```markdown
## Sync History

**Last Sync:** 2025-11-17 10:30:00 GMT  
**Sync Type:** Incremental  
**Created:** 2025-11-14  
**Context Scraped:** 12 months (at creation)
```

**Advantage:** Single config file, less file proliferation  
**Disadvantage:** Mixes sync metadata with system references

**RECOMMENDED:** Use config.md approach (simpler, fewer files)

---

## 🆕 MERCHANT CREATION WORKFLOW INTEGRATION

### When Creating New Merchant (Account Manager Section 1.1)

**After completing comprehensive context scrape:**

```markdown
STEP: Record Initial Sync Timestamp

1. Complete MCP context scraping (12-month lookback)
2. Create all merchant files (briefing, discovery, etc.)
3. Update config.md with sync metadata:

## Sync History

**Last Sync:** {TODAY} {TIME} GMT  
**Sync Type:** Initial (12-month comprehensive scrape)  
**Created:** {TODAY}  
**Context Scraped:** 12 months
**Sources:** Gmail ({count} emails), Slack ({count} messages), Drive ({count} docs)

4. Next sync will use this timestamp for "after:" parameter
```

**Result:** 
- Merchant created with full 12-month context ✅
- Sync timestamp recorded ✅
- Future syncs start from creation date (no duplication) ✅

---

## 🔄 SYNC EXECUTION WORKFLOW INTEGRATION

### When Running "Sync Merchants" (All Merchants)

**Modified Pre-Flight Check (Step 1.2):**

```javascript
FOR EACH merchant IN merchant_folders:
  
  // Check for sync metadata
  const configPath = `merchants/${merchant}/raw-files/config.md`;
  
  IF configPath exists AND contains "## Sync History":
    // Read last sync timestamp from config
    const lastSync = extractLastSyncDate(configPath);
    const createdDate = extractCreatedDate(configPath);
    
    // Calculate lookback
    const daysSinceSync = today - lastSync;
    const daysSinceCreation = today - createdDate;
    
    IF daysSinceCreation < 1:
      // Merchant created today - skip sync
      console.log(`${merchant}: Created today, skipping sync (already scraped)`);
      CONTINUE to next merchant;
    
    ELSE IF daysSinceSync < 1:
      // Synced today - skip
      console.log(`${merchant}: Already synced today, skipping`);
      CONTINUE to next merchant;
    
    ELSE:
      // Normal incremental sync
      lookbackDate = lastSync;
      queryAfter = `after:${lastSync}`;
  
  ELSE:
    // Legacy merchant without metadata - fallback to file timestamp method
    const lastFile = getMostRecentFile(`merchants/${merchant}/raw-files/`);
    
    IF lastFile exists:
      lookbackDate = lastFile.modifiedDate;
      queryAfter = `after:${lookbackDate}`;
    ELSE:
      // First sync for this merchant - ask user
      console.log(`${merchant}: No sync history found`);
      // Add to "needs first sync" list
  
  // Add to sync queue with calculated lookback
  syncQueue.push({
    merchant: merchant,
    lookback: queryAfter,
    limits: {email: 50, slack: 100}
  });
```

**Outcome:**
- Merchants created today: SKIPPED (already have full context)
- Merchants with metadata: Use timestamp for accurate lookback
- Legacy merchants: Fallback to file scan method
- No duplication ✅

---

## 🆕 FIRST-TIME SYNC SCENARIO

### User Clones Repo, Has Existing Merchants, Runs First Sync

**Scenario:**
1. User pulls se-assistant git repo (includes workflows)
2. User has existing merchant folders (created before workflows)
3. User says "run the sync" for first time
4. No sync metadata exists yet

**Workflow:**

```javascript
// Scan all merchants
FOR EACH merchant:
  
  IF no config.md OR no sync metadata section:
    // Legacy merchant - determine initial sync period
    
    const briefing = readFile(`merchants/${merchant}/briefing-document.md`);
    const lastUpdated = extractLastUpdatedDate(briefing); // e.g., "2025-11-14"
    
    IF lastUpdated exists AND lastUpdated < 14 days ago:
      // Recent activity - safe to use lastUpdated as sync anchor
      lookback = lastUpdated;
      message = `${merchant}: Using briefing last-updated date (${lastUpdated}) as sync anchor`;
    
    ELSE:
      // Stale or no date - ask user
      needsUserInput.push(merchant);
    
  // Continue normal sync...
```

**User Communication:**
```markdown
🆕 First Sync Detected

Found {count} merchants without sync metadata.

**Recent merchants (using last-updated dates):**
- Arsenal: Last updated Nov 14 → Syncing from Nov 14
- Fred Perry: Last updated Nov 17 → Syncing from Nov 17
- Riverford: Last updated Oct 29 → Syncing from Oct 29
... (auto-proceeding with these)

**Stale merchants (need input):**
- Pentland: Last updated Oct 24 → How far back should I look?
- Options: 7 days / 14 days / 30 days / 60 days

What lookback period for stale merchants?
```

**After First Sync:**
- Create sync metadata in all config.md files
- Future syncs fully automated
- No more first-time special handling needed

---

## 🔄 MERCHANT CREATION TIMESTAMP PROTOCOL

### Updated Account Manager Section 1.1 Integration

**When Creating New Opportunity (Section 1.1):**

```markdown
STEP 7: Record Initial Sync Metadata (NEW)

After completing comprehensive 12-month context scrape:

1. Create/update merchants/{name}/raw-files/config.md
2. Add Sync History section:

## Sync History

**Last Sync:** {CURRENT_TIMESTAMP}  
**Sync Type:** Initial (12-month comprehensive scrape)  
**Created:** {CURRENT_DATE}  
**Context Scraped:** 12 months (to {START_DATE})  
**Sources:** 
- Gmail: {email_count} emails
- Slack: {slack_count} messages  
- Drive: {drive_count} documents

**Next sync will look for activity after {CURRENT_DATE}**

3. Save file
4. Merchant is now "sync-aware"
```

**Example:**
```markdown
## Sync History

**Last Sync:** 2025-11-17 10:45:00 GMT  
**Sync Type:** Initial (12-month comprehensive scrape)  
**Created:** 2025-11-17  
**Context Scraped:** 12 months (to 2024-11-17)  
**Sources:** 
- Gmail: 47 emails
- Slack: 23 messages  
- Drive: 8 documents

**Next sync will look for activity after 2025-11-17**
```

**Result:**
- User runs "sync merchants" tomorrow → Merchant skipped or uses Nov 18 as lookback
- No duplication of 12-month scrape
- Clean incremental updates going forward

---

## 🌐 USER-AGNOSTIC DESIGN

### Making Workflows Portable

**Current Issue:** Workflows might reference specific paths or user context

**Solution - Use Relative Paths:**

```javascript
// ❌ WRONG (hardcoded)
const merchantPath = "/Users/benhomer/.cursor/Merchants/merchants/arsenal";

// ✅ CORRECT (workspace-relative)
const merchantPath = `${WORKSPACE_ROOT}/merchants/arsenal`;

// ✅ CORRECT (relative from current location)
const merchantPath = "../../merchants/arsenal";  // from workflows/core/
```

**Workspace Detection:**
```javascript
// Account Manager agent detects workspace automatically
const WORKSPACE_ROOT = process.env.WORKSPACE_PATH || "/Users/{user}/.cursor/Merchants";
```

**User-Specific Config:**
- Salesforce UserId: Read from `personal-config.md` (user-specific, gitignored)
- Email: Read from `personal-config.md`
- Quarter dates: Read from `personal-config.md`

**Workflow Benefits:**
- ✅ User A clones repo → Runs sync → Works with their merchants
- ✅ User B clones repo → Runs sync → Works with their merchants
- ✅ No workflow modifications needed per user
- ✅ Only personal-config.md is user-specific (already gitignored)

---

## 📊 SYNC METADATA SCHEMA (Detailed)

### Complete config.md Format

```markdown
# System Configuration - {Merchant Name}

**Last Updated:** {DATE}

---

## Salesforce References

**Account ID:** {ID}  
**Account URL:** https://banff.lightning.force.com/lightning/r/Account/{ID}/view

**Primary Opportunity:**
- **ID:** {OPP_ID}
- **URL:** https://banff.lightning.force.com/lightning/r/Opportunity/{ID}/view
- **Stage:** {STAGE}
- **Close Date:** {DATE}

---

## Google Workspace

**Drive Folder:** Will SE - Opportunities/{Merchant Name}  
**Folder ID:** {FOLDER_ID}  

**Key Documents:**
- {Document Name}: {FILE_ID}

---

## Slack

**Channel:** #{channel-name}  
**Channel ID:** {CHANNEL_ID}  
**Channel URL:** https://shopify.enterprise.slack.com/archives/{ID}

---

## Sync History

**Last Sync:** {YYYY-MM-DD HH:MM:SS GMT}  
**Sync Type:** Initial | Incremental | Manual  
**Created:** {YYYY-MM-DD}  
**Context Scraped:** {period description}  

**Sources (Last Sync):**
- Gmail: {count} emails
- Slack: {count} messages  
- Drive: {count} documents

**Lookback Period:** {description of date range}  
**Next sync will look for activity after {YYYY-MM-DD}**

---

*[INTERNAL-ONLY]*
```

**Key Fields:**
- `last_sync_date`: ISO date for easy parsing
- `sync_type`: Track whether initial/incremental/manual
- `created_date`: Merchant folder creation date
- `context_scraped`: What period was covered initially
- `sources`: Statistics for transparency

---

## 🔧 IMPLEMENTATION UPDATES NEEDED

### 1. Update Account Manager Section 1.1 (New Opportunity Creation)

**Add After Step 6 (Update Merchant Account Files):**

```markdown
### STEP 7: Record Initial Sync Metadata

After completing comprehensive MCP context scraping:

1. Open/update `merchants/{name}/raw-files/config.md`
2. Add "## Sync History" section at bottom
3. Record:
   - Current timestamp as last_sync_date
   - sync_type: "Initial (12-month comprehensive scrape)"
   - created_date: Today's date
   - Source counts (emails, slack, drive)
4. Save file

This prevents next "sync merchants" from re-scraping 12 months of history.
```

### 2. Update merchant-sync-protocol.md Section 1.2 (Pre-Flight)

**Replace file timestamp scanning with config.md metadata check:**

```markdown
### 1.2. Determine Last Sync Date Per Merchant

FOR EACH merchant IN merchant_folders:
  
  const configPath = `merchants/${merchant}/raw-files/config.md`;
  
  IF configPath exists:
    const syncMetadata = extractSyncHistory(configPath);
    
    IF syncMetadata exists:
      // Use metadata timestamp
      lastSyncDate[merchant] = syncMetadata.last_sync_date;
      daysSinceSync = calculateDays(lastSyncDate, today);
      
      IF daysSinceSync < 1:
        // Skip - already synced today or created today
        skipMerchants.push(merchant);
        CONTINUE;
    
    ELSE:
      // Legacy merchant - use file scan fallback
      lastSyncDate[merchant] = scanForMostRecentFile(merchant);
  
  ELSE:
    // No config.md - first time encountering this merchant
    // Add to "needs first sync" list for user input
    firstTimeMerchants.push(merchant);
```

### 3. Update merchant-sync-protocol.md Section 5.3 (Post-Sync)

**Add Step to Update Sync Metadata:**

```markdown
### 5.4. Update Sync Metadata (Post-Processing)

After updating briefing document:

1. Open `merchants/{name}/raw-files/config.md`
2. Update "## Sync History" section:
   - last_sync_date: {CURRENT_DATE}
   - last_sync_timestamp: {CURRENT_TIMESTAMP}
   - sync_type: "Incremental"
   - Sources (Last Sync): Update counts
3. Save file

This records completion timestamp for next incremental sync.
```

---

## 🆕 FIRST-TIME SYNC WORKFLOW

### Scenario: User Pulls Git Repo, Has Merchants, Runs First Sync

**Detection:**
```javascript
const results = {
  withMetadata: [],      // Has sync history in config.md
  withoutMetadata: [],   // No sync history (legacy)
  needsInput: []         // Stale, needs user decision
};

FOR EACH merchant:
  const config = readConfigMd(merchant);
  
  IF config.hasSyncHistory():
    results.withMetadata.push({
      name: merchant,
      lastSync: config.lastSyncDate,
      daysSince: calculateDays(config.lastSyncDate, today)
    });
  
  ELSE:
    const briefing = readBriefingMd(merchant);
    const lastUpdated = briefing.lastUpdatedDate;
    
    IF lastUpdated AND lastUpdated < 14 days ago:
      // Auto-proceed with lastUpdated as anchor
      results.withoutMetadata.push({
        name: merchant,
        lastSync: lastUpdated,
        daysSince: calculateDays(lastUpdated, today)
      });
    
    ELSE:
      // Too stale or no date - needs user input
      results.needsInput.push(merchant);
```

**User Communication:**

```markdown
🆕 First Sync Setup

Analyzing merchant folders...

✅ **Auto-Sync Ready ({count} merchants):**
Recent merchants with last-updated dates:
- Arsenal: Nov 14 → Syncing from Nov 14
- Riverford: Nov 17 → Syncing from Nov 17
- Fred Perry: Nov 17 → Syncing from Nov 17
... (proceeding automatically)

⚠️ **Need Lookback Period ({count} merchants):**
Stale merchants without recent timestamps:
- Pentland: Last updated Oct 24 (24 days ago)
- Beauty Bay: Last updated Sept 29 (49 days ago)

Options for stale merchants:
1. 7 days (quick catch-up)
2. 14 days (standard catch-up)
3. 30 days (comprehensive catch-up)
4. Skip these merchants for now

What lookback period for stale merchants? [Default: 14 days]
```

**Post-First-Sync:**
- All merchants now have sync metadata in config.md
- Future syncs fully automated
- No special handling needed

---

## 🔄 SYNC UPDATE WORKFLOW (Every Sync)

### Update Metadata After Successful Sync

```markdown
FOR EACH merchant that was synced:
  
  1. Open `merchants/{merchant}/raw-files/config.md`
  
  2. Update ## Sync History section:
  
  ## Sync History
  
  **Last Sync:** {CURRENT_TIMESTAMP}
  **Sync Type:** Incremental
  **Created:** {ORIGINAL_CREATE_DATE} (preserve)
  **Context Scraped:** {ORIGINAL_PERIOD} (preserve)
  
  **Sources (Last Sync):**
  - Gmail: {new_email_count} emails
  - Slack: {new_slack_count} messages
  - Drive: {new_drive_count} documents
  
  **Lookback Period:** {start_date} to {end_date}
  **Next sync will look for activity after {CURRENT_DATE}**
  
  3. Save file
```

**Result:**
- Every sync updates its own completion timestamp
- Next sync uses this timestamp automatically
- Accurate incremental syncs forever
- No duplication

---

## 🎯 MIGRATION PATH FOR EXISTING USERS

### For Users with Existing Merchants (No Metadata)

**Option 1: Automatic Migration (Recommended)**

When user runs first sync after pulling v8.2.0:

```
1. Detect merchants without sync metadata
2. Use briefing "Last Updated" dates as anchor (if < 14 days)
3. Execute sync with those anchors
4. Create sync metadata in all config.md files
5. Future syncs fully automated
```

**Option 2: Manual Migration Command**

Add special command: "initialize sync metadata"

```
Action:
1. Scan all merchants
2. For each merchant:
   - Read briefing last-updated date
   - Create sync metadata section in config.md
   - Set last_sync_date = briefing last-updated
   - Set sync_type = "Migration initialization"
3. Report: "Sync metadata created for {count} merchants"
4. Next "run the sync" works perfectly
```

**Recommendation:** Use Option 1 (automatic) - seamless UX

---

## 📝 ACCOUNT MANAGER AGENT UPDATES REQUIRED

### Section 1.1 (New Opportunity Creation)

**Add Step 7:**
```markdown
### STEP 7: Record Initial Sync Metadata

After Step 6 (Update Merchant Account Files):

1. Update `merchants/{name}/raw-files/config.md`
2. Add "## Sync History" section
3. Record:
   - Last Sync: {CURRENT_TIMESTAMP}
   - Sync Type: "Initial (12-month comprehensive scrape)"
   - Created: {CURRENT_DATE}
   - Sources: Gmail ({count}), Slack ({count}), Drive ({count})
4. This timestamp will be used for next incremental sync
```

### Section 11.3 (Sync Execution)

**Update Pre-Sync Check:**
```markdown
**Pre-Sync Check (MANDATORY):**
1. **Check sync metadata** in config.md (preferred)
2. **Fallback to file scan** if no metadata (legacy merchants)
3. **Calculate lookback period** automatically from metadata or files
4. **Skip merchants** created/synced today (no duplication)
5. **Build sync queue** with accurate lookback dates per merchant
6. **NO user confirmation** for standard incremental sync
```

### Section 11.6 (Post-Sync Updates)

**Add Metadata Update Step:**
```markdown
**5. Update Sync Metadata:**
   - Update config.md "## Sync History" section
   - Record current timestamp as last_sync_date
   - Update source counts
   - Save for next sync reference
```

---

## ✅ BENEFITS OF THIS SYSTEM

**For Individual Users:**
- ✅ No duplication when creating merchants
- ✅ Accurate incremental syncs based on actual last sync
- ✅ Clear sync history visibility in config.md
- ✅ First sync handles legacy merchants gracefully

**For Team (Multiple Users):**
- ✅ User-agnostic workflow (pull git repo → works immediately)
- ✅ Each user's merchants track their own sync history
- ✅ No cross-user interference (metadata is per-merchant, local)
- ✅ Consistent sync behavior across all users

**For Maintenance:**
- ✅ Single source of truth per merchant (config.md)
- ✅ Transparent sync history (visible to user)
- ✅ Easy debugging (check config.md sync section)
- ✅ No hidden state or external databases

---

## 🚀 IMPLEMENTATION PRIORITY

**Phase 1: Core Functionality (Immediate)**
1. ✅ Create merchant-sync-protocol.md (DONE)
2. ✅ Create SYNC-QUICK-REFERENCE.md (DONE)
3. ⏳ Update merchant-sync-protocol.md with metadata logic (NEEDED)
4. ⏳ Update Account Manager Section 1.1 with Step 7 (NEEDED)
5. ⏳ Update Account Manager Section 11.3 with metadata checks (NEEDED)

**Phase 2: Backward Compatibility (Next)**
6. ⏳ Add first-time sync detection and migration
7. ⏳ Test with legacy merchants (no metadata)
8. ⏳ Validate auto-migration workflow

**Phase 3: Enhancement (Optional)**
9. Add "initialize sync metadata" manual command
10. Add sync health check command
11. Add sync statistics dashboard

---

**End of Sync Metadata System Documentation**

*Next Step: Update merchant-sync-protocol.md and Account Manager agent with metadata integration*

