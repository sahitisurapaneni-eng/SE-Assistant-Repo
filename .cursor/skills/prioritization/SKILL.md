---
name: prioritization
description: Generate unified priority dashboard from Salesforce Opportunities and Launch Cases with scoring and time allocation. Triggered by "what should I focus on", "show priorities", "update dashboard".
---

# Prioritization Skill

**First:** Read `personal-config.md` for Salesforce UserId and quarter dates.

---

## Workflow

### Step 1: Query Salesforce (Parallel)

**Opportunities:** Filter by team member (OpportunityTeamMember subquery with UserId), current quarter, RecordType = 'Sales', Primary SE. See `references/scoring-model.md` for SOQL.

**Launch Cases:** Filter by OwnerId = UserId, RecordType = 'Launch', not closed. Order by Health (Red > Yellow > Green). See `references/scoring-model.md` for SOQL.

### Step 2: Calculate Priority Scores

**Formula:** Priority Score = Revenue Points + (Close Probability x 2) + Urgency Points (range 4-16)

| Tier | Score | Time Allocation |
|------|-------|-----------------|
| Tier 1 Hot | 12-16 | 60% |
| Tier 2 Warm | 8-11 | 30% |
| Tier 3 Watch | 4-7 | 10% |
| Pipeline | <4 | Monitor |

**Full scoring tables:** See `references/scoring-model.md`

### Step 3: Generate Dashboard

**Pre-Sales:** Grouped by tier, sorted by score descending. Highlight deals closing THIS WEEK.
**Post-Sales:** Grouped by health (Critical/Red → At Risk/Yellow → High Priority/Green+Launch → Active/Green+Build → Lower/Awaiting). Highlight launches THIS WEEK.
**Highlights:** Closing this week, at-risk deals, upcoming launches, time allocation breakdown.

**Output format:** See `references/scoring-model.md`

---

## Error Handling

- `personal-config.md` missing → prompt setup skill
- Salesforce query fails → note error, suggest retry
- No opportunities → "No opportunities in current quarter"
- No launch cases → "No active launch cases"
