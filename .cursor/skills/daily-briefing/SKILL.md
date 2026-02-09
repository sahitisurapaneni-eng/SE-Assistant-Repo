---
name: daily-briefing
description: Morning briefing and end-of-day workflows. Generates CEO-style daily briefings with calendar, tasks, merchant context, and priorities. Triggered by "start my day", "morning briefing", "end my day", "wrap up".
---

# Daily Briefing Skill

**Required MCPs:** `gworkspace-mcp`, `revenue-mcp`, `playground-slack-mcp`

**First:** Read `personal-config.md` for Salesforce UserId, quarter dates, calendar rules, timezone.

---

## Morning Briefing

**Performance:** Query Calendar + Slack + Salesforce in parallel.

1. **Parallel MCP queries:**
   - Calendar: Today's events (accepted + tentative + organized only; exclude declined + not responded)
   - Slack: Unread messages/channels
   - Salesforce: Opportunities with today's meetings (filtered by UserId)

2. **Load tasks:** Read `tasks/active/` — flag overdue and due-today

3. **Calendar health** (suggestions only, no auto-booking):
   - Missing prep blocks before demos
   - Back-to-back warnings
   - Boundary violations (outside work hours)
   - Lunch conflicts

4. **Update files:** Merchant briefing docs, `current-q-priorities.md`, append to `current-w-priorities.md`

5. **Editions check:** Recent announcements (within 30 days) → flag relevant for active merchants

6. **Generate output:** CEO-style format from `references/briefing-format.md`

**Goal:** 30 seconds to read, actionable focus only.

---

## End of Day

**Performance:** Query Calendar + Salesforce + Drive in parallel.

1. **Parallel queries:** Today's completed meetings, opportunity updates, Drive transcripts
2. **Recap:** Merchant folder changes, processed transcripts, opportunity status changes
3. **Tasks:** Created today, completed today, overdue/due next (top 3)
4. **Day detection:** Mon-Thu → "Tomorrow Preview" | Friday → "Next Week Preview" (user doesn't work weekends)
5. **Calendar preview:** Tomorrow's events (Mon-Thu) or Monday-Friday next week (Friday)
6. **Generate output:** Format from `references/briefing-format.md` (Mon-Thu vs Friday variant)
7. **Weekly tracking:** Append to `current-w-priorities.md`

---

## Error Handling

- MCP unavailable → note limitation, continue with remaining sources
- `personal-config.md` missing → prompt setup skill
- `tasks/active/` missing → create directory, continue
- `current-w-priorities.md` missing → create, start tracking

---

**Output formats:** See `references/briefing-format.md`
