## Task Sync Protocol (Cursor ↔ SE-NTRAL)

### Scope

This protocol defines how SE Assistant should **store tasks locally** (in `tasks/`) and how task state should be **reconciled** during a sync with SE‑NTRAL.

**Integration:** This protocol is invoked by `merchant-sync-protocol.md` (Section 6.1.1) during every sync. When actionable items are discovered in synced content, tasks are created following the rules below.

### Data model (mirrors SE‑NTRAL)

Local task files mirror the SE‑NTRAL task attributes:
- Identity/ownership: `id`, `owner`, `ownerName`
- Content: `title`, `description`, `merchant`
- State: `status`
- Time: `due_date`, `created`, `created_at`, `updated`
- Metadata: `priority`, `labels`, `links`
- Cursor-only: `userAccepted` (boolean)

Canonical schema: `tasks/schema.json`

### Local storage rules

- If `tasks/` (or its subfolders) do not exist at runtime, **create them on-demand** before writing any task files:
  - `tasks/active/`
  - `tasks/archive/`
- One file per task (JSON): `tasks/active/<task_id>.json`
- When `status` becomes `done` or `archived`, move the file to: `tasks/archive/YYYY/MM/<task_id>.json`
- A task's **canonical identity** is its `id` (file location is non-canonical and may change over time).

### Task creation rules

**`userAccepted` logic:**
- **Auto-detected tasks** (sync, transcript review, action item detection) → `userAccepted: false`
- **Explicit user request** ("create a task for X", "add a task to...") → `userAccepted: true`
- **User confirms proposed task in chat** ("yes, create that", "go ahead") → `userAccepted: true`

The purpose of `userAccepted` is to distinguish tasks the user has explicitly endorsed vs tasks the assistant proposed that still need user buy-in.

### Automatic Task Detection Protocol (MANDATORY)

**During ANY SE Assistant task completion, scan for explicit action items and create tasks automatically.**

#### Detection Patterns (Create task when found)
- **Explicit assignment:** `"[Name] to [action]"`, `"[Name] will [action]"`, `"Action: [Name] - [action]"`
- **Deadline mentions:** `"[action] by [date]"`, `"[action] before [milestone]"`
- **Follow-up indicators:** `"Follow up on [topic]"`, `"Confirm [item] with [person]"`
- **Blockers:** `"Waiting on [item]"`, `"Blocked by [issue]"`
- **Commitments:** `"We agreed to [action]"`, `"Next step: [action]"`
- **Outstanding actions:** Checklist items with `- [ ]` pattern assigned to current user

#### Task Creation from Detected Actions
1. **Assign to current user** by default (from `personal-config.md`)
2. **Set `userAccepted: false`** (auto-detected tasks need user confirmation)
3. **Extract merchant** from context if operating within merchant folder
4. **Use verb-first, short titles** (move detail to description)
5. **Include source reference** in description: `"Source: [file:line] or [meeting/email reference]"`
6. **Set priority** based on urgency indicators:
   - Contains "urgent", "critical", "ASAP", "today" → P1
   - Contains "this week", "soon" → P2
   - Contains "when possible", "eventually" → P4
   - Default → P3
7. **Set labels** using ONLY SE-NTRAL predefined values:
   - `Urgent` — time-critical, needs immediate action
   - `Waiting` — blocked on external input/response
   - `Follow-up` — requires follow-up action with merchant/stakeholder
   - `Meeting` — related to a scheduled meeting or call
   - Apply based on context (multiple labels allowed, but only from this list)

#### Example Detection
```
Input (from meeting notes):
"Ben to follow up with merchant on NetSuite integration by Friday"

Output task:
{
  "id": "task_[timestamp]_[random]",
  "owner": "ben.homer@shopify.com",
  "title": "Follow up on NetSuite integration",
  "description": "Source: merchants/acme/raw-files/meeting-notes/2026-01-21-discovery.md",
  "merchant": "acme",
  "status": "todo",
  "due_date": [Friday epoch ms],
  "priority": "P2",
  "userAccepted": false
}
```

**Title normalization (required):**
- **Do not include the merchant name in `title`** — the merchant is captured in the `merchant` field.
- **Aim for the shortest possible title** while still descriptive:
  - Prefer a **verb-first action** + key object (keep it to one primary action).
  - Move secondary actions/context into `description`.
- **Auto-strip merchant prefixes if the user includes them**:
  - Remove leading patterns like: `"<merchant>:"`, `"<merchant> -"`, `"<merchant> —"`, `"<merchant> |"`.
  - Also remove common variants (kebab-case vs spaced/cased), e.g. `vision-healthcare`, `Vision Healthcare`.
- **Do not change `id` or filenames** as part of title normalization.

**Examples:**
- Bad: `Monocle: migrate/clean briefing-document content from legacy overview files`
  - Good: `Migrate briefing content`
- Bad: `Vision Healthcare: prep checkout customization solutions + review requirements`
  - Good: `Prep checkout customization options`

**Acceptance flow:**
- Users accept tasks in **SE‑NTRAL** (which sets `userAccepted → true`) and may also update task status/details there.
- During a sync, SE Assistant reconciles local task files from SE‑NTRAL (see "Reconciliation / merge rules" below).

### SE‑NTRAL MCP usage notes (read-only guardrail)

**Goal:** Show tasks for a specific user (by email) from Quick DB `user_tasks`.

**Workflow (must follow):**
1. Discover collections
   - Call `user-se-ntral-list_collections` and confirm `user_tasks` exists.
2. Fetch recent tasks
   - Call `user-se-ntral-query_collection` with:
     - `collection: "user_tasks"`
     - `sort: "-updated"` (fallback to `-created` or `-created_at` if needed)
     - `limit: 50` (paginate using `offset: 0, 50, 100, ...`)
3. Filter to a user
   - Filter client-side: `owner === "<target_email>"`
4. Present results
   - Summarize counts by `status`
   - List tasks with: `id`, `title`, `status`, `merchant`, `due_date`, `priority`, `updated` (+ `created`/`created_at` when present)
5. Deep dive (optional)
   - Use `user-se-ntral-get_object` by `id` to retrieve full task details

**Guardrails:**
- Read-only: do not create/update/delete tasks unless explicitly asked.
- Some tasks use `created` (Kanban) while others use `created_at` (Dashboard widget); check both.

### Reconciliation / merge rules (during sync)

During sync, SE Assistant should pull SE‑NTRAL tasks and reconcile them with local `tasks/` files.

#### Authoritative fields
- If SE‑NTRAL shows a newer `updated` timestamp than the local file, treat SE‑NTRAL as authoritative for:
  - `status`
  - `userAccepted`
  - and any other fields that differ (safe default: overwrite the whole record except for local-only fields if any are later introduced under a dedicated `cursor` namespace)

#### Conflict resolution
- If both sides have `updated` timestamps:
  - Choose the record with the **higher** `updated` epoch ms.
- If one side is missing `updated`:
  - Prefer the side with a present `updated`
  - Otherwise fallback to `created`/`created_at` where available

#### File placement after merge
- After applying the merged record:
  - If `status` in (`todo`, `in-progress`, `blocked`) → ensure file lives under `tasks/active/`
  - If `status` in (`done`, `archived`) → move to `tasks/archive/YYYY/MM/` (bucket by `updated` if present; otherwise by current date)

---

### Integration with Merchant Sync (MANDATORY)

**Task sync is part of the merchant sync workflow.** When user runs "run the sync", task reconciliation happens automatically.

#### Sync Execution Steps

1. **Query SE-NTRAL tasks:**
   ```javascript
   mcp_se-ntral_query_collection({
     collection: "user_tasks",
     filter: { owner: "{user_email_from_personal-config}" },
     sort: "-updated",
     limit: 100
   })
   ```

2. **Reconcile each SE-NTRAL task:**
   - If task exists locally AND SE-NTRAL has newer `updated` → overwrite local with SE-NTRAL
   - If task exists locally AND local has newer `updated` → keep local (SE-NTRAL will sync on next user action)
   - If task exists in SE-NTRAL but NOT locally → create local file in `tasks/active/`
   - If task exists locally but NOT in SE-NTRAL → keep local (created offline, not yet synced)

3. **Update task file locations:**
   - `status` in (todo, in-progress, blocked) → `tasks/active/`
   - `status` in (done, archived) → `tasks/archive/YYYY/MM/`

4. **Report in sync summary:**
   ```
   📋 Tasks Synced:
   - Pulled: {N} tasks from SE-NTRAL
   - Updated: {N} local tasks with SE-NTRAL changes
   - Created: {N} new local task files
   - Unchanged: {N} tasks
   ```

#### Task Sync Timing
- **Always:** Part of "run the sync" / merchant sync
- **On demand:** User can request "sync tasks" separately

---

### Open question (future)

This repo currently documents **pull + reconcile** behavior. "Push" (upserting Cursor tasks into SE‑NTRAL via MCP) is intentionally out of scope unless SE‑NTRAL provides write endpoints/tools.
