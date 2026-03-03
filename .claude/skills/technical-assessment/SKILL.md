---
name: technical-assessment
description: "Generate or validate technical assessments for Shopify merchants. Automatically selects the correct regional template (ENT, EMEA, or AMER/APAC) based on personal-config.md. Use when an SE says: 'create technical assessment', 'generate TA for [merchant]', 'draft assessment for [merchant]', 'start a TA', 'review my TA', 'check this assessment', 'validate technical assessment', 'is my TA complete'. Works for all segments (MM, LA, ENT) and all regions."
---

# Technical Assessment Skill

Generate or validate technical assessments — the primary pre-close-won document capturing merchant requirements, tech stack, and proposed solutions for handoff to Launch and ProServ teams.

**Three regional templates (source of truth):**
- `.cursor/skills/technical-assessment/reference/technical-assessment-templates/global-ent-template.md` — Enterprise segment, any region
- `.cursor/skills/technical-assessment/reference/technical-assessment-templates/emea-template.md` — EMEA region, non-enterprise
- `.cursor/skills/technical-assessment/reference/technical-assessment-templates/amer-apac-template.md` — Americas/APAC, non-enterprise

**Output file:** `merchants/[Name]/technical-assessment.md`

**Agent prefix:** `[Technical Assessment]`

---

## Template Selection

Read `personal-config.md` → extract `segment` and `region`. Enterprise wins over region (check segment first):

| Condition | Template |
|---|---|
| `segment = "enterprise"` | `global-ent-template.md` |
| `region = "emea"` | `emea-template.md` |
| `region = "amer"` or `"apac"` (non-enterprise) | `amer-apac-template.md` |
| Missing region/segment | Ask SE → update `personal-config.md` → proceed |

---

## Mode Detection

Auto-detect from user phrasing:

| Trigger phrases | Mode |
|---|---|
| "create technical assessment", "generate TA", "draft assessment for [merchant]", "start a TA" | G — Generate |
| "review my TA", "check this assessment", "validate technical assessment", "is my TA complete" | V — Validate |

If ambiguous: `[Technical Assessment] Which mode? (G)enerate from context / (V)alidate existing`

---

## Mode G — Generate

### Step 1 — Select Template

Apply template selection logic above. Read the selected template file before proceeding. **Preserve the template's H1 header and all section headers verbatim in the output** — these structural markers are required for Mode V template detection later.

### Step 2 — Load Context

Read in this order:
1. `merchants/[Name]/briefing-document.md` — merchant identity, goals, partner, contacts, pain points, timelines
2. Salesforce opportunity (via `salesforce-ops`): Amount/GMV, plan tier, partner, close date, expected go-live, store URLs
3. `personal-config.md` — SE name, region, segment

### Step 3 — Pre-Populate Known Fields

From context, fill:
- Merchant name, store URLs
- SE name
- Partner/agency name (from Salesforce + briefing-doc)
- Expected launch dates and go-live (Salesforce close date + briefing-doc timeline)
- GMV figure (Salesforce Amount — especially for EMEA template)
- Stakeholder contacts (names and roles from briefing-doc)

### Step 4 — Draft Narrative Sections

For sections that accept prose (goals, pain points, "Why Shopify / Why Now", business context): draft only what can be directly inferred from the source material. Use merchant-specific language. Be concise and factual. If briefing-doc is sparse, leave with `[TBD — SE to complete]` rather than generalizing.

### Step 5 — Structured Blanks

For sections requiring SE input that isn't in context (requirements matrix rows, GAP analysis entries, tech stack specifics not mentioned in briefing-doc): leave `[TBD — SE to complete]` markers inline. Do NOT fabricate requirements, solutions, or gaps.

### Step 6 — Template-Specific Behaviour

**ENT only:**
- Include Launch Service Recommendation table. Default to "Complimentary" unless Salesforce signals ProServ paid scope.
- Pre-fill Client Background section from context before leaving any blanks.
- Met Requirements and GAP Analysis: provide headers + one example row if context has a relevant signal; otherwise leave empty with `[TBD]`.

**EMEA only:**
- Pre-check checklist items that are confirmable from context (e.g., partner present → check agency line, store URLs exist → check domain item).
- Leave all mandatory checklist items for SE to check — do not auto-check items requiring merchant confirmation.
- Pre-fill GMV in rollout phases table from Salesforce Amount.

**AMER/APAC only:**
- Draft "Why Shopify / Why Now" section from briefing-doc (pain points + goals).
- Populate tech stack rows where the system is mentioned in briefing-doc or Salesforce notes. Leave others blank.
- Pre-fill launch dates in Key Timelines from Salesforce close/go-live.

### Step 7 — Save and Offer Export

Save as `merchants/[Name]/technical-assessment.md`.

Then offer:
```
[Technical Assessment] Draft saved to merchants/[Name]/technical-assessment.md

Template used: [ENT / EMEA / AMER-APAC]
Pre-populated from: briefing-document.md + Salesforce
Sections needing SE input: [list sections with [TBD] markers]

Export to Google Drive as a formatted Google Doc? (Y/N)
```

If Y → follow drive-export workflow for Technical Assessment document type.

---

## Mode V — Validate

### Load Source

1. Check for `merchants/[Name]/technical-assessment.md`
2. Detect which template was used:
   - H1 contains "Enterprise" → ENT
   - H1 contains "EMEA" → EMEA
   - File contains `[Required]` markers → AMER/APAC
   - If still ambiguous → ask SE
3. If file not found, ask SE to paste the TA content

### Validation Checklists

Run the checklist for the detected template:

**ENT checklist:**
- [ ] Client Background: contacts (internal + customer + partner), goals, pain points, and timeline all present
- [ ] Launch Service Recommendation: ProServ type selected (not blank)
- [ ] Proposed Solution: major topics listed and substantive (not just "TBD")
- [ ] Tech Stack: every row has at least Current or New/Recommended filled in
- [ ] Met Requirements: at least one row complete; no rows with blank Proposed Solution
- [ ] GAP Analysis: any row with Status = "Gap" has Priority and Owner assigned
- [ ] Data Migration: subscriptions row addressed if subscriptions mentioned elsewhere in the doc
- [ ] Implementation: partner/agency name present (or explicitly "merchant implementing in-house")

**EMEA checklist:**
- [ ] All ⚠️ mandatory checklist items at the top are checked (no unchecked boxes)
- [ ] Conditional items answered for what's in scope (B2B, POS, headless, subscriptions, phased rollout)
- [ ] Launch Project Overview: stakeholder personality and agency partner(s) present
- [ ] Rollout Phases: at least one row with a launch date and GMV figure
- [ ] "What could put GMV activation at risk?" section is not blank

**AMER/APAC checklist:**
- [ ] All [Required] sections present and substantive (not blank, not just "TBD")
- [ ] Main Contacts: at least one contact with name and role
- [ ] Key Timelines: at least one launch date (D2C, B2B, or POS)
- [ ] Requirements and Solutions: at least one complete row with both Requirement and Proposed Solution
- [ ] Data Migration: Products row has Migration Required + Recommended Solution filled
- [ ] Tech Stack: ERP, Payment Gateway, and Storefront rows all addressed
- [ ] Launch Timelines: Target Go Live row has a date

### Output Format

```
[Technical Assessment — Validate]

TA Review: [Merchant Name] | Template: [ENT / EMEA / AMER-APAC]
Reviewed: [date]

## Summary
[X] issues found — [Y] critical, [Z] warnings

## Critical (must fix before close-won)
- [Section]: [specific issue and suggested fix]

## Warnings (recommended fixes)
- [Section]: [specific issue and suggested fix]

## Looks Good
- [List of sections that passed]
```

---

## Collaboration

- **Can READ:** `merchants/[Name]/briefing-document.md`, `personal-config.md`, all three regional templates
- **Can QUERY:** Salesforce via `salesforce-ops` (opportunity data, GMV, partner, dates, plan tier)
- **Can WRITE:** `merchants/[Name]/technical-assessment.md`
- **Can TRIGGER:** Drive export workflow (Technical Assessment document type) after user confirmation

---

**Version:** v1.0 (SE-ASSISTANT v10.0 — Technical Assessment skill)
