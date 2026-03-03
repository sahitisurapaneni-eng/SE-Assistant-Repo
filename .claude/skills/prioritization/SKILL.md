---
name: prioritization
description: Generate unified priority dashboard from Salesforce Opportunities and Cases with scoring and time allocation. Triggered by "what should I focus on", "show priorities", "update dashboard".
---

# Prioritization Skill

**First:** Read `personal-config.md` for Salesforce UserId and quarter dates.

---

## Workflow

### Step 1: Query Salesforce (Parallel)

- **Opportunities:** Filter by team member (OpportunityTeamMember subquery with UserId), current quarter, RecordType = 'Sales', Primary SE
- **Launch Cases:** Filter by OwnerId = UserId, RecordType = 'Launch', not closed

See `.cursor/skills/prioritization/references/scoring-model.md` for SOQL queries.

### Step 2: Calculate Priority Scores

**Scoring formula:** Priority Score = Revenue Points + (Close Probability x 2) + Urgency Points (range 4-16)

| Tier | Score | Time Allocation |
|------|-------|-----------------|
| Tier 1 Hot | 12-16 | 60% |
| Tier 2 Warm | 8-11 | 30% |
| Tier 3 Watch | 4-7 | 10% |
| Pipeline | <4 | Monitor |

**Full scoring tables:** See `.cursor/skills/prioritization/references/scoring-model.md`

### Step 3: Generate Dashboard

- **Pre-Sales:** Grouped by tier, sorted by score descending. Highlight deals closing THIS WEEK.
- **Post-Sales:** Grouped by health (Critical/Red → At Risk/Yellow → High Priority → Active → Lower). Highlight launches THIS WEEK.

**Highlights:** Closing/due this week, at-risk items, upcoming milestones, time allocation breakdown.

**Output format:** See `.cursor/skills/prioritization/references/scoring-model.md`

---

## Error Handling

- `personal-config.md` missing → prompt setup skill
- Salesforce query fails → note error, suggest retry
- No opportunities/cases → "No active items in current quarter"
