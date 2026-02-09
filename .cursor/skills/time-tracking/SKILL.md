# Time Tracking Skill

**Purpose:** Track billable time from Google Calendar events, store in JSONL format, and generate reports for billing and capacity planning.

**Role guard:** PS-only skill. If user role is `SE`, respond: "Time tracking is a Professional Services workflow for billable engagement hours. As an SE, your time allocation is tracked via the prioritization skill instead."

**Triggers:** "track time", "record hours", "time summary", "billable hours", "time report", "log my time", "how much time have I spent on"

**Requires:** `gworkspace-mcp` (Google Calendar access)

---

## Calendar Event Format

Time tracking reads Google Calendar events that follow this labeling pattern:

```
[Client Name] | [Task Description]
```

Examples:
- `DUER | Theme architecture review`
- `Seasalt | Discovery call prep`
- `Acme Corp | CRO diagnostic research`

Events without the `|` separator are skipped (they're meetings, not tracked work).

---

## Workflow

### Record Time ("track time", "record hours", "log my time")

#### Step 1: Read Calendar Events
1. Query Google Calendar via `gworkspace-mcp` for recent events (default: last 7 days)
2. If user specifies a date range, use that instead
3. Filter for events matching the `[Client] | [Task]` pattern

#### Step 2: Parse Events
For each matching event, extract:
- `event_id`: Google Calendar unique identifier (for deduplication)
- `client`: Merchant display name (before the `|`)
- `task`: Task description (after the `|`)
- `date`: Event date (YYYY-MM-DD)
- `duration_hours`: Actual calendar duration in hours
- `task_hours`: Rounded to nearest 15-minute increment (0.25, 0.5, 0.75, 1.0, etc.)

#### Step 3: Deduplication Check
1. Read existing records from `tasks/time-records.jsonl` (if exists)
2. Check `event_id` against existing records
3. Skip any events already recorded
4. Report: "X new entries found, Y already recorded"

#### Step 4: Append New Records
Append new entries to `tasks/time-records.jsonl` in JSONL format (one JSON object per line):

```json
{"event_id": "abc123", "client": "DUER", "task": "Theme architecture review", "date": "2026-02-09", "duration_hours": 1.5, "task_hours": 1.5, "activity": "Theme architecture review and documentation", "recorded_at": "2026-02-09T10:30:00Z"}
```

#### Step 5: Confirm
Report summary of newly recorded entries with totals.

---

### Generate Report ("time summary", "time report", "billable hours")

#### Step 1: Determine Scope
- **By merchant**: "time report for DUER" → filter by client
- **By date range**: "time report for January" → filter by date
- **All**: "time summary" → all records
- **Default**: Current month if no scope specified

#### Step 2: Read Records
Read `tasks/time-records.jsonl` and filter based on scope.

#### Step 3: Generate Summary

**Standard report format:**

```markdown
# Time Report: [Scope]
**Period:** [Date range]
**Generated:** [Timestamp]

## Summary by Merchant
| Merchant | Hours | Entries |
|---|---|---|
| DUER | 24.5 | 12 |
| Seasalt | 16.0 | 8 |
| **Total** | **40.5** | **20** |

## Detailed Entries
### DUER
| Date | Task | Hours |
|---|---|---|
| 2026-02-03 | Theme architecture review | 2.0 |
| 2026-02-04 | Discovery call prep | 1.5 |
...
```

#### Step 4: Save Report
Save to `tasks/time-report-[scope]-[date].md`

---

## JSONL Data Schema

Each line in `tasks/time-records.jsonl` is a JSON object with these fields:

| Field | Type | Description |
|---|---|---|
| `event_id` | string | Google Calendar event ID (deduplication key) |
| `client` | string | Merchant display name |
| `task` | string | Task description from calendar |
| `date` | string | Event date (YYYY-MM-DD) |
| `duration_hours` | number | Actual calendar duration |
| `task_hours` | number | Rounded to 15-min increments |
| `activity` | string | Work summary (<=25 words) |
| `recorded_at` | string | ISO timestamp when recorded |

---

## Rounding Logic

Calendar durations are rounded to the nearest 15-minute increment for billing:
- 0-7 min → 0 (skip)
- 8-22 min → 0.25
- 23-37 min → 0.5
- 38-52 min → 0.75
- 53-67 min → 1.0
- And so on...

---

## Error Handling

- **No matching events**: "No calendar events found matching the [Client] | [Task] pattern in the specified period. Make sure your calendar events use the format: [Client Name] | [Task Description]"
- **JSONL file missing**: Create new file on first run
- **Parse errors**: Skip malformed entries, report count of skipped items
- **MCP unavailable**: Suggest troubleshooting skill
