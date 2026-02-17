---
name: salesforce-ops
description: "Salesforce write operations via Gumloop and merchant folder lifecycle management. Handles next steps, case notes, opportunity updates, new folder creation, archival, Shop ID resolution. Use for Salesforce writes or merchant folder operations."
---

# Salesforce Operations

Salesforce write operations and merchant folder lifecycle management.

## When to Use

- Updating Salesforce fields (next steps, case notes, opportunity updates)
- Creating new merchant folders
- Archiving merchants
- Resolving Shop IDs for BigQuery research

---

## Salesforce Write Operations

### Configuration

**Field names for SE role:**
- **Role field:** Primary SE
- **Next steps field:** SE Next Steps
- **Primary record type:** Opportunity
- **Engagement phases:** Pre-sales → Post-sales

**When writing:** Use field names from `personal-config.md` (`next_steps_field`, `salesforce_role_field`).

### Gumloop Flow Routing (CRITICAL)

Two separate Gumloop flows exist as webhooks. Each has its own `saved_item_id` in `~/.cursor/mcp.json` under `GUMLOOP_SAVED_ITEM_IDS` (comma-separated). Both IDs must be passed to `configure_gumloop` at session start.

| Record Type | Flow ID | Use For |
|-------------|---------|---------|
| **Opportunity** | `6XyrReHhKyXrvLDaaTPNcF` | SE Next Steps field updates |
| **Case** (Launch) | `qYGRSZ73p35oxfF3jV7tYz` | Launch case notes |

**Decision rule:**
- Updating an Opportunity → `start_flow` with Opportunity flow ID
- Updating a Launch Case → `start_flow` with Case flow ID
- Trust Gumloop to handle field mapping — do NOT try to guess Salesforce field names on Cases

**Do NOT** attempt to find/validate Case note field names via SOQL. Cases and Opportunities have different schemas. Just send the record_id, note content, and object_type to the correct Gumloop flow.

### Validation Flow

1. **Fetch current** → Query Salesforce for current field value
2. **Merge** → Combine current + new content (don't overwrite)
3. **Show diff** → Display before/after for user confirmation
4. **Confirm** → Get explicit user approval
5. **Execute** → Write via Gumloop MCP (use correct flow ID per record type)
6. **Validate** → Wait 10s, re-query to confirm write success

### Auto-Detection

**Record type:** Auto-detect Opportunity vs Case from keywords + config.md. Ask if ambiguous.

---

## Merchant Folder Management

### New Merchant Protocol

1. **Create folder structure** (merchants/[merchant-name]/)
2. **SENTRAL similarity check** (MANDATORY — find similar merchants)
3. **12-month MCP scrape** (adaptive based on results)
4. **External research** (company info, tech stack)
5. **Core files** (briefing-document.md, config.md)
6. **Record sync metadata** (sync-history.md)

### Archive Protocol

1. **Salesforce query** → Verify closed/lost status
2. **Visibility warning** → You only see your own cases/opps
3. **Per-merchant confirmation** → NEVER batch archive
4. **Move to archive/** → Preserve for reference

### Shop ID Resolution

For BigQuery-powered research (merchant-research skill):
1. Check `raw-files/config.md` for existing shop ID
2. If not found, use `queries/shop-identification-by-domain.sql` via data-portal-mcp
3. Store resolved shop ID in `raw-files/config.md` for future lookups

## Agent Prefix

Always identify as: `[Salesforce Writer]` or `[Merchant Folder Manager]`
