## Tasks (Cursor ↔ SE-NTRAL)

This folder stores **SE Assistant tasks as files** so they can be:
- Created by the assistant (during sync, transcript review, etc.)
- Created explicitly by you (“create a task …”)
- Synced to/from SE-NTRAL via the SE‑NTRAL sync workflow

### Storage choice (recommended)

**One file per task** (JSON) is the preferred storage model.

**Why**
- Avoids merge conflicts (single “tasks.json” becomes a hotspot).
- Enables cheap updates (editing one task doesn’t rewrite a huge file).
- Makes archiving easy (move a file instead of rewriting a giant list).
- Scales better with thousands of tasks over time.

### Folder layout (keeps the workspace tidy)

- `tasks/active/`  
  Active work (statuses: `todo`, `in-progress`, `blocked`)
- `tasks/archive/`  
  Completed and long-tail storage (statuses: `done`, `archived`) organized into time buckets

### Canonical file format

- **File type**: JSON
- **File name**: `{task_id}.json` (task id must be globally unique)
- **Schema**: `tasks/schema.json`

### Field mapping (mirrors SE-NTRAL)

Required / expected fields (some may be null or absent depending on origin):

- Core identity + ownership
  - `id` (string) — typically `task_<timestamp>` or `task_<timestamp>_<random>`
  - `owner` (string) — user email (SE‑NTRAL filters on this)
  - `ownerName` (string|null)
- Content
  - `title` (string)
  - `description` (string|null)
  - `merchant` (string|null)
- Workflow / state
  - `status` (string) — `todo` | `in-progress` | `blocked` | `done` | `archived`
- Dates / timestamps
  - `due_date` (number|null) — epoch ms
  - `created` (number|null) — epoch ms (Kanban-created)
  - `created_at` (number|null) — epoch ms (Dashboard-widget-created)
  - `updated` (number|null) — epoch ms
- Metadata (Kanban)
  - `priority` (string) — `P1` | `P2` | `P3` | `P4`
  - `labels` (string[]) — **SE-NTRAL predefined only:** `Urgent` | `Waiting` | `Follow-up` | `Meeting`
  - `links` (string[])
- Cursor-only / sync-required
  - `userAccepted` (boolean)

### "User Accepted" semantics

**`userAccepted` indicates whether the user has explicitly endorsed this task.**

| Scenario | `userAccepted` |
|----------|----------------|
| Auto-detected task (sync, transcript review) | `false` |
| Explicit user request ("create a task for X") | `true` |
| User confirms proposed task in chat ("yes, create that") | `true` |
| Task accepted/updated in SE‑NTRAL | `true` (via sync) |

**SE‑NTRAL actions that update this:**
- Accepting a task in SE-NTRAL UI → `userAccepted: true`
- Moving a task's status in SE-NTRAL → may update `userAccepted`
- Sync pulls the latest `userAccepted` state from SE-NTRAL

### Title conventions (Task creation)

When creating tasks, the goal is a title that’s **as short as possible** while still descriptive.

- **No merchant name in `title`**: the merchant is captured in the `merchant` field.
- **Prefer verb-first** titles with one primary action (put additional context into `description`).
- **Auto-strip merchant prefixes** if the user includes them in the title:
  - Remove leading `"<merchant>:"`, `"<merchant> -"`, `"<merchant> —"`, `"<merchant> |"` (including common variants like kebab-case vs spaced/cased).
- **Do not change** task `id` / filename formatting as part of title normalization.

### Example task file

```json
{
  "id": "task_1768800000000_ab12",
  "owner": "ben.homer@shopify.com",
  "ownerName": "Ben Homer",
  "title": "Confirm Netsuite integration constraints",
  "description": "Follow up with merchant on their SuiteTalk usage and auth model.",
  "merchant": "Acme",
  "status": "todo",
  "due_date": null,
  "created": 1768800000000,
  "created_at": null,
  "updated": 1768800000000,
  "priority": "P3",
  "labels": ["Follow-up"],
  "links": ["https://example.com/rfp.pdf"],
  "userAccepted": false
}
```

