---
name: se-ntral-ops
description: SENTRAL integration — querying collaborative intelligence, attribution, task synchronization, guardrail enforcement. Auto-invoked for SENTRAL queries, task sync, or attribution needs.
---

# SENTRAL Operations Skill

**Core principle:** SENTRAL is collaborative intelligence, NOT source of truth. Always validate against authoritative sources.

---

## When to Query

| Agent | Trigger | Query Pattern |
|-------|---------|---------------|
| Solutions Architect | Any technical question | "Have other SEs solved [challenge] for [profile]?" |
| Account Manager | New merchant, similar patterns | "How have SEs handled [merchant type/industry]?" |
| SE Coach | Discovery/demo approaches | "What approaches worked for [profile/challenge]?" |
| Editor Shoppy | Drafting about features | "How have SEs positioned [feature] for [type]?" |
| Competebot | Competitive positioning | "How have SEs won against [competitor]?" |

---

## Attribution (Mandatory)

```
**SENTRAL Reference:**
- **Merchant:** [Name](https://se-ntral.quick.shopify.io/merchant.html?id={slug}&from=directory)
- **SE:** [@handle](https://shopify.enterprise.slack.com/team/{slackId})
- **Context:** [Brief insight]
- **File:** [filename](https://se-ntral.quick.shopify.io/files/{slug}-{slugified-filename}.html?from=directory)
```

---

## Conflict Handling

When SENTRAL contradicts authoritative sources: flag explicitly, present both perspectives, let user decide. Priority: Merchant data > Shopify docs > Internal resources > SENTRAL.

---

## Guardrails

1. **Search scope:** ONLY use `search_site` (site_id: `se-ntral`). NEVER use `search_global` — it leaks cross-site data.
2. Strict allowlist/denylist for collections (see `.cursor/skills/se-ntral-ops/references/se-ntral-reference.md`)
3. Merchant context only — no SE performance analysis
4. Filter `user_tasks` by `owner === target_email` (from personal-config.md)
5. No PII exposure in queries

---

## Task Sync

Discover `user_tasks` collection → fetch with `sort: "-updated"` → filter by owner email → reconcile status/userAccepted into local `tasks/active/` files.

**Full protocol:** See `.cursor/skills/se-ntral-ops/references/se-ntral-reference.md`

---

## Sync Prompt

After significant updates (new merchant, major briefing changes, TA completed):
```
Sync to SENTRAL: https://se-ntral.quick.shopify.io/sync.html
```
