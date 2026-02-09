---
name: prioritization
description: Generate unified priority dashboard from Salesforce Opportunities and Cases with role-aware scoring and time allocation. Triggered by "what should I focus on", "show priorities", "update dashboard".
---

# Prioritization Skill

**First:** Read `personal-config.md` for Salesforce UserId, quarter dates, and role.

---

## Workflow

### Step 1: Query Salesforce (Parallel)

Read `role` from `personal-config.md` and use role-appropriate Salesforce queries:

**SE role:**
- **Opportunities:** Filter by team member (OpportunityTeamMember subquery with UserId), current quarter, RecordType = 'Sales', Primary SE
- **Launch Cases:** Filter by OwnerId = UserId, RecordType = 'Launch', not closed

**PS role:**
- **Engagement Cases:** Filter by OwnerId = UserId or team member, RecordType = 'Launch' or PS engagement cases, not closed
- **Opportunities:** Filter by Product Consultant field = UserId, current quarter (PS may have pre-sales involvement)

See `references/scoring-model.md` for SOQL queries.

### Step 2: Calculate Priority Scores

**SE scoring formula:** Priority Score = Revenue Points + (Close Probability x 2) + Urgency Points (range 4-16)

**PS scoring formula:** Priority Score = Engagement Phase Points + Delivery Deadline Points + Revenue Points + Client Health Points (range 4-16)

| Tier | Score | Time Allocation |
|------|-------|-----------------|
| Tier 1 Hot | 12-16 | 60% |
| Tier 2 Warm | 8-11 | 30% |
| Tier 3 Watch | 4-7 | 10% |
| Pipeline | <4 | Monitor |

**PS-specific scoring factors:**
- Engagement phase (Execute/Diagnose = higher, Discover/Review = lower)
- Delivery deadline proximity (this week = highest)
- Billable utilization target (hours tracked vs capacity)
- Client health signals (communication frequency, blocker status)

**Full scoring tables:** See `references/scoring-model.md`

### Step 3: Generate Dashboard

**SE dashboard:**
- **Pre-Sales:** Grouped by tier, sorted by score descending. Highlight deals closing THIS WEEK.
- **Post-Sales:** Grouped by health (Critical/Red → At Risk/Yellow → High Priority → Active → Lower). Highlight launches THIS WEEK.

**PS dashboard:**
- **Active Engagements:** Grouped by phase (Execute → Diagnose → Recommend → Plan → Discover → Review). Highlight deliverables due THIS WEEK.
- **Pipeline:** Upcoming engagements, proposals pending response.
- **Utilization:** Hours tracked this week/month vs target (if time-tracking data available).

**Highlights:** Closing/due this week, at-risk items, upcoming milestones, time allocation breakdown.

**Output format:** See `references/scoring-model.md`

---

## Error Handling

- `personal-config.md` missing → prompt setup skill
- Salesforce query fails → note error, suggest retry
- No opportunities/cases → "No active items in current quarter"
- Role not set → prompt setup skill for role selection
