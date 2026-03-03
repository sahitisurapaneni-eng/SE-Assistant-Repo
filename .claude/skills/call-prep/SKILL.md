---
name: call-prep
description: Generate call preparation briefings for upcoming meetings. Gathers calendar events, merchant context, email threads, and product updates. Triggered by "generate digest", "call prep", "prep for calls", "get me ready for calls".
---

# Call Prep Skill

**[INTERNAL-ONLY]** — preparation materials, do not share externally.

---

## Workflow

### Step 1: Get Upcoming Meetings (next 48h)
Query `mcp_gworkspace_calendar_events` — accepted/tentative/organized only.

### Step 2: Identify External Meetings
External = any attendee NOT `@shopify.com`. Internal meetings get brief summary only.

### Step 3: Gather Context (parallel per meeting)

- **Drive:** `mcp_gworkspace_search_drive` for org name → read most recent docs
- **Email:** `mcp_gworkspace_read_mail` with attendee emails (last 30 days)
- **Merchant folder:** If `merchants/[name]/` exists, read briefing + TA (prioritise over Drive)
- **Product updates** (optional): `mcp_vault-set-search_search_vault_set` for relevant features

### Step 4: Synthesize Briefing

Per external meeting:
```
## [🔴/🟡/🟢] [Meeting Title]
**Time:** [Date/Time] | **With:** [Attendees] @ [Company]

### Org Context
[From Drive/merchant folder]

### Recent Threads
[Key points from email]

### Suggested Prep
[Questions, topics, relevant updates]

### Gaps
[Missing info to research]
```

Priority: 🔴 Today, 🟡 Tomorrow, 🟢 Later

---

## Error Handling

- Calendar fails → proceed with manual meeting list if provided
- Drive empty → note "No org documents found"
- Email fails → note "Email context unavailable"
- No merchant folder → proceed with Drive/email only

---

**Detailed format:** See `.cursor/skills/call-prep/references/digest-format.md`
