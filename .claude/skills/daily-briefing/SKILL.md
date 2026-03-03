---
name: daily-briefing
description: Morning briefing, end-of-day, and standup workflows. Generates CEO-style daily briefings with calendar, tasks, merchant context, and priorities. Triggered by "start my day", "morning briefing", "end my day", "wrap up", "standup", "geekbot".
---

# Daily Briefing Skill

**Required MCPs:** `gworkspace-mcp`, `revenue-mcp`, `playground-slack-mcp`

**First:** Read `personal-config.md` for Salesforce UserId, quarter dates, calendar rules, timezone, role.

---

## Morning Briefing

**Performance:** Query Calendar + Slack + Salesforce in parallel.

1. **Parallel MCP queries:**
   - Calendar: Today's events (accepted + tentative + organized only; exclude declined + not responded)
   - Slack: Unread messages/channels
   - Salesforce: Opportunities/Cases with today's meetings (filtered by UserId)

2. **Load tasks:** Read `tasks/active/` — flag overdue and due-today

3. **Calendar health** (suggestions only, no auto-booking):
   - Missing prep blocks before demos/calls
   - Back-to-back warnings
   - Boundary violations (outside work hours)
   - Lunch conflicts

4. **Update files:** Merchant briefing docs, `current-q-priorities.md`, append to `current-w-priorities.md`

5. **Editions check:** Recent announcements (within 30 days) → flag relevant for active merchants

6. **Generate output:** CEO-style format from `.cursor/skills/daily-briefing/references/briefing-format.md`

**Goal:** 30 seconds to read, actionable focus only.

---

## End of Day

**Performance:** Query Calendar + Salesforce + Drive in parallel.

1. **Parallel queries:** Today's completed meetings, opportunity/case updates, Drive transcripts
2. **Recap:** Merchant folder changes, processed transcripts, opportunity/case status changes
3. **Tasks:** Created today, completed today, overdue/due next (top 3)
4. **Day detection:** Mon-Thu → "Tomorrow Preview" | Friday → "Next Week Preview" (user doesn't work weekends)
5. **Calendar preview:** Tomorrow's events (Mon-Thu) or Monday-Friday next week (Friday)
6. **Generate output:** Format from `.cursor/skills/daily-briefing/references/briefing-format.md` (Mon-Thu vs Friday variant)
7. **Weekly tracking:** Append to `current-w-priorities.md`

---

## Standup Generation

**Triggers:** "standup", "geekbot", "what did I do yesterday", "generate standup"

Generate standup content from recent work activity. Useful for Geekbot, Slack standups, or team syncs.

### Workflow

1. **Yesterday's activity:**
   - Calendar: Completed meetings yesterday
   - Git: Commits/changes yesterday (if any)
   - Tasks: Completed tasks yesterday
   - Merchant folders: Files modified yesterday

2. **Today's plan:**
   - Calendar: Today's meetings
   - Tasks: Due today or in-progress
   - Priority merchants (from prioritization dashboard if available)

3. **Blockers:**
   - Overdue tasks
   - Stale merchant contexts (>7 days without sync)
   - Pending items awaiting external response

### Output Format

```
**Yesterday:**
- [Meeting/activity with merchant A]
- [Completed task for merchant B]
- [Research/drafting work]

**Today:**
- [Upcoming meeting with merchant C]
- [Planned task for merchant D]
- [Priority work item]

**Blockers:**
- [Any blocking items, or "None"]
```

---

## Error Handling

- MCP unavailable → note limitation, continue with remaining sources
- `personal-config.md` missing → prompt setup skill
- `tasks/active/` missing → create directory, continue
- `current-w-priorities.md` missing → create, start tracking

---

**Output formats:** See `.cursor/skills/daily-briefing/references/briefing-format.md`
