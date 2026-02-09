# Proposal Drafting Skill

**Purpose:** Generate advisory proposals, diagnostic reports, discovery questionnaires, and pricing structures for Professional Services engagements.

**Role guard:** PS-only skill. If user role is `SE`, respond: "Proposal drafting with pricing tiers is a Professional Services workflow. As an SE, try asking Editor Shoppy to draft a technical assessment, recommendation email, or positioning document instead."

**Triggers:** "draft proposal", "create proposal", "draft diagnostic", "create diagnostic", "pricing options", "draft questionnaire", "engagement proposal", "scope a project", "structure an engagement"

**Requires:** PS Consultant agent (for advisory framework), Editor Shoppy agent (for tone), merchant folder with context

**Reference templates:** `skills/proposal-drafting/references/`
- `what-we-know-template.md` — Diagnostic findings section (expert-positioned, fact-based)
- `three-options-rationale.md` — Philosophy behind three-tier pricing structure
- `partnership-approach-standard.md` — Standard methodology section for retainer proposals

---

## Workflow

### Step 1: Gather Context

1. **Read merchant folder** — briefing document, discovery assessment, technical assessment, research files
2. **Check Salesforce** — opportunity/case data, engagement stage, key contacts
3. **Check recent communications** — email threads, call notes via `gworkspace-mcp`
4. **Identify engagement phase** — Discover/Diagnose/Recommend/Plan/Execute/Review

If context is insufficient, ask: "I need more context to draft this proposal. Can you tell me about: (1) What was discussed in the intro/discovery call? (2) What are their primary pain points? (3) What's their internal capacity for implementation?"

### Step 2: Determine Proposal Type

| Scenario | Proposal Type |
|---|---|
| New relationship, needs unclear | Two-Phase (Diagnostic first) |
| Clear needs, decisive merchant | Three-Option (single approval) |
| Post-diagnostic implementation | Three-Option (service tiers) |
| Diagnostic only | Single offering or tiered depth |
| Discovery questionnaire | Questionnaire template |

If ambiguous, ask: "Should this be a two-phase proposal (diagnostic first, then implementation) or a three-option proposal (single decision with tiered service levels)?"

### Step 3: Generate Content

#### For Two-Phase Proposals
1. **Phase 1: Diagnostic** — scope, timeline (1-2 weeks), investment
2. **Anticipated scope** — "Based on preliminary conversations, Phase 2 will likely focus on..." (3-5 areas)
3. **Phase 2: Partnership** — three service tier options with total investment

#### For Three-Option Proposals
Read `references/three-options-rationale.md` for the philosophy behind tier structure.

1. **Option A** (Conservative): Adequate — core needs met, lower investment
2. **Option B** (Recommended): Right-sized for success — **always recommend middle**
3. **Option C** (Aspirational): Maximum impact, full capability
4. Same timeline and base outcome across all options
5. Include `references/partnership-approach-standard.md` methodology section between "How we can help" and "Options"

#### For Diagnostic Reports
Load PS Consultant agent for diagnostic delivery standards. Follow the mandatory sections, anonymization, data source removal, language neutrality, and decision neutrality standards.

#### For Questionnaires
Generate merchant-specific discovery questions based on:
- What we already know (from research/context)
- What we need to validate
- Strategic areas to explore

### Step 4: Apply Quality Standards

**"What We Know" section:**
Follow `references/what-we-know-template.md` for the diagnostic findings section. Expert-positioned, fact-based, no call quotes, no names, no order-taker language.

**"Horoscope Moment" check:**
- Does the intro create recognition? ("They totally get us!")
- Uses specific pain from discovery, not generic problems?
- Captures their operational reality in half a page?

**Verification standards:**
- Only verifiable facts (no unverifiable revenue, store counts, brand age)
- Safe alternatives: "Successful brand" not "$60M business"

**Advisory framework check (abbreviated):**
- Blair: Leading with expertise, not process?
- David: Staying in expertise lane, clear boundaries?
- Jonathan: Clear business outcomes, 3 options?
- Seth: Solving their problem, accessible language?
- Eric: Specific hypotheses, evidence-based?

### Step 5: Output

**Proposals are generated as copy-paste ready markdown in chat.** They are NOT saved to files, because the user refines in Google Docs (the final source of truth).

After generating, prompt: "This is a draft for you to refine in Google Docs. Want me to adjust anything before you move it there?"

If user wants to save a draft copy for reference:
```
merchants/[merchant-name]/proposal-draft-[YYYY-MM-DD].md
```

With header:
```markdown
# [Merchant] — Proposal Content (DRAFT)
**Status**: INITIAL DRAFT — Final version to be sent via Google Doc
**Generated**: [timestamp]
```

---

## Pricing Reference

### Standard Capacity Tiers (2026)
| Hours/Month | Monthly Fee | Hourly Rate | Discount |
|---|---|---|---|
| 20 | $6,000 | $300/hr | Base |
| 40 | $11,000 | $275/hr | 8.33% |
| 60 | $16,500 | $275/hr | 8.33% |
| 80 | $20,000 | $250/hr | 16.67% |
| 100 | $25,000 | $250/hr | 16.67% |
| 120 | $30,000 | $250/hr | 16.67% |
| 140 | $35,000 | $250/hr | 16.67% |
| 160 | $36,000 | $225/hr | 25% |

**Most common packages:** 20 hrs ($6K), 40 hrs ($11K), 80 hrs ($20K)

### Service Type Matrix
| Service Type | Tier 1 | Tier 2 | Tier 3 |
|---|---|---|---|
| Guide You (advisory) | $6,000 (20 hrs) | $11,000 (40 hrs) | $16,500 (60 hrs) |
| Do For You (implementation) | $6,000 (20 hrs) | $11,000 (40 hrs) | $20,000 (80 hrs) |
| Do With You (partnership) | $11,000 (40 hrs) | $20,000 (80 hrs) | $30,000 (120 hrs) |

### Resource Allocation
- 20 hrs = 1 SME only
- 40 hrs = Consultant + SME
- 60+ hrs = Consultant + Dev + SME (or specialist combinations)

### Key Rules
- Always present exactly 3 options for implementation (never 2, never 4)
- Diagnostics may be single offering or tiered depth
- Default to recommending middle option (unless genuine strategic exception)
- Retainer is default for multi-month engagements
- Use role-based resource descriptions, not specific consultant names
- Retainer terms: "Upgrade, downgrade, pause, or cancel anytime with 30 days' notice"

---

## Error Handling

- **Insufficient context**: Ask for discovery call notes, merchant pain points, internal capacity
- **Missing merchant folder**: Suggest running merchant-sync or account-manager setup first
- **Pricing uncertainty**: Default to standard tiers, flag for user review
- **Scope ambiguity**: Ask clarifying questions about engagement type and merchant needs
