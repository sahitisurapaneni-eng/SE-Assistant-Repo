---
name: vtp-generator
description: "Generate, assist with, or validate Vetted Technical Plans (VTPs) for Enterprise deals. VTPs are post-sales handoff documents that define the aligned technical strategy between Shopify and a merchant before implementation begins. Use when an SE says: 'generate VTP', 'create VTP for [merchant]', 'draft VTP', 'walk me through VTP', 'help me fill out VTP', 'guide me through the VTP', 'review my VTP', 'check this VTP', 'validate VTP'. ENT deals only — automatically warns if segment is not enterprise."
---

# VTP Generator

## Overview

Create and manage Vetted Technical Plans (VTPs) — post-sales, pre-implementation alignment documents for Enterprise merchants.

**Operational modes:**
- **Mode G:** Generate a full VTP draft from existing merchant context
- **Mode A:** Guided section-by-section assist (interactive Q&A)
- **Mode V:** Validate an existing VTP for gaps and risks

**Template reference:** `reference/Shopify VTP [TEMPLATE] V2.1 - DRAFT.md`

**Output file:** `merchants/[Name]/vetted-technical-plan.md`

**Agent prefix:** `[VTP Generator]`

---

## ENT Guard

Before any mode, check `personal-config.md` for `segment`:

```
[VTP Generator] Note: VTPs are designed for Enterprise-tier deals.
This merchant appears to be on [segment] plan. Confirm they are on
the Enterprise plan before proceeding. Continue? (Y/N)
```

If segment = "enterprise" or user confirms → proceed. Otherwise stop.

---

## Mode Detection

Auto-detect from user phrasing:

| Trigger phrases | Mode |
|---|---|
| "generate VTP", "create VTP", "draft VTP for [merchant]" | G — Generate |
| "walk me through", "help me fill out", "guide me through VTP" | A — Assist |
| "review my VTP", "check this VTP", "validate VTP" | V — Validate |

If ambiguous: `[VTP Generator] Which mode? (G)enerate from context / (A)ssist guided / (V)alidate existing`

---

## Mode G — Generate

Draft a complete VTP from existing merchant context.

### Step 1 — Load Context

Read in this order:
1. `merchants/[Name]/briefing-document.md` — merchant identity, goals, partner, stakeholders, timeline
2. `merchants/[Name]/technical-assessment.md` — tech stack, commerce model (D2C/B2B/POS/hybrid), integration landscape, gaps
3. Salesforce opportunity (via `salesforce-ops` query): Amount, plan tier, partner, expected close/go-live
4. `personal-config.md` — SE name, region

### Step 2 — Section Detection

Determine which Solution Outline sections apply based on context. Mark others N/A:

| Section | Include if... |
|---|---|
| Storefronts | Always (all deals have a storefront decision, even if "no storefront") |
| Product Data & Configuration | Always |
| Payments, Taxes & Checkout | Always |
| Subscriptions | Context mentions subscriptions, recurring billing, Recharge, Ordergroove |
| B2B Commerce | Context mentions B2B, wholesale, buyer portal, draft orders, companies |
| Retail & POS | Context mentions POS, retail locations, in-store |
| Inventory & Locations | Always |
| Order Management | Always |
| Customer Accounts & Identity | Always |
| Other Integrations | Always |

If a section is genuinely N/A (e.g., no POS), include it with: `There will be no [section] commerce included in this implementation.`

If key signals are missing, ask the SE before proceeding: `[VTP Generator] I don't see B2B signals in the context. Is B2B in scope for this deal? (Y/N/Unsure)`

### Step 3 — Draft Each Section

For each section, synthesize merchant-specific language using:
- Merchant details from context (Step 1)
- Matching example language from `reference/Shopify VTP [TEMPLATE] V2.1 - DRAFT.md` (read template; ignore all DELETE/INSTRUCTION paragraphs — use the EXAMPLE LANGUAGE blocks as guides)
- Scope exclusions where appropriate (document what's out, not just what's in)

**Drafting principles:**
- Write in third person ("Merchant will...", "[Partner] will...")
- Be specific: name actual systems (e.g., "Avalara", "Recharge", "NetSuite via Celigo")
- Include both included AND excluded scope for complex areas (payments, subscriptions, data migration)
- Flag enterprise-only features explicitly: "This capability is exclusively included on the Enterprise plan."
- For partner-owned scope: "The exact implementation will be determined between [Merchant] and [Partner] and remains outside the scope of this Vetted Technical Plan."

### Step 4 — Build Supporting Sections

**Professional Services block:**
- Enterprise plan → Complimentary Implementation Consulting (include full deliverables block from template)
- Plus plan → Partner Powered Implementation block

**RACI:** Default Shopify = C,I | Merchant = A | Partner = R. Adjust if Shopify ProServ is involved (Shopify = R for that row).

**Merchant Stakeholders table:** Pull names/roles from briefing-document.md if available; otherwise leave blanks with role descriptions intact.

**Project Scope — "Not included":** Always include relevant exclusions. At minimum, reference:
- Data migration execution by Shopify
- Any features/brands not part of current deal scope
- Solutions designed in future phases

### Step 5 — Save and Offer Drive Export

Save output as `merchants/[Name]/vetted-technical-plan.md` using the structure below.

Then offer:
```
[VTP Generator] Draft saved to merchants/[Name]/vetted-technical-plan.md

Export to Google Drive as a formatted Google Doc? (Y/N)
```

If Y → follow drive-export workflow for VTP document type.

---

## VTP Markdown Structure

Use this structure when writing `vetted-technical-plan.md`:

```markdown
# Vetted Technical Plan: [Merchant Name]

| Customer | | | | | |
|---|---|---|---|---|---|
| Contact Name: | [name] | Email: | [email] | | |
| Shopify SE: | [SE name] | | | | |

[Project description paragraph — merchant identity, strategic initiative, current platform, expected impact]

## Project Scope

The scope of the project will include the following:

- Shopify will provision and make available to [company] [#] organization to manage their stores
- [Brands] will be migrated to Shopify: [list]
- Launch partner: [name] OR Merchant does not intend to partner with an SI at this time.
- Markets/currencies launching: [list]
- Target initial go-live date: [date]
- [Other scope elements]

Not included in current project scope:

- [Exclusion 1]
- [Exclusion 2]

## Key Timelines

| Store or Brand Name | Estimated Launch Date | High Level Product Areas | Scoped |
|---|---|---|---|
| [brand] | [date] | D2C / B2B / Retail / SPCC | Yes/No |

## Solution Outline

> Please note that any use cases that do not use Shopify Primitive as documented in Shopify external resources and are not provided below, can not be guaranteed as supported.

### Storefronts

[drafted content]

### Product Data and Configuration

[drafted content]

### Payments, Taxes & Checkout

[drafted content]

### Subscriptions

[drafted content or "There will be no Subscription commerce included in this implementation."]

### B2B Commerce

[drafted content or "There will be no B2B commerce included in this implementation."]

### Retail & POS

[drafted content or "There will be no Retail/POS commerce included in this implementation."]

### Inventory & Locations

[drafted content]

### Order Management

[drafted content]

### Customer Accounts & Identity Management

[drafted content]

### Other Integrations

[drafted content]

## Professional Services Summary

[Enterprise: Complimentary Implementation Consulting block]
[Plus: Partner Powered Implementation block]

## RACI Chart

R (Responsible) = the responsible party to complete the task
A (Accountable) = the individual ultimately answerable for the activity or final decision
C (Consult) = the party to provide guidance and best practices
I (Inform) = the party to be informed after task is completed or a decision has been made

| Solution Area | Shopify | [Merchant Name] | [Partner Name] |
|---|---|---|---|
| Storefronts | C,I | A | R |
| Payments & Checkout | C,I | A | R |
| Subscriptions | C,I | A | R |
| B2B Commerce | C,I | A | R |
| Retail & POS | C,I | A | R |
| Inventory & Locations | C,I | A | R |
| Order Management | C,I | A | R |
| Customer Accounts | C,I | A | R |
| Program/Project Management | C,I | A | R |
| Technical Advisory Support | C,I | A | R |

## Merchant Stakeholders

| Role | Primary Responsibilities | Contact Name & Details |
|---|---|---|
| **Executive Sponsor** | Champion the project by aligning organizational goals with outcomes, securing resources, and resolving high-level escalations. | [name] |
| **Business Process Owner** | Oversee business processes to ensure alignment with project objectives, provide input on process changes. | [name] |
| **Lead Technical Stakeholder(s)** | Represent technical interests, oversee integrations, resolve technical issues. | [name] |
| **Project Manager** | Coordinate project activities, liaise between stakeholders, track progress against milestones. | [name] |

## Appendix A

[Add reference documentation if needed.]
```

---

## Mode A — Guided Assist

Walk through the VTP section by section interactively.

### Session Start

```
[VTP Generator — Guided Assist]

I'll walk you through the VTP for [Merchant] section by section.
I'll ask questions, draft each section from your answers, and save
as we go. Type 'skip' to mark a section N/A, 'done' to finish early.

Starting with: Project Description (1/11)
```

### Section Question Scripts

For each section, ask these targeted questions, then draft from answers:

**Project Description:**
- What is [Merchant]'s core business and industry?
- What's the strategic initiative driving this Shopify move? (replatforming, expansion, etc.)
- What platform are they coming from?
- What's the expected business outcome?

**Project Scope:**
- How many brands/stores are in scope?
- Is a partner selected? Who?
- What markets/currencies are launching?
- Target go-live date?
- What is explicitly NOT in scope for this phase?

**Key Timelines:**
- What are all the launch dates? (Phase 1, Phase 2, etc.)
- For each date: which brands/stores, which product areas?

**Storefronts:**
- Headed (Liquid), headless (no Hydrogen), Hydrogen + Oxygen, hybrid, or no storefront (SPCC)?
- Who builds the theme — partner, in-house engineering, or both?
- CMS if headless? (Builder.io, Contentful, Storyblok, etc.)
- Any specific storefront customizations worth flagging?

**Product Data & Configuration:**
- Where is product master? (ERP, PIM like Salsify, Shopify as source of truth?)
- How many products and variants at peak? Any near Shopify limits (2048 variants/product)?
- Using metafields heavily? Any large JSON objects?
- Bundles or combined listings in scope?
- How is pricing managed? (Catalogs, discounts, third-party pricing engine?)

**Payments, Taxes & Checkout:**
- Shopify Payments or third-party gateway? Which countries?
- Any checkout extensions? (delivery date, PO number, document upload, etc.)
- Tax provider: Shopify Tax, Avalara, Vertex, other?
- Fraud solution?
- Any complex payment flows? (B2B payment terms, vaulted cards, ACH?)

**Subscriptions:**
- Are subscriptions in scope?
- New launch or migrating existing subscriptions?
- If migrating: how many? PAN/token migration needed? Which gateway?
- Provider: Shopify Subscriptions App, Recharge, Ordergroove, other?

**B2B Commerce:**
- Is B2B in scope?
- Self-serve buyer portal (OOTB or custom)?
- Draft orders for sales reps?
- Payment terms? (Net 30, etc.)
- Approval workflows?

**Retail & POS:**
- Is POS in scope?
- How many retail locations?
- Any custom POS extensions? (employee discounts, cash handling, item holds, etc.)
- Will retail locations fulfill online orders?

**Inventory & Locations:**
- How many inventory locations?
- External IMS or Shopify as source of truth?
- Order routing needs? (Order Routing Extensions?)
- BOPIS in scope?

**Order Management:**
- Shopify as OMS or external? (NetSuite, Microsoft Dynamics, Manhattan, iOM, etc.)
- Bidirectional integration? What connector/middleware?
- Any complex fulfillment flows?

**Customer Accounts:**
- New or Classic customer accounts?
- SSO or external IdP? (Okta, Auth0, PING?)
- Customer account extensions planned?

**Other Integrations:**
- Full tech stack list (ERP, WMS, PIM, loyalty, marketing, analytics, etc.)?
- Any integration not covered above?

### Progress Indicator

Show after each section:
```
[VTP Assist] Section 5 of 11 complete: B2B Commerce ✓
Next: Retail & POS (6/11) — type 'skip' to mark N/A
```

### Session End

When all sections are done:
```
[VTP Generator — Guided Assist] Complete

All sections drafted. Saving to merchants/[Name]/vetted-technical-plan.md...
✓ Saved.

Export to Google Drive as a formatted Google Doc? (Y/N)
```

---

## Mode V — Validate

Review an existing VTP for completeness, consistency, and risk.

### Load Source

1. Check for `merchants/[Name]/vetted-technical-plan.md`
2. If not found, ask SE to paste the VTP content

### Validation Checklist

Run these checks per section:

**Header & Intro:**
- [ ] Contact name and email present
- [ ] SE name present
- [ ] Project description is substantive (not placeholder)

**Project Scope:**
- [ ] Partner named (or explicitly stated as undecided with risk noted)
- [ ] At least one go-live date stated
- [ ] "Not included" section has entries (warn if empty)
- [ ] Markets/currencies listed

**Key Timelines:**
- [ ] At least one row with a date and product area
- [ ] All phases in the deal are represented

**Solution Outline (per section):**
- [ ] Each in-scope section has substantive content (not just "TBD")
- [ ] Custom solutions reference partner ownership: "will be implemented by [Partner]... remains outside the scope of this Vetted Technical Plan"
- [ ] Enterprise-only features are flagged: "exclusively included on the Enterprise plan"
- [ ] Subscription migration section (if applicable) details PAN migration plan and timeline

**Professional Services:**
- [ ] Block matches plan tier (Enterprise = Complimentary, Plus = Partner Powered)
- [ ] No manual edits to the block (instruction says "Do not edit this section otherwise")

**RACI:**
- [ ] Every row has R and A assigned
- [ ] No rows with only C or I (someone must be Responsible)

**Merchant Stakeholders:**
- [ ] All 4 key roles present (Executive Sponsor, Business Process Owner, Lead Technical, PM)

### Output Format

```
[VTP Generator — Validate]

VTP Review: [Merchant Name]
Reviewed: [date]

## Summary
[X] issues found — [Y] critical, [Z] warnings

## Critical Issues (must fix before sharing)
- [Section]: [specific issue and suggested fix]

## Warnings (recommended fixes)
- [Section]: [specific issue and suggested fix]

## Looks Good
- [List of sections that passed all checks]
```

---

## Collaboration

- **Can READ:** `merchants/[Name]/briefing-document.md`, `technical-assessment.md`, `personal-config.md`
- **Can READ:** `reference/Shopify VTP [TEMPLATE] V2.1 - DRAFT.md` (example language source)
- **Can QUERY:** Salesforce via `salesforce-ops` (opportunity data, plan tier, partner, go-live)
- **Can WRITE:** `merchants/[Name]/vetted-technical-plan.md`
- **Can TRIGGER:** Drive export workflow (VTP document type) after user confirmation

---

**Version:** v1.0 (SE-ASSISTANT v10.0 — ENT VTP integration)
