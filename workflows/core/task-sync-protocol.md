## Task Sync Protocol (Cursor ↔ SE-NTRAL)

### Scope

This protocol defines how SE Assistant should **store tasks locally** (in `tasks/`) and how task state should be **reconciled** during a sync with SE‑NTRAL.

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
- A task’s **canonical identity** is its `id` (file location is non-canonical and may change over time).

### Task creation rules

- Whenever the SE Assistant creates a task (for any reason, including explicit user requests), create the task with:
  - `userAccepted: false`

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
- During a sync, SE Assistant reconciles local task files from SE‑NTRAL (see “Reconciliation / merge rules” below).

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

### Open question (future)

This repo currently documents **pull + reconcile** behavior. “Push” (upserting Cursor tasks into SE‑NTRAL via MCP) is intentionally out of scope unless SE‑NTRAL provides write endpoints/tools.

