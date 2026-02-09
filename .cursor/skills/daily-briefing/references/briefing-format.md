# Daily Briefing Output Formats

**Purpose:** Standardized CEO-style briefing formats for morning and end-of-day workflows.

**Design Principle:** 30 seconds to read, actionable focus only.

---

## Morning Briefing Format

```markdown
# Morning Briefing - [Date]

## Focus Today
1. [Priority 1 with merchant/deal context] (1 sentence)
2. [Priority 2 with merchant/deal context] (1 sentence)
3. [Priority 3 with merchant/deal context] (1 sentence)

## Critical Meetings
- [Time]: [Merchant] - [Call Type] ([Deal Size/Stage])
- [Time]: [Merchant] - [Call Type] ([Deal Size/Stage])

## Action Items
- [ ] [Action 1]
- [ ] [Action 2]
- [ ] [Action 3]

## Tasks (Upcoming / Overdue)
- [ ] [Task title] (Merchant) — [status] — due [date/none]
- [ ] [Task title] (Merchant) — [status] — due [date/none]

## 📦 Recent Platform Updates
[Only if Editions check found relevant updates within 30 days]
- [Feature] now available - relevant for [Merchant(s)]
```

**Example:**
```markdown
# Morning Briefing - Monday, Feb 9, 2026

## Focus Today
1. Prep for Acme Corp discovery call (Tier 1, closes this week)
2. Review Global-E integration requirements for TechCo (Tier 2, technical assessment due)
3. Follow up on BetaShop launch blockers (Red health, needs immediate attention)

## Critical Meetings
- 10:00am: Acme Corp - Discovery Call ($5M, 90% probability)
- 2:00pm: TechCo - Technical Deep Dive ($2M, 60% probability)
- 4:00pm: BetaShop - Launch Status Check (Launch Case)

## Action Items
- [ ] Review Acme Corp technical requirements doc
- [ ] Draft Global-E integration architecture for TechCo
- [ ] Escalate BetaShop API rate limit issue to Product

## Tasks (Upcoming / Overdue)
- [ ] Complete technical assessment (TechCo) — in_progress — due Feb 11
- [ ] Review API documentation (Acme Corp) — pending — due today
- [ ] Follow up on merchant feedback (BetaShop) — overdue — due Feb 5
```

---

## End of Day Format (Monday-Thursday)

```markdown
# End of Day - [Date]

## Accomplishments
- [Key accomplishment 1]
- [Key accomplishment 2]

## Meetings Today
- [Merchant]: [Outcome] ([Next step])
- [Merchant]: [Outcome] ([Next step])

## Merchant Activity
- [Merchant]: [Update] ([Action required/taken])

## Tomorrow Preview
- [Time]: [Merchant] - [Call Type]
- [Time]: [Merchant] - [Call Type]
- Top 3 focus areas for tomorrow:
  1. [Focus area 1]
  2. [Focus area 2]
  3. [Focus area 3]

## Action Items Before EOD
- [ ] [Action if needed]

## Tasks
- **Created today:** [N]
- **Completed today:** [N]
- **Overdue / due next:** 
  - [Task title] (Merchant) — due [date]
  - [Task title] (Merchant) — due [date]
```

**Example:**
```markdown
# End of Day - Monday, Feb 9, 2026

## Accomplishments
- Completed Acme Corp discovery call — identified key technical requirements
- Drafted Global-E integration architecture for TechCo assessment
- Resolved BetaShop API rate limit issue with Product team

## Meetings Today
- Acme Corp: Discovery call completed — merchant confirmed Plus plan interest (next: technical assessment)
- TechCo: Technical deep dive — discussed Global-E integration approach (next: finalize architecture)

## Merchant Activity
- BetaShop: API rate limit escalated — Product team investigating (action: follow up tomorrow)

## Tomorrow Preview
- 11:00am: Acme Corp - Technical Assessment Kickoff
- 3:00pm: TechCo - Architecture Review
- Top 3 focus areas for tomorrow:
  1. Complete Acme Corp technical assessment draft
  2. Finalize TechCo Global-E integration architecture
  3. Follow up on BetaShop API rate limit resolution

## Action Items Before EOD
- [ ] Send Acme Corp discovery call summary email

## Tasks
- **Created today:** 3
- **Completed today:** 2
- **Overdue / due next:** 
  - Complete technical assessment (TechCo) — due Feb 11
  - Review API documentation (Acme Corp) — due tomorrow
```

---

## End of Day Format (Friday)

```markdown
# End of Day - Friday, [Date]

## Accomplishments This Week
- [Key accomplishment 1]
- [Key accomplishment 2]
- [Key accomplishment 3]

## Meetings Today
- [Merchant]: [Outcome] ([Next step])
- [Merchant]: [Outcome] ([Next step])

## Merchant Activity Updates
- [Merchant]: [Update] ([Action required/taken])
- [Merchant]: [Update] ([Action required/taken])

## Next Week Preview
- **Monday:** [Key meetings or focus]
- **Tuesday:** [Key meetings or focus]
- **Wednesday-Friday:** [Upcoming critical meetings]
- Top 3 priorities for next week:
  1. [Priority 1]
  2. [Priority 2]
  3. [Priority 3]

## Action Items Before Next Week
- [ ] [Action if needed]
- [ ] [Action if needed]
```

**Example:**
```markdown
# End of Day - Friday, Feb 13, 2026

## Accomplishments This Week
- Completed Acme Corp technical assessment (Tier 1 deal, closes this week)
- Finalized TechCo Global-E integration architecture (Tier 2 deal)
- Resolved BetaShop launch blockers (Red → Yellow health status)

## Meetings Today
- Acme Corp: Technical assessment review — merchant approved approach (next: contract review)
- TechCo: Architecture sign-off — integration plan confirmed (next: partner onboarding)

## Merchant Activity Updates
- Acme Corp: Technical assessment completed — awaiting contract review
- TechCo: Architecture finalized — partner onboarding scheduled for next week
- BetaShop: Launch blockers resolved — health status improved to Yellow

## Next Week Preview
- **Monday:** Acme Corp contract review call (10am), BetaShop launch checkpoint (2pm)
- **Tuesday:** TechCo partner onboarding kickoff (11am)
- **Wednesday-Friday:** Follow-up calls, partner coordination, launch prep
- Top 3 priorities for next week:
  1. Support Acme Corp contract review (closes this week)
  2. Kick off TechCo partner onboarding
  3. Monitor BetaShop launch progress (Yellow health)

## Action Items Before Next Week
- [ ] Send Acme Corp technical assessment summary
- [ ] Prepare TechCo partner onboarding materials
```

---

## Weekly Tracking Notes

**File:** `current-w-priorities.md`

**Format:** Append daily notes throughout the week (auto-created each Monday, replaced following Monday)

```markdown
# Current Week Priorities - Week of [Date]

## Monday, [Date]
- [Brief note about focus/priorities]

## Tuesday, [Date]
- [Brief note about focus/priorities]

## Wednesday, [Date]
- [Brief note about focus/priorities]

## Thursday, [Date]
- [Brief note about focus/priorities]

## Friday, [Date]
- [Brief note about focus/priorities]
```

**Example:**
```markdown
# Current Week Priorities - Week of Feb 9, 2026

## Monday, Feb 9
- Focus: Acme Corp discovery, TechCo architecture, BetaShop blockers

## Tuesday, Feb 10
- Focus: Acme Corp assessment draft, TechCo review, BetaShop follow-up

## Wednesday, Feb 11
- Focus: Complete TechCo assessment, Acme Corp follow-up, BetaShop monitoring
```

---

## Editions Awareness Integration

**When to Include:** Check for recent Editions announcements within 30 days of release.

**Format in Briefing:**
```markdown
## 📦 Recent Platform Updates
- [Feature Name] now available — relevant for [Merchant Name(s)]
  - [Brief context: why this matters for the merchant]
```

**Example:**
```markdown
## 📦 Recent Platform Updates
- B2B Checkout Extensibility now available — relevant for TechCo
  - Enables custom payment terms integration with Global-E
- Advanced Flow Triggers now available — relevant for Acme Corp
  - Supports complex order routing requirements discussed in discovery
```

**Integration Points:**
- **Morning Briefing:** Include if relevant for today's meetings
- **End of Day:** Include if relevant for next day/week's priorities
- **Solutions Architect:** Reference Editions timeline for "coming soon" capabilities

---

**Version:** 1.0.0 — Extracted from orchestrator.mdc v9.5
