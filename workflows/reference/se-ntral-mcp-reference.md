# SE‑NTRAL MCP Usage Reference (Privacy-Strict)

[INTERNAL-ONLY]

## TL;DR
- **Purpose**: Use SE‑NTRAL to retrieve **merchant context** that improves solutioning (merchant files, opportunity index, curated research).
- **Hard guardrails**: **Never** use SE‑NTRAL to view/analyze other SE performance or activity; **never** query forbidden collections.
- **Allowed collections**: `files`, `opportunities`, `se_files`, `se_tools`, `user_profiles`, `user_tasks` (with strict per-user restriction).

---

## 1) When to use SE‑NTRAL (and when not to)

### ✅ Use SE‑NTRAL for
- **Merchant context to support solutioning**, especially when you need to:
  - Retrieve **synced merchant notes/files** (`files`)
  - Find **which merchant/opportunity exists and who owns it** (`opportunities`)
  - Pull **curated research / assessment notes** tied to an opportunity (`se_files`)
  - Suggest **SE tooling** that could help the user complete a task (`se_tools`)
  - Identify an SE to contact for relevant experience, with a **Slack link** (`user_profiles`)
  - Read/write **the current user’s own tasks only** (`user_tasks`, filtered by user email from `personal-config.md`)

### ❌ Do NOT use SE‑NTRAL for
- **Performance assessment** or operational surveillance:
  - Activity analysis (who is active, page views, engagement)
  - Leaderboards, counts, “top SEs”, adoption tracking
  - Comparing SEs or regions, or any “how much has X done”
- Any purpose that can be satisfied by:
  - The local workspace merchant folders (`merchants/…`)
  - Salesforce / Revenue MCP (source of truth for opportunities/cases)

---

## 2) Collection allowlist (STRICT)

### Allowed collections and required handling

#### `files` — Full access (merchant files)
- **What it is**: Synced merchant file contents + metadata.
- **Permitted use**: Primary merchant context for solutioning.
- **Required output context** (when citing a file):
  - **Merchant/opportunity** name (and/or `merchant`, `opportunitySlug`)
  - **Owner user** (email or name) if present
- **Do not**: Enumerate or summarize unrelated merchants “for curiosity”.

#### `opportunities` — Full access (merchant/opportunity index)
- **What it is**: Index of merchant/opportunity “folders” (owner, stage, last sync, file counts).
- **Permitted use**: Locate the right merchant/opportunity and identify the owning SE.
- **Required output context** (when citing an opportunity):
  - **Merchant/opportunity** name
  - **Owner** (name/email)
  - **Slack identity** as a **linked** `@handle` when available (see “Slack linking” below)

#### `se_files` — Full access (curated SE research notes)
- **What it is**: Curated “research” content associated to an `opportunityFolder` (often questionnaires, assessments, competitive notes).
- **Permitted use**: Support solutioning with relevant research/assessment content.
- **Required output context** (when citing `se_files`):
  - **Merchant/opportunity** (from `opportunityFolder`)
  - **User** (`userEmail`) and linked Slack handle if resolvable

#### `se_tools` — Allowed (tool directory)
- **What it is**: Directory of tools available to SEs (URLs, descriptions, category, ownership).
- **Permitted use**: Suggest tools that help the user complete their task.
- **Restrictions**:
  - Only suggest tools **relevant to the user’s current task**
  - Do not use as a pretext to inventory internal tooling

#### `user_profiles` — Allowed (user identity)
- **What it is**: User profile cards including Slack identity (handle + ID).
- **Permitted use**: When referencing a specific SE who has relevant context, provide a clickable Slack link.
- **Restrictions**:
  - Only retrieve profiles needed for the current task
  - Do not compile directories of SEs

#### `user_tasks` — Allowed (STRICT: current user only)
- **What it is**: Task storage.
- **Permitted use**: Show/update tasks for **the current user only**.
- **Hard restriction**:
  - You MUST filter by the user’s email from `personal-config.md`:
    - `owner == <personal-config.email>`
  - If you cannot read `personal-config.md`, you MUST NOT query `user_tasks`.

---

## 3) Forbidden collections (STRICT: never query)

These collections are **not needed for information** and must be treated as **forbidden**:
- `__backup_metadata`
- `chat_messages`
- `dashboard`
- `embeddings`
- `forum_sticky_notes`
- `horizon_cards`
- `merchants`
- `notifications`
- `[object Object]`
- `__quicklytics`
- `saved_files`
- `se_assistant_reactions`
- `se_data`
- `se_directory`
- `se_managers`
- `sentral_activities`
- `sentral_feedback`
- `todos`
- `user_dashboards`
- `user_preferences`
- `users`

---

## 4) Clarifying: `files` vs `se_files`

- **`files`**:
  - **Source**: Synced “merchant folder” files (config/briefing/notes/assessments) that represent the working set of merchant context.
  - **Best for**: “What’s the latest context for Merchant X?” and pulling the actual content of synced notes.

- **`se_files`**:
  - **Source**: Curated “research” artifacts stored in SE‑NTRAL, usually tagged by `opportunityFolder` and authored by `userEmail`.
  - **Best for**: Pulling structured research/assessment writeups that may not appear in the standard merchant folder sync output.

---

## 5) Slack linking (required when referencing an SE)

### Requirement
When you reference an SE (e.g., owner of an opportunity, author of `se_files`), include a **linked** `@handle` so it’s clickable in Slack.

### How to construct the link
- If you have a Slack user ID (e.g., `U079UUH7L5B`), render:
  - `[@handle](https://shopify.enterprise.slack.com/team/U079UUH7L5B)`
- If you only have `@handle` but no Slack ID:
  - Render plain `@handle` and note “(Slack ID not available)”.

---

## 6) Query patterns (safe defaults)

### Prefer narrow queries
- Filter by merchant/opportunity (name, folder, or known IDs) before fetching large result sets.
- Pull **only what you need** to answer the user’s question.

### Never do bulk exports
- Do not attempt to “list everything” across `files`/`opportunities` for discovery.

### `user_tasks` guardrail
- Always derive the current user email from `personal-config.md` and filter to it.

---

## 7) Output constraints (privacy)

- Always keep the focus on **merchant context to support solutioning**.
- Do not present comparative counts, rankings, or metrics about other SEs’ activity.
- If content includes sensitive internal notes, keep it **high-signal and minimal** (only what’s necessary to answer the question).

