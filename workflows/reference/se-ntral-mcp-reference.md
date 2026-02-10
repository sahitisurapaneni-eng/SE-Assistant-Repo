# SE‑NTRAL MCP Usage Reference (Privacy-Strict)

[INTERNAL-ONLY]

## TL;DR
- **Purpose**: Use SE‑NTRAL to retrieve **merchant context** that improves solutioning (merchant files, opportunity index, curated research).
- **Hard guardrails**: **Never** use SE‑NTRAL to view/analyze other SE performance or activity; **never** query forbidden collections.
- **Search scope**: **ONLY use `search_site`** (site_id: `se-ntral`). **NEVER use `search_global`**.
- **Allowed collections**: `files`, `opportunities`, `se_files`, `se_tools`, `user_profiles`, `user_tasks` (with strict per-user restriction).

---

## 0) Search Scope Guardrail (CRITICAL)

**ONLY use `search_site`** with `site_id: "se-ntral"` when querying SE‑NTRAL. **NEVER use `search_global`.**

### Why this matters
The `search_global` tool searches across **all indexed Quick sites**, not just SE‑NTRAL. This means results can leak in from other Quick sites (e.g. dev/playground/sandbox sites) that may contain draft, test, or unrelated content. This produces unreliable results and conflates SE‑NTRAL collaborative intelligence with unvetted content from other sources.

### Rule
- **Use:** `search_site` with `site_id: "se-ntral"` — scoped to SE‑NTRAL content only
- **Never use:** `search_global` — returns cross-site results that bypass SE‑NTRAL guardrails

This is a **hard requirement**, not a suggestion. Treat SE‑NTRAL search the same way you would treat Slack search — it's an unverified internal source that should be referenced against official knowledge (Help Center, shopify.dev).

---

## 1) When to use SE‑NTRAL (and when not to)

### ✅ Use SE‑NTRAL for
- **Merchant context to support solutioning**, especially when you need to:
  - Retrieve **synced merchant notes/files** (`files`)
  - Find **which merchant/opportunity exists and who owns it** (`opportunities`)
  - Pull **curated research / assessment notes** tied to an opportunity (`se_files`)
  - Suggest **SE tooling** that could help the user complete a task (`se_tools`)
  - Identify an SE to contact for relevant experience, with a **Slack link** (`user_profiles`)
  - Read/write **the current user's own tasks only** (`user_tasks`, filtered by user email from `personal-config.md`)

### ❌ Do NOT use SE‑NTRAL for
- **Performance assessment** or operational surveillance:
  - Activity analysis (who is active, page views, engagement)
  - Leaderboards, counts, "top SEs", adoption tracking
  - Comparing SEs or regions, or any "how much has X done"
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
- **Do not**: Enumerate or summarize unrelated merchants "for curiosity".

#### `opportunities` — Full access (merchant/opportunity index)
- **What it is**: Index of merchant/opportunity "folders" (owner, stage, last sync, file counts).
- **Permitted use**: Locate the right merchant/opportunity and identify the owning SE.
- **Required output context** (when citing an opportunity):
  - **Merchant/opportunity** name
  - **Owner** (name/email)
  - **Slack identity** as a **linked** `@handle` when available (see "Slack linking" below)

#### `se_files` — Full access (curated SE research notes)
- **What it is**: Curated "research" content associated to an `opportunityFolder` (often questionnaires, assessments, competitive notes).
- **Permitted use**: Support solutioning with relevant research/assessment content.
- **Required output context** (when citing `se_files`):
  - **Merchant/opportunity** (from `opportunityFolder`)
  - **User** (`userEmail`) and linked Slack handle if resolvable

#### `se_tools` — Allowed (tool directory)
- **What it is**: Directory of tools available to SEs (URLs, descriptions, category, ownership).
- **Permitted use**: Suggest tools that help the user complete their task.
- **Restrictions**:
  - Only suggest tools **relevant to the user's current task**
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
  - You MUST filter by the user's email from `personal-config.md`:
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
  - **Source**: Synced "merchant folder" files (config/briefing/notes/assessments) that represent the working set of merchant context.
  - **Best for**: "What's the latest context for Merchant X?" and pulling the actual content of synced notes.

- **`se_files`**:
  - **Source**: Curated "research" artifacts stored in SE‑NTRAL, usually tagged by `opportunityFolder` and authored by `userEmail`.
  - **Best for**: Pulling structured research/assessment writeups that may not appear in the standard merchant folder sync output.

---

## 5) URL Construction Patterns (MANDATORY for Attribution)

### Merchant Pages
```
https://se-ntral.quick.shopify.io/merchant.html?id={slug}&from=directory
```
- `{slug}` = `opportunities.slug` field (e.g., `hawes-curtis-abc123`)

### File Pages
```
https://se-ntral.quick.shopify.io/files/{opportunitySlug}-{slugify(filePath)}.html?from=directory
```
- `{opportunitySlug}` = `files.opportunitySlug` or `opportunities.slug`
- `{slugify(filePath)}` = filename/path slugified (lowercase, spaces→dashes, special chars removed, dirs flattened)

**Slugify Examples:**
| Original Path | Slugified |
|---------------|-----------|
| `briefing-document.md` | `briefing-document` |
| `Technical Assessment.md` | `technical-assessment` |
| `raw-files/emails/RFI.md` | `raw-files-emails-rfi` |
| `Discovery Notes Q4.md` | `discovery-notes-q4` |

**Full URL Examples:**
- `https://se-ntral.quick.shopify.io/files/hawes-curtis-abc123-briefing-document.html?from=directory`
- `https://se-ntral.quick.shopify.io/files/oliver-bonas-xyz789-raw-files-emails-rfi.html?from=directory`

### SE Slack Links
```
https://shopify.enterprise.slack.com/team/{slackId}
```
- `{slackId}` = `user_profiles.slackId` or `opportunities.ownerSlackId` (e.g., `U079UUH7L5B`)

### Summary Table

| Link Type | Format |
|-----------|--------|
| Merchant | `https://se-ntral.quick.shopify.io/merchant.html?id={opportunities.slug}&from=directory` |
| File | `https://se-ntral.quick.shopify.io/files/{slug}-{slugify(filePath)}.html?from=directory` |
| Slack | `https://shopify.enterprise.slack.com/team/{user_profiles.slackId}` |

---

## 6) Slack Linking (Required When Referencing an SE)

### Requirement
When you reference an SE (e.g., owner of an opportunity, author of `se_files`), include a **linked** `@handle` so it's clickable in Slack.

### How to construct the link
- If you have a Slack user ID (e.g., `U079UUH7L5B`), render:
  - `[@handle](https://shopify.enterprise.slack.com/team/U079UUH7L5B)`
- If you only have `@handle` but no Slack ID:
  - Render plain `@handle` and note "(Slack ID not available)".

---

## 7) Query Patterns (Safe Defaults)

### Prefer narrow queries
- Filter by merchant/opportunity (name, folder, or known IDs) before fetching large result sets.
- Pull **only what you need** to answer the user's question.

### Never do bulk exports
- Do not attempt to "list everything" across `files`/`opportunities` for discovery.

### `user_tasks` guardrail
- Always derive the current user email from `personal-config.md` and filter to it.

---

## 8) Output Constraints (Privacy)

- Always keep the focus on **merchant context to support solutioning**.
- Do not present comparative counts, rankings, or metrics about other SEs' activity.
- If content includes sensitive internal notes, keep it **high-signal and minimal** (only what's necessary to answer the question).

---

## 9) SE-NTRAL Attribution Protocol (MANDATORY)

**SE-NTRAL is a collaborative intelligence source, NOT a source of truth.** When citing SE-NTRAL context, you MUST provide proper attribution so users can verify, consult the SE, and access the original context.

### When to Use Attribution
- Referencing how another merchant solved a similar problem
- Citing architecture patterns or solution approaches from SE-NTRAL
- Recommending consultation with another SE based on their experience
- Pulling context from `files`, `se_files`, or `opportunities` collections

### Required Attribution Format

When referencing SE-NTRAL merchant context, ALWAYS use this structured block:

```markdown
**SE-NTRAL Reference:**
- **Merchant:** [Merchant Name](https://se-ntral.quick.shopify.io/merchant.html?id={slug}&from=directory)
- **SE:** [@{slackHandle}](https://shopify.enterprise.slack.com/team/{slackId})
- **Context:** [Brief description of relevant insight or solution approach]
- **File:** [filename](https://se-ntral.quick.shopify.io/files/{slug}-{slugified-filename}.html?from=directory) *(if specific file referenced)*
```

### Attribution Examples

**Example 1 - Architecture Reference:**
```markdown
**SE-NTRAL Reference:**
- **Merchant:** [Hawes & Curtis](https://se-ntral.quick.shopify.io/merchant.html?id=hawes-curtis-abc123&from=directory)
- **SE:** [@John.Smith](https://shopify.enterprise.slack.com/team/U079UUH7L5B)
- **Context:** Implemented serial number tracking using metafields + Flow automation for warranty management
- **File:** [technical-assessment](https://se-ntral.quick.shopify.io/files/hawes-curtis-abc123-technical-assessment.html?from=directory)
```

**Example 2 - Similar Merchant:**
```markdown
**SE-NTRAL Reference:**
- **Merchant:** [Oliver Bonas](https://se-ntral.quick.shopify.io/merchant.html?id=oliver-bonas-xyz789&from=directory)
- **SE:** [@Jane.Doe](https://shopify.enterprise.slack.com/team/U03AY7YAKBQ)
- **Context:** Similar retail + D2C hybrid with multi-location inventory - solved with Stocky + custom POS integration
```

### Inline Attribution (Shorter Form)

For brief references within text, use inline format:
```markdown
Similar to how [@Jane.Doe](https://shopify.enterprise.slack.com/team/U03AY7YAKBQ) approached this for [Oliver Bonas](https://se-ntral.quick.shopify.io/merchant.html?id=oliver-bonas-xyz789&from=directory)...
```

---

## 10) Conflict Handling (SE-NTRAL vs Other Sources)

**SE-NTRAL is NOT a source of truth.** It contains SE-contributed context that may be outdated, incomplete, or superseded by authoritative sources.

### Source Authority Hierarchy
1. **Salesforce** - Source of truth for opportunity/case data, stages, dates
2. **Local merchant files** - Your current working context
3. **Public Shopify docs** - Feature capabilities and limitations
4. **SE-NTRAL** - Supplementary collaborative context (patterns, approaches, learnings)

### When Conflicts Occur

**ALWAYS flag conflicts to the user and let them decide:**

```markdown
⚠️ **Conflict Detected:**
- **SE-NTRAL** ([Merchant](url)): [SE-NTRAL says X]
- **[Authoritative Source]**: [Source says Y]
- **Assessment:** [Your analysis of which is likely more current/reliable and why]
```

### Common Conflict Scenarios

| Conflict Type | Resolution Approach |
|---------------|---------------------|
| SE-NTRAL stage vs Salesforce stage | Salesforce wins (source of truth) |
| SE-NTRAL tech stack vs merchant's stated stack | Ask user to verify; merchant's current statement wins |
| SE-NTRAL solution approach vs public docs | Public docs win for capabilities; SE-NTRAL may have valid workarounds |
| SE-NTRAL contact info vs current briefing | Current briefing wins; flag for potential update |

### Flagging Stale Context

If SE-NTRAL context appears outdated (e.g., references deprecated features, old pricing, discontinued apps):
```markdown
⚠️ **Potentially Stale:** This SE-NTRAL reference mentions [X] which may be outdated. 
Verify current status before using in merchant conversations.
```
