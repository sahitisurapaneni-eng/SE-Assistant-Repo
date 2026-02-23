# Salesforce Write Operations Reference

**Purpose:** Bidirectional sync between local merchant files and Salesforce via Gumloop MCP. Ensures SE Next Steps and Launch Case Notes remain synchronized with Salesforce as the source of truth.

**MCP Required:** `gumloop-mcp-tools` (pre-configured in `mcp.json` and `personal-config.md`)

---

## 1. SE Next Steps Field Management

### Purpose
Bidirectional sync between local files and Salesforce via Gumloop webhook flows. Salesforce is the source of truth; local files maintain a READ-ONLY copy for reference.

### Core Workflow
1. **Read from Salesforce:** Always include `SE_Next_Steps__c` field in opportunity queries
2. **Update locally:** Store in `briefing-document.md` as READ-ONLY copy
3. **Write to Salesforce:** Via Gumloop validation protocol (see Section 2)
4. **Validate:** Re-query Salesforce after write to confirm update

### Reading Protocol

**SOQL Query Pattern:**
```sql
SELECT Id, Name, StageName, CloseDate, SE_Next_Steps__c 
FROM Opportunity 
WHERE Id = '[OPPORTUNITY_ID]' 
AND RecordType.Name = 'Sales'
```

**Always include `SE_Next_Steps__c`** in opportunity queries, even if not explicitly requested.

### Local Storage

**File:** `merchants/[name]/briefing-document.md`

**Format:** READ-ONLY section (Salesforce is source of truth)
```markdown
**SE Next Steps (Salesforce):**
Next Steps: [current actionable items - LIVING LINE, replace when complete]

[MMM D, YYYY]: [most recent merchant interaction]
[MMM D, YYYY]: [previous interaction]
[MMM D, YYYY]: [earlier interaction]

**Last Synced from Salesforce:** [Timestamp]
```

**Key Rules:**
- "Next Steps:" is a living line (replace entire line when action items change)
- Dated entries are reverse chronological (most recent at top)
- Date format: `MMM D, YYYY` (from `personal-config.md` → SALESFORCE FIELD FORMATTING RULES)
- Never modify this section directly — always sync from Salesforce

### Reference Formatting Rules

**See `personal-config.md` → SALESFORCE FIELD FORMATTING RULES** for:
- Chat display format (markdown for user validation)
- Salesforce push format (HTML for Gumloop execution)
- Date format specifications
- HTML structure details

---

## 2. Writing via Gumloop (MANDATORY Validation Protocol)

### Critical Requirement
**Before ANY Gumloop execution:** Display current → Display proposed → Request confirmation → Only execute after approval.

**Applies to ALL Gumloop operations:** SE Next Steps, Launch Case Notes, any field modifications.

### User Communication Template

**Single Update:**
```
[Account Manager] Salesforce Update Request

Current SE Next Steps:
[Display current value in markdown format]

Proposed Update:
[Display merged value in markdown format - MUST include all current entries + new entry]

New Entry:
[Display only the new entry being added]

Proceed with update? (yes/no)
```

**Batch Update:**
```
[Account Manager] Salesforce Batch Update Request

Merchants: [N] opportunities/cases

[For each merchant:]
Merchant: [name]
Current: [current value preview]
New Entry: [new entry]

Proceed with batch update? (yes/no)
```

### Complete Workflow

**Step 1: Pull Current Value**
- Query Salesforce for current `SE_Next_Steps__c` or `Description` field
- Parse HTML format into structured data
- Display in markdown format for user validation

**Step 2: Construct Merged Value**
- **CRITICAL:** Proposed value MUST contain ALL entries from current + new entry at top
- **INCORRECT:** Only new content (loses history!)
- **CORRECT:** All current entries + new entry prepended

**Step 3: Show Comparison**
- Display current value (markdown)
- Display proposed value (markdown)
- Highlight new entry being added
- Show entry count (current vs proposed)

**Step 4: Request Confirmation**
- Wait for explicit user approval
- Do NOT proceed without confirmation
- If rejected, abort and ask for clarification

**Step 5: Execute Gumloop Flow**
- Convert merged value to HTML format (single continuous string, no newlines)
- Construct webhook body (see format below)
- Call `mcp_gumloop-mcp-tools_start_flow` with flow ID and inputs

**Step 6: Wait & Validate**
- Wait 10 seconds after Gumloop execution
- Re-query Salesforce to fetch updated value
- Compare written value with expected value
- Report validation result

### Webhook Body Format

**Structure:**
```json
{
  "records": [
    {
      "record_id": "[SALESFORCE_RECORD_ID]",
      "se_next_steps_value": "[HTML_FORMATTED_VALUE]",
      "object_type": "Opportunity"
    }
  ]
}
```

**Key Requirements:**
- Always pass `records` as array (even for single updates)
- `se_next_steps_value` must be HTML (single continuous string, no newlines within HTML value)
- `object_type`: "Opportunity" for SE Next Steps, "Case" for Launch Case Notes
- Batch support: Multiple records in single webhook call

### Value Construction Pattern

**CORRECT Example:**
```
Current:
- Nov 3, 2025: Weekly touchbase cancelled
- Oct 29, 2025: Discussed timeline
- Oct 22, 2025: Initial meeting

New Entry:
- Nov 5, 2025: Follow-up call scheduled

Proposed (CORRECT):
- Nov 5, 2025: Follow-up call scheduled
- Nov 3, 2025: Weekly touchbase cancelled
- Oct 29, 2025: Discussed timeline
- Oct 22, 2025: Initial meeting
```

**INCORRECT Example:**
```
Proposed (INCORRECT - loses history):
- Nov 5, 2025: Follow-up call scheduled
```

### Step-by-Step Merge Process

1. **Fetch Current:** Query Salesforce, parse HTML into structured entries
2. **Identify New Entry:** Extract new entry from user input or meeting summary
3. **Construct Merged:** Prepend new entry to current entries list
4. **Validate:** Verify all current entries present in merged value
5. **Convert to HTML:** Transform merged markdown to HTML format
6. **Execute:** Send to Gumloop with validation

### HTML Format Conversion

**Input (Markdown):**
```markdown
**Next Steps:** Anatoli to ship API docs

- Nov 5, 2025: Follow-up call scheduled
- Nov 3, 2025: Weekly touchbase cancelled
```

**Output (HTML - single continuous string):**
```html
<p><strong>Next Steps:</strong> Anatoli to ship API docs</p><ul><li>Nov 5, 2025: Follow-up call scheduled</li><li>Nov 3, 2025: Weekly touchbase cancelled</li></ul>
```

**Critical:** No newlines within HTML value string. Single continuous string.

### Date Format
- Format: `MMM D, YYYY` (e.g., "Nov 5, 2025")
- Source: `personal-config.md` → SALESFORCE FIELD FORMATTING RULES
- Most recent at top (reverse chronological)

---

## 3. Launch Case Notes

### Overview
Same workflow as SE Next Steps with key differences in field, object, and flow configuration.

### Differences from SE Next Steps

| Aspect | SE Next Steps | Launch Case Notes |
|--------|---------------|-------------------|
| **Field** | `SE_Next_Steps__c` | `Description` |
| **Object** | `Opportunity` | `Case` |
| **Flow ID** | Index 0 from `GUMLOOP_SAVED_ITEM_IDS` | Index 1 from `GUMLOOP_SAVED_ITEM_IDS` |
| **Storage** | `briefing-document.md` | `raw-files/documents/launch-plan.md` |
| **Content Focus** | Merchant interactions, next steps | Launch progress, platform guidance, blockers |

### Reading SOQL Pattern

```sql
SELECT Id, CaseNumber, Description, Status, Health__c 
FROM Case 
WHERE Id = '[CASE_ID]' 
AND Type = 'Launch Services - Complimentary'
```

**Always include `Description`** field in Case queries.

### Local Storage

**File:** `merchants/[name]/raw-files/documents/launch-plan.md`

**Format:**
```markdown
**Launch Case Notes (Salesforce):**
Expected Launch Date: [MMM D, YYYY]

Launch Updates:
- [MMM D, YYYY]: [most recent launch update]
- [MMM D, YYYY]: [previous update]

**Last Synced from Salesforce:** [Timestamp]
```

### Content Focus

**Launch Case Notes should include:**
- Launch implementation progress (migration status, partner work, go-live prep)
- Platform guidance provided to partners/merchants
- Blockers and resolutions
- Expected Launch Date changes
- Go-live timeline adjustments

**Same validation protocol:** Fetch current → Merge → Show comparison → Confirm → Execute → Wait 10s → Validate

### Webhook Format (Launch Case)

```json
{
  "records": [
    {
      "record_id": "[CASE_ID]",
      "se_next_steps_value": "[HTML_FORMATTED_DESCRIPTION]",
      "object_type": "Case"
    }
  ]
}
```

**Note:** Field name in webhook is still `se_next_steps_value` (Gumloop flow handles field mapping).

---

## 4. Field Update Routing

### Auto-Detection Logic

**Decision Tree:**
1. Check query keywords
2. Check `merchant config.md` for Case ID and Opportunity ID presence
3. Ask user if ambiguous

### Keyword Detection

**Launch Case Keywords:**
- "launch case"
- "case notes"
- "launch notes"
- "post-sales"
- "case description"
- "launch update"

**SE Next Steps Keywords:**
- "se next steps"
- "opportunity"
- "next steps"
- "opp"
- "opportunity notes"

### Routing Logic

```
IF keyword matches Launch Case:
  → Check config.md for Case ID
  → IF Case ID exists: Route to Launch Case Notes
  → IF no Case ID: Ask user

IF keyword matches SE Next Steps:
  → Check config.md for Opportunity ID
  → IF Opportunity ID exists: Route to SE Next Steps
  → IF no Opportunity ID: Ask user

IF ambiguous (both keywords present OR no keywords):
  → Check config.md for both IDs
  → IF both exist: Ask user to clarify
  → IF only one exists: Route to that field
  → IF neither exists: Ask user
```

### Clarification Template

**When Ambiguous:**
```
[Account Manager] Field Update Clarification

Merchant: [name]

Found both Opportunity and Launch Case:
- Opportunity: [ID] - [Name]
- Launch Case: [Case Number] - [Status]

Which field should be updated?
1. SE Next Steps (Opportunity)
2. Launch Case Notes (Case)
3. Both

Please specify: [1/2/3]
```

### Config.md Check

**Read `merchants/[name]/raw-files/config.md`:**
- Look for `Opportunity ID:` or `Case ID:` fields
- Extract IDs for routing decision
- If IDs missing, prompt user for clarification

---

## 5. Integration & Best Practices

### New Opportunity Workflow

**When creating new merchant folder:**
1. Query Salesforce Opportunity with `SE_Next_Steps__c` field
2. Store initial value in `briefing-document.md` (READ-ONLY section)
3. Record sync timestamp
4. Set up Gumloop flow mapping (index 0 for SE Next Steps)

### New Launch Case Workflow

**When creating launch case:**
1. Query Salesforce Case with `Description` field
2. Create `launch-plan.md` with initial notes
3. Store in `raw-files/documents/launch-plan.md`
4. Link to existing opportunity context
5. Set up Gumloop flow mapping (index 1 for Launch Case Notes)

### Context Sync Integration

**During merchant sync:**
1. Refresh appropriate field from Salesforce (SE Next Steps or Launch Case Notes)
2. Compare with local copy
3. Flag discrepancies: "Local copy differs from Salesforce — sync required?"
4. Update local READ-ONLY copy if user confirms

### Post-Meeting Workflow

**After meeting transcript extraction:**
1. Auto-draft entry from meeting summary
2. Format: `[Date]: [TL;DR from meeting]`
3. Show proposed update (current + new entry)
4. Request user approval before writing to Salesforce
5. Execute Gumloop validation protocol

### Critical Rules

**Always Validate Writes:**
- Wait 10 seconds after Gumloop execution
- Re-query Salesforce to confirm update
- Compare written value with expected value
- Report validation result

**Salesforce is Source of Truth:**
- Local files are READ-ONLY copies
- Never modify local copy without syncing from Salesforce first
- Always include sync timestamp in local files

**Only Sync Merchant-Facing Activities:**
- Real merchant interactions (meetings, emails, decisions)
- Actionable next steps
- Launch progress updates
- Do NOT sync: Internal notes, competitive analysis, SE-only context

**Gumloop MCP Configuration:**
- Pre-configured in `mcp.json` and `personal-config.md`
- Flow IDs stored in `GUMLOOP_SAVED_ITEM_IDS` array
- Index 0: SE Next Steps flow
- Index 1: Launch Case Notes flow
- Always verify configuration before execution

### Error Handling

**Gumloop Execution Failures:**
- If 403 error: Check Gumloop authentication (separate from MCP config)
- If flow not found: Verify flow ID in `mcp.json`
- If validation fails: Re-query Salesforce, compare values, report discrepancy

**Salesforce Query Failures:**
- If field missing: Check field API name (`SE_Next_Steps__c` vs `SE_Next_Steps`)
- If record not found: Verify record ID in `config.md`
- If access denied: Check Salesforce permissions

**Merge Failures:**
- If current value empty: Treat as new field (no merge needed)
- If HTML parsing fails: Use raw HTML value, log warning
- If date format invalid: Use current date, log warning

---

## Quick Reference

### Flow IDs
- **SE Next Steps:** `GUMLOOP_SAVED_ITEM_IDS[0]` (index 0)
- **Launch Case Notes:** `GUMLOOP_SAVED_ITEM_IDS[1]` (index 1)

### Field Names
- **SE Next Steps:** `SE_Next_Steps__c` (Opportunity)
- **Launch Case Notes:** `Description` (Case)

### Object Types
- **SE Next Steps:** `Opportunity`
- **Launch Case Notes:** `Case`

### Date Format
- `MMM D, YYYY` (e.g., "Nov 5, 2025")
- Source: `personal-config.md` → SALESFORCE FIELD FORMATTING RULES

### Validation Protocol
1. Fetch current
2. Construct merged (current + new)
3. Show comparison
4. Request confirmation
5. Execute Gumloop
6. Wait 10s
7. Validate (re-query Salesforce)

---

**Version:** 1.0.0 — Extracted from account-manager.mdc sections 15.1-15.6  
**Last Updated:** February 9, 2026
