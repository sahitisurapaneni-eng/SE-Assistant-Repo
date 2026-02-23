# Personal Context Configuration (LLM-Optimized) - TEMPLATE

**Owner:** [Your Name]  
**Role:** [Your Role]  
**Last Updated:** [Date]  
**Version:** 2.0 (Optimized for LLM parsing)

---

## 🔑 IDENTITY & CONTEXT (Facts)

### Salesforce Identity
```yaml
email: [your.email@shopify.com]
salesforce_user_id: [Get from: @revenue-mcp SELECT Id, Email FROM User WHERE Email = 'your.email@shopify.com']
role: Solutions Engineer
region: [AMER, EMEA, or APAC]     # Used for technical assessment template selection
segment: [enterprise, mid-market, smb, or retail]  # Used for template selection
```

**Critical for queries:** Always filter `OpportunityTeamMember` by `UserId = '[YOUR_USER_ID]'`

### SE Compensation Model (2026)
```yaml
model: billed_revenue_team_target
revenue_share: 3_year
incentivizes: [team_collaboration, long_term_merchant_success, unified_d2c_retail]
previous_model: individual_quota_booked_revenue (pre-Jan-2026)
```

### Current Quarter
```yaml
quarter: [Q# YYYY, e.g., Q4 2025]
start_date: [YYYY-MM-DD, e.g., 2025-10-01]
end_date: [YYYY-MM-DD, e.g., 2025-12-31]
```

**Shopify Fiscal Quarters:**
- Q1: Jan 1 - Mar 31
- Q2: Apr 1 - Jun 30
- Q3: Jul 1 - Sep 30
- Q4: Oct 1 - Dec 31

### Google Drive (Optional)
```yaml
opportunities_folder: [e.g., "Your Name SE - Opportunities"]
folder_id: [Get from Drive search]
structure: "[Opportunity Name]/" subfolder per opportunity
```

### Account Executives
```yaml
primary_ae_1: [Full Name of AE 1]
primary_ae_2: [Full Name of AE 2, or remove if N/A]
```

### Work Schedule
```yaml
timezone: [e.g., EDT, PST, GMT]
typical_hours: [e.g., 9am-5pm]
work_location: [e.g., Home (Monday-Friday), Hybrid, Office]
```

---

## 📋 CALENDAR MANAGEMENT RULES (Default Settings)

**Note:** These are RECOMMENDED defaults. Customize during setup or update later if needed.

### 🚨 HARD BOUNDARIES (Never Violate Without Explicit Permission)

| Rule ID | Condition | Action | Parameters |
|---------|-----------|--------|------------|
| **HB-1** | Meeting scheduled before work hours | **FLAG** as boundary violation + suggest reschedule | `time < 09:00` |
| **HB-2** | Meeting scheduled after work hours | **FLAG** as boundary violation + suggest reschedule | `time > 17:00` |
| **HB-3** | Meeting scheduled over morning prep block | **FLAG** as critical violation + **NEVER** suggest this time | `09:00-10:00 every weekday` |
| **HB-4** | Attempting to schedule over "Focus time" blocks | **PROTECT** + treat as unavailable time | `event.title contains "Focus time"` |

**Default Work Hours:** 9am-5pm  
**Default Morning Prep Block:** 9-10am (optional - can be disabled)

---

### 🎯 STRONG PREFERENCES (Enforce Unless Critical Need)

| Rule ID | Condition | Action | Parameters |
|---------|-----------|--------|------------|
| **SP-1** | Meeting during lunch hour | **FLAG** as suboptimal + suggest alternative | `12:00-13:00` |
| **SP-2** | Tentative optional meeting | **IGNORE** in meeting count + assume NOT attending | `event.responseStatus == "tentative" AND event.title contains ["L&L", "Office Hours", "Optional"]` |
| **SP-3** | Missing prep block before critical demo | **FLAG** + suggest adding prep block | If `demo_duration >= 60min` and no buffer >= 30min before |
| **SP-4** | Back-to-back meetings exceeding threshold | **WARN** + suggest break | If continuous meetings > 120min |
| **SP-5** | Recurring merchant touchbase | **PROTECT** + never suggest rescheduling | `event.summary contains ["Weekly Touch base", "Weekly sync", etc.]` |

**Default Lunch:** 12-1pm  
**Default Meeting Threshold:** 2 hours continuous

---

### 💡 NICE-TO-HAVE (Suggestions, Not Requirements)

| Rule ID | Condition | Action | Parameters |
|---------|-----------|--------|------------|
| **NH-1** | Multiple merchant meetings in one day | **NOTE** heavy meeting load | Count meetings with external attendees >= 4 |
| **NH-2** | Total meeting hours exceeds threshold | **WARN** + suggest declining optional meetings | Sum meeting duration >= 360min (6 hours) |
| **NH-3** | Protected recurring block has meetings | **FLAG** as flex-but-suboptimal + suggest alternatives | `day == "Friday" AND time == 14:00-16:00` (L&D Time) |
| **NH-4** | Weekly ritual disrupted | **FLAG** + note disrupts important routine | `day == "Friday" AND time == 16:00-17:00` (Planning) |

**Default Thresholds:**
- Heavy meeting day: 4+ merchant meetings
- Maximum meeting hours: 6 hours/day
- Protected Friday blocks: 2-4pm (L&D), 4-5pm (Planning)

**Customization Notes:**
- All times are in your local timezone (set in Work Schedule section)
- Adjust thresholds based on your capacity and role
- Remove optional rules (HB-3, NH-3, NH-4) if not applicable
- Add your own protected time blocks as needed

---

## 🧠 TIME BLOCKING INTERPRETATION

### Calendar Event Classification

```yaml
# Events that are NOT meetings (don't count in meeting load)
protected_time_blocks:
  - title_contains: ["Focus time", "demo prep", "Block", "Planning", "L&D Time", "[YOUR_BLOCK_NAMES]"]
  - treatment: PROTECTED (treat as unavailable, don't count as meetings)
  
# Meetings to ignore (assume NOT attending)
ignored_meetings:
  - responseStatus: "declined"
  - responseStatus: "tentative" AND title_contains: ["L&L", "Office Hours", "Optional", "[YOUR_OPTIONAL_KEYWORDS]"]
  
# Merchant meetings (count toward meeting load)
merchant_meetings:
  - has_external_attendees: true
  - OR title_contains: [merchant_name, "Demo", "Discovery", "Touch base"]
  
# Internal meetings (lower priority)
internal_meetings:
  - all_attendees_domain: "shopify.com"
```

---

## 🤖 LLM EXECUTION INSTRUCTIONS

### Priority Update Workflow

```
STEP 1: Query Google Calendar
  - time_range: current_week + next_week (7-14 days)
  - include_attendees: true
  - max_results: 100

STEP 2: Classify Events
  - Separate: protected_time_blocks vs meetings vs ignored
  - Categorize meetings: merchant vs internal
  - Extract: Focus time blocks, demo prep blocks, recurring blocks

STEP 3: Apply Rules (in order)
  a) Check HARD BOUNDARIES (HB-1 through HB-4)
     - Flag ALL violations
  b) Check STRONG PREFERENCES (SP-1 through SP-5)
     - Flag violations with severity
  c) Check NICE-TO-HAVE (NH-1 through NH-4)
     - Note patterns, provide suggestions

STEP 4: Calculate Metrics
  - merchant_meeting_count (per day)
  - total_meeting_hours (per day, excluding protected blocks)
  - missing_prep_blocks (count and list)

STEP 5: Generate Output
  - Priority-ranked calendar analysis by day
  - Specific actionable suggestions with Rule IDs
  - Meeting load warnings with thresholds
  - Boundary violations with severity levels
```

### Example Output Format

```markdown
## [Day of Week] - Calendar Analysis

**Metrics:**
- Merchant meetings: X (✅/⚠️ NH-1: threshold status)
- Total meeting hours: X (✅/⚠️ Under/over threshold)
- Protected time: X hours (Focus blocks)
- Missing prep blocks: X

**Rule Violations:**
- ⚠️ [RULE-ID]: [Description of violation]
  - Action: [Specific suggestion]

**Suggestions:**
- 💡 [RULE-ID]: [Pattern or concern]
  - Suggestion: [Specific action]
```

---

## 📊 QUERY PATTERNS

### Salesforce Launch Case Query Template (Post-Sales)
```soql
SELECT 
  Id,
  CaseNumber,
  Subject,
  Status,
  Health__c,
  Type,
  RecordType.Name,
  AccountId,
  Account.Name,
  CreatedDate,
  LastModifiedDate,
  ClosedDate
FROM Case
WHERE RecordType.Name = 'Launch'
  AND OwnerId = '[YOUR_SALESFORCE_USER_ID]'
  AND IsClosed = false
ORDER BY 
  CASE Health__c 
    WHEN 'Red' THEN 1 
    WHEN 'Yellow' THEN 2 
    WHEN 'Green' THEN 3 
    ELSE 4 
  END,
  Status,
  CreatedDate DESC
```

**Common Case Statuses:**
- Awaiting Handover, Explore, Build, Test, Launch, On Hold, Closed

**Health Status (Implementation Progress):**
- Red: Stalled/blocked, needs immediate attention
- Yellow: At risk, monitor closely
- Green: On track

**Note:** No date filter on Launch Cases (continuous work). Prioritize by Health first.

**Case Types:**
- Launch Services - Complimentary
- Launch Services - Paid
- Implementation Advisory

### Calendar Query Template
```javascript
mcp_gworkspace_calendar_events({
  calendar_id: "primary",
  time_min: "YYYY-MM-DDT00:00:00Z",
  time_max: "YYYY-MM-DDT23:59:59Z",
  max_results: 100,
  include_attendees: true
})
```

---

## ✅ SETUP CHECKLIST

After copying this template to `personal-config.md`:

### 🚨 Critical (Required)
- [ ] Set Salesforce User ID
- [ ] Set current quarter dates
- [ ] Set timezone and typical work hours
- [ ] Define hard boundaries (HB-1, HB-2, HB-3)
- [ ] Replace [YOUR_*] placeholders in rules

### ⭐ Important (Recommended)
- [ ] Add primary AE names
- [ ] Set Google Drive folder ID
- [ ] Customize meeting thresholds (NH-2, NH-3, NH-5)
- [ ] Define protected time block names
- [ ] Set energy patterns (NH-4, NH-5)

### 💡 Optional (Nice to Have)
- [ ] Add recurring merchant touchbase keywords (SP-6)
- [ ] Customize ignored meeting keywords
- [ ] Add weekly ritual blocks (NH-7)
- [ ] Adjust cognitive load rules based on your needs

---

## 🎯 QUERY DISAMBIGUATION RULES (AI Response Optimization)

### Decision Logic

```
IF temporal reference (today/tomorrow/this week):
  → Calendar First → Add Opportunity + Case context to meetings
  
ELSE IF deal/pipeline terms (focus/pipeline/quarter):
  → Salesforce First (Opportunities + Cases) → Add calendar touchpoints if relevant
  
ELSE IF launch/post-sales terms (launch/implementation/go-live):
  → Salesforce Cases First → Show Launch Case work separately
  
ELSE IF ambiguous:
  → <7 days: Calendar-first
  → 7+ days: Deal-first (both Opps + Cases)
```

### Output Separation Rule

**CRITICAL:** When showing work priorities, ALWAYS separate into two sections:

1. **Pre-Sales Work** (Opportunities)
   - Deal prioritization
   - Discovery/scoping work
   - Technical assessments

2. **Post-Sales Work** (Launch Cases)
   - Implementation advisory
   - Launch readiness
   - Milestone checkpoints

**NEVER blend sales and launch work in the same section.**

---

### Response Type Matrix

| Query Pattern | Timeframe | Primary Source | Response Format |
|--------------|-----------|----------------|-----------------|
| **"today"** / **"tomorrow"** | 0-1 days | Calendar + Salesforce (meetings only) | Daily schedule with deal flags (🔥/🟡/👀) |
| **"this week"** | 2-7 days | Calendar + Salesforce (meetings only) | Week view + Top 3 deal actions |
| **"next week"** | 8-14 days | Calendar + Salesforce (all active) | Hybrid: meetings + tier list |
| **"this month"** / **"quarter"** | 15+ days | Salesforce + Calendar (key dates) | Full tier prioritization |
| **"what should I focus on"** | Context-dependent | Salesforce → Calendar (this week) | Tier 1 deals + urgent meetings |
| **"prep me for [merchant]"** | Pre-meeting | Merchant files → Salesforce → Calendar | Briefing doc + deal status |

**Key triggers:**
- Calendar-first: "schedule", "meetings", "booked", "free time"
- Deal-first: "pipeline", "forecast", "quota", "close", "committed", "at risk"
- Hybrid: "priorities for [timeframe]", "what's important", "game plan"

---

### Edge Cases

| Scenario | Behavior |
|----------|----------|
| Empty calendar | Show deal priorities + note "Focus time for [Top 3 deals]" |
| No active deals | Show calendar only + note "Pipeline building mode" |
| Ambiguous timeframe ("soon") | Default to next 7 days (calendar-first) |
| "What should I do NOW?" | Next meeting (if <2hrs away) OR Top Tier 1 action |

---

### Response Requirements

**Every priority/schedule response MUST include:**
1. **TL;DR** - 1-2 sentences summarizing key info
2. **Flag urgent items** - Closing this week (⚡), At risk (⚠️)
3. **Deal tier emojis** - 🔥 Tier 1, 🟡 Tier 2, 👀 Tier 3 (when showing deals)
4. **Actionable next steps** - Specific actions, not generic advice

---

## 📝 SALESFORCE FIELD FORMATTING RULES (Default)

**Note:** These are the DEFAULT formats used by SE Assistant. Customize during setup or update later if needed.

### SE Next Steps Field (Rich Text)

**Field Type:** Rich Text  
**Field Name:** SE_Next_Steps__c

**CRITICAL:** Salesforce rich text fields require HTML formatting for proper display and persistence.

---

#### Chat Display Format (User Validation)

**Use markdown for readability when showing to user:**
```markdown
**Next Steps:** [Current actionable items]

- Nov 3, 2025: [Most recent merchant interaction]
- Oct 29, 2025: [Previous interaction]
- Oct 22, 2025: [Earlier interaction]
```

**Example:**
```markdown
**Next Steps:** Anatoli to ship API docs first week of Nov; SDG to deliver SOW within 24-48hrs

- Nov 3, 2025: Weekly touchbase cancelled by O'Neal. Chris (CTO) back from paternity leave
- Oct 29, 2025: Weekly touchbase - discussed resource constraints and timeline adjustments
- Oct 22, 2025: Meeting conflicts due to executive team peak priorities
```

---

#### Salesforce Push Format (Gumloop Execution)

**Convert to HTML before sending to Gumloop (single continuous string, no newlines):**
```html
<p><strong>Next Steps:</strong> [Current actionable items]</p>
<ul>
<li>MMM D, YYYY: [Most recent merchant interaction]</li>
<li>MMM D, YYYY: [Previous interaction]</li>
<li>MMM D, YYYY: [Earlier interaction]</li>
</ul>
```

**Example:**
```html
<p><strong>Next Steps:</strong> Anatoli to ship API docs first week of Nov; SDG to deliver SOW within 24-48hrs</p>
<ul>
<li>Nov 3, 2025: Weekly touchbase cancelled by O'Neal. Chris (CTO) back from paternity leave</li>
<li>Oct 29, 2025: Weekly touchbase - discussed resource constraints and timeline adjustments</li>
<li>Oct 22, 2025: Meeting conflicts due to executive team peak priorities</li>
</ul>
```

**HTML Structure Details:**
- `<p><strong>Next Steps:</strong> ...</p>` - Header with current action items (bold "Next Steps:")
- `<ul>` - Unordered list wrapper for chronological entries
- `<li>MMM D, YYYY: Update text</li>` - Individual date entries as list items
- Most recent entries at top (reverse chronological)
- Date format: `MMM D, YYYY` (e.g., Nov 3, 2025)

---

### Launch Case Notes (Case Description Field)

**Field Type:** Rich Text  
**Field Name:** Description (on Case object)

**Same HTML structure as SE Next Steps:**

**Chat Display:**
```markdown
**Expected Launch Date:** MMM D, YYYY

**Launch Updates:**
- Nov 3, 2025: Migration status update
- Oct 29, 2025: Implementation progress
```

**Salesforce Push:**
```html
<p><strong>Expected Launch Date:</strong> MMM D, YYYY</p>
<p><strong>Launch Updates:</strong></p>
<ul>
<li>Nov 3, 2025: Migration status update</li>
<li>Oct 29, 2025: Implementation progress</li>
</ul>
```

**Content Focus:**
- Launch implementation progress (migration, partner work, go-live prep)
- Platform guidance provided to partners/merchants
- Blockers and resolutions
- Expected Launch Date changes

---

### Customization Notes

**If you want different formatting:**
- Customize during setup (Step 8.4)
- Or update later: Copy this section to your personal-config.md and modify
- Keep HTML structure valid for Salesforce rich text fields
- Maintain consistency between Chat Display and Salesforce Push formats

---

## 🔧 GUMLOOP CONFIGURATION

**Source of Truth:** `~/.cursor/mcp.json` → Always check mcp.json first for credentials

```yaml
# Current config from mcp.json:
api_key: [Your Gumloop API Key]
user_id: [Your Gumloop User ID]
saved_item_ids: [Flow ID 1, Flow ID 2]  # Comma-separated list
use_webhook_auth: true

# Flow mapping:
gumloop_flows:
  se_next_steps: "6XyrReHhKyXrvLDaaTPNcF"  # Opportunity updates (index 0)
  launch_case_notes: "<NEW_FLOW_ID>"        # Launch Case updates (index 1)
```

**Verify current credentials:**
```bash
cat ~/.cursor/mcp.json | grep -A 10 "gumloop-mcp-tools"
```

---

## 🔒 Privacy Note

This file contains personal work context. It's in `.gitignore` by default.
