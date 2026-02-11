# SE-NTRAL Reference Guide

**Purpose:** Detailed reference for SE-NTRAL MCP guardrails, task synchronization, URL patterns, and conflict resolution.

---

## Search Scope Guardrail (CRITICAL)

**ONLY use `search_site`** with `site_id: "se-ntral"` when querying SE-NTRAL. **NEVER use `search_global`.**

### Why this matters
`search_global` searches across **all indexed Quick sites**, not just SE-NTRAL. Results can leak from other Quick sites (dev/playground/sandbox) containing draft, test, or unrelated content. This produces unreliable results and conflates SE-NTRAL collaborative intelligence with unvetted content.

### Rule
- **Use:** `search_site` with `site_id: "se-ntral"` — scoped to SE-NTRAL content only
- **Never use:** `search_global` — returns cross-site results that bypass SE-NTRAL guardrails

This is a **hard requirement**, not a suggestion.

---

## SE-NTRAL MCP Guardrails

### Collection Allowlist/Denylist

**Allowed Collections (strict allowlist):**
- `files` - Synced merchant file contents + metadata
- `opportunities` - Opportunity index (who owns what)
- `se_files` - Curated research/assessment notes
- `se_tools` - SE tooling suggestions
- `user_profiles` - SE contact info + Slack links
- `user_tasks` - User-specific tasks (filtered by owner email from personal-config.md)

**Denied Collections (never query):**
- `se_performance` - Individual SE metrics (privacy)
- `team_metrics` - Team-level analytics (privacy)
- `reviews` - Performance reviews (confidential)
- `compensation` - Compensation data (confidential)
- Any collection not explicitly in allowlist

**Rule:** Treat as strict allowlist. If collection not listed above, DO NOT query.

---

## Hard Requirements

### 1. Strict Allowlist Enforcement

**Rule:** Only query collections explicitly listed in allowlist above.

**Violation:** Querying denied collections (e.g., `se_performance`, `team_metrics`)

**Action:** Stop immediately, flag violation to user, explain why collection is denied.

---

### 2. Merchant Context Only

**Rule:** SE-NTRAL queries must focus on merchant context, solutions, and approaches. No SE performance analysis.

**Allowed:**
- "How have SEs solved [merchant challenge]?"
- "What approaches worked for [merchant type]?"
- "What solutions did SEs propose for [technical requirement]?"

**Not Allowed:**
- "Which SE has the best close rate?"
- "How many deals did [SE] close?"
- "What's [SE]'s performance metrics?"

**Violation:** Querying SE performance or individual metrics.

**Action:** Stop immediately, flag violation, redirect to merchant-focused query.

---

### 3. User Tasks Filtered by Owner

**Rule:** When querying `user_tasks` collection, ALWAYS filter by `owner === target_email` (from personal-config.md).

**Why:** `user_tasks` contains tasks for all SEs. Filtering ensures you only see tasks for the current user.

**Implementation:**
```javascript
// Fetch tasks
const tasks = await query_collection({
  collection: "user_tasks",
  sort: "-updated",
  limit: 50
});

// Filter client-side by owner
const userEmail = getTargetEmail(); // from personal-config.md
const userTasks = tasks.filter(task => task.owner === userEmail);
```

**Violation:** Returning tasks for other SEs.

**Action:** Always filter client-side, even if server-side filtering exists.

---

### 4. No PII Exposure

**Rule:** Don't expose merchant PII or sensitive data in SE-NTRAL queries or responses.

**PII includes:**
- Merchant email addresses
- Customer data
- Financial information (unless anonymized)
- Personal contact information

**Allowed:**
- Merchant name (public)
- Industry (public)
- GMV ranges (anonymized)
- Technical requirements (non-PII)

**Violation:** Including PII in queries or exposing PII in responses.

**Action:** Remove PII before querying, anonymize in responses.

---

## Task Synchronization Protocol

### Step 1: Discover Collections

**Action:** List all available collections to confirm `user_tasks` exists.

**Tool:** `mcp_se-ntral_list_collections`

**Expected:** Collection list including `user_tasks`.

**If missing:** Flag to user - `user_tasks` collection not available.

---

### Step 2: Fetch Tasks

**Action:** Query `user_tasks` collection with sorting and pagination.

**Tool:** `mcp_se-ntral_query_collection`

**Parameters:**
```json
{
  "collection": "user_tasks",
  "sort": "-updated",
  "limit": 50,
  "offset": 0
}
```

**Pagination:** If `limit` results returned, increment `offset` and fetch next page until no more results.

---

### Step 3: Filter Client-Side

**Action:** Filter tasks by `owner === target_email` (from personal-config.md).

**Why:** Server may not filter by owner. Always filter client-side for security.

**Implementation:**
```javascript
const userEmail = getTargetEmail(); // from personal-config.md
const userTasks = allTasks.filter(task => task.owner === userEmail);
```

**Required:** Read `personal-config.md` to get `target_email` before filtering.

---

### Step 4: Deep Dive (Optional)

**Action:** For specific task IDs, fetch full object details.

**Tool:** `mcp_se-ntral_get_object`

**Parameters:**
```json
{
  "collection": "user_tasks",
  "id": "task-id-here"
}
```

**Use case:** When you need full task details, history, or metadata.

---

### Step 5: Reconcile Updates

**Action:** Merge SE-NTRAL updates into local task files.

**SE-NTRAL may update:**
- `status` - Task status (e.g., "completed", "in_progress")
- `userAccepted` - Whether user accepted the task
- `updated` - Last update timestamp

**Reconciliation process:**
1. Read local task file: `tasks/active/{merchant-slug}-{task-id}.md`
2. Compare with SE-NTRAL task data
3. If SE-NTRAL has newer `updated` timestamp:
   - Update local `status` if changed
   - Update local `userAccepted` if changed
   - Preserve local content (notes, context)
4. Write updated task file

**Timestamp fields:**
- `created` - Used in Kanban view (ISO 8601)
- `created_at` - Used in Dashboard widget (Unix timestamp)
- Both may exist - use `created` for display, `created_at` for sorting

---

## SE-NTRAL URL Patterns

### Merchant URLs

**Format:**
```
https://se-ntral.quick.shopify.io/merchant.html?id={slug}&from=directory
```

**Example:**
```
https://se-ntral.quick.shopify.io/merchant.html?id=acme-corp&from=directory
```

**Slug:** Merchant slug from SE-NTRAL (usually merchant name, lowercased, hyphenated).

---

### File URLs

**Format:**
```
https://se-ntral.quick.shopify.io/files/{slug}-{slugified-filename}.html?from=directory
```

**Example:**
```
https://se-ntral.quick.shopify.io/files/acme-corp-technical-assessment.html?from=directory
```

**Slugification:** Filename converted to URL-safe format (lowercase, hyphens, no special chars).

**Pattern:** `{merchant-slug}-{filename-slugified}`

---

### SE Slack URLs

**Format:**
```
https://shopify.enterprise.slack.com/team/{slackId}
```

**Example:**
```
https://shopify.enterprise.slack.com/team/U123456
```

**Slack ID:** User's Slack ID (starts with `U`, `W`, or `B`).

**How to get:** From SE-NTRAL user object → `slackId` field.

---

## Conflict Resolution

### SE-NTRAL is NOT Source of Truth

**Rule:** When SE-NTRAL conflicts with authoritative sources, flag conflict and let user decide.

**Authoritative sources (priority order):**
1. **Merchant data** - Salesforce, direct merchant communication (highest priority)
2. **Shopify official docs** - shopify.dev, help center, public documentation
3. **Internal Shopify resources** - Vault, internal documentation, runbooks
4. **SE-NTRAL** - Collaborative intelligence (lowest priority)

---

### Conflict Detection

**When to flag conflict:**
- SE-NTRAL suggests approach A, but Shopify docs say approach B
- SE-NTRAL references outdated feature, but current docs show different capability
- SE-NTRAL merchant data conflicts with Salesforce merchant data
- SE-NTRAL task status conflicts with local task file

**Flag format:**
```
⚠️ **Conflict Detected:**

**SE-NTRAL suggests:** [SE-NTRAL approach/reference]
**Authoritative source indicates:** [Authoritative approach/reference]
**Source:** [Salesforce/Shopify docs/Vault/etc.]

**Recommendation:** [Your recommendation, if any]
```

---

### Conflict Resolution Process

1. **Detect conflict** - Compare SE-NTRAL with authoritative source
2. **Flag conflict** - Use format above
3. **Present both perspectives** - Show SE-NTRAL reference (with attribution) and authoritative source
4. **Let user decide** - Don't automatically choose one over the other
5. **Document decision** - If user chooses, document in merchant context

**Example:**
```
⚠️ **Conflict Detected:**

**SE-NTRAL suggests:** Use B2B native checkout for wholesale customers (from Acme Corp example)
**Authoritative source indicates:** B2B native checkout requires Plus plan (from shopify.dev)
**Source:** shopify.dev/docs/api/storefront

**Recommendation:** Verify merchant's current plan. If Plus, proceed with B2B native. If not Plus, consider B2B app or upgrade path.
```

---

## Best Practices

### Querying SE-NTRAL

1. **Start broad, narrow down:** Query for patterns first, then specific examples
2. **Use merchant context:** Frame queries around merchant challenges, not SE performance
3. **Respect guardrails:** Never query denied collections
4. **Filter tasks:** Always filter `user_tasks` by owner email
5. **Attribute properly:** Include full attribution format in all references

### Task Synchronization

1. **Sync regularly:** Sync tasks after significant merchant context updates
2. **Reconcile carefully:** Preserve local content when merging SE-NTRAL updates
3. **Handle conflicts:** Flag conflicts, don't auto-resolve
4. **Respect timestamps:** Use `created` for display, `created_at` for sorting

### Conflict Resolution

1. **Prioritize authoritative sources:** Merchant data > Shopify docs > Internal > SE-NTRAL
2. **Flag explicitly:** Always flag conflicts, never silently choose
3. **Present both:** Show SE-NTRAL reference and authoritative source
4. **Document decisions:** Record user's choice in merchant context

---

**Last Updated:** 2026-02-09
