# Shopify Field Assistant Changelog

## v10.0.0 — Constellation Architecture + Cursor 2.4 Best Practices (February 2026)

**Major architectural overhaul.** Complete rewrite from monolithic rules to a composable stack using Cursor 2.4 primitives: lean rules, progressive-loading skills, subagents, and glob-based context. ~80% context reduction per interaction, 19 skills, 4 subagents, 4 rules.

### Architecture

| Primitive | Count | Purpose |
|-----------|-------|---------|
| Rules | 4 | Always-on context (core, merchant, task, research) |
| Subagents | 4 | Context-isolated parallel execution (platform, competitive, solution, call-eval) |
| Skills | 19 | Progressive-loading workflows (briefing, sync, research, coaching, etc.) |

**Key principles:**
- Rules = always-on context ONLY
- Skills = workflows + routing logic (Cursor routes automatically via skill descriptions)
- Subagents = context-isolated research and evaluation specialists

### New Skills

- **`technical-assessment`** — Generate or validate TAs with automatic regional template selection (ENT/EMEA/AMER-APAC). Two modes: Generate (pre-populate from merchant context) and Validate (template-specific completeness checks).
- **`vtp-generator`** — Generate, guide, or validate Vetted Technical Plans for Enterprise deals. Three modes: Generate, Guided Assist (section-by-section Q&A), Validate. ENT guard included.
- **`drive-export`** — Export technical assessments and VTPs to Google Drive as formatted Google Docs.
- **`privacy-advisor`** — Privacy guidance for merchant conversations. 60-entry knowledge base covering GDPR, DPAs, cross-border transfers, AI privacy. Two modes: direct Q&A and batch questionnaire processing.
- **`competitive-intelligence`** — Battle cards, S.T.A.R. positioning, tier-based objection handling.
- **`editor-shoppy`** — Content drafting, editing, Shopify values alignment.
- **`product-feedback`** — Product gap documentation for Salesforce.
- **`salesforce-ops`** — Salesforce writes + merchant folder lifecycle management.
- **`se-coach`** — Challenger, Demo2Win coaching, Enneagram-tailored development.
- **`solutions-architect`** — Platform expertise, API research, architecture patterns.
- **`workspace-review`** — OODA-style systematic improvement loop.
- **`merchant-research`** — BigQuery-powered analysis (conversion, acquisition, catalog, apps, performance).

### New Subagents

- **`platform-researcher`** — Shopify features, pricing, APIs, high-risk validation
- **`competitive-researcher`** — Klue, Vault, SENTRAL intelligence gathering
- **`solution-designer`** — Technical architecture design, solution hierarchy
- **`call-evaluator`** — Competency ratings, scorecards, coaching frameworks

### Regional Assessment Templates

Technical assessment template split into 3 region/segment-specific variants:
- `global-ent-template.md` — Enterprise segment + $10M+ deals
- `emea-template.md` — EMEA region (compliance focus)
- `amer-apac-template.md` — Americas/APAC + LA/MM/XS/Retail

### Infrastructure

- **BigQuery Query Library** (`queries/`) — 48+ validated SQL files for merchant research
- **SENTRAL rebrand** — All user-facing references updated from SE-NTRAL to SENTRAL
- **Fellow MCP integration** — Meeting notes enrichment (read-only)
- **Gumloop flow routing** — Separate flows for Opportunities vs Cases, troubleshooting guide
- **Workspace validation suite** — Automated integrity checking
- **`.cursorignore`** — Proper file exclusion for Cursor indexing

### Migration from v9.5

| | v9.5 (previous) | v10.0 |
|---|---|---|
| Rules | 9 monolithic MDC files (7,937 lines) | 4 lean rules (~274 lines) |
| Agents | None | 4 subagents |
| Skills | None | 19 skills |
| Context per interaction | ~1,900 lines | ~200-400 lines |

Zero capability loss — every feature from v9.5 has been migrated and expanded.

---

### Development History

<details>
<summary>Internal development versions (click to expand)</summary>

#### Staging: Constellation Architecture (Feb 9-12)
- v10.0.0-dev: Composable 4-layer stack, progressive loading, 93% context reduction
- v10.1.0-dev: ProServe integration (SE + PS unified), BigQuery library
- v10.3.0-dev: Feature parity fixes, restored SA patterns + SE Coach evaluation

#### Staging: Cursor 2.4 Migration (Feb 11-18)
- v11.0.0-dev: Initial 20-subagent decomposition (superseded by v11.1 after QA)
- v11.1.0-dev: Restructured to 4 rules + 4 subagents + 15 skills
- v11.1.1-dev: SENTRAL rebrand + Privacy Advisor
- v11.1.2-dev: Drive Export + Regional Assessment Templates
- v11.1.3-dev: VTP Generator
- v11.2.0-dev: Technical Assessment skill

</details>

---

## v9.5.1 - February 10, 2026

### SE-NTRAL MCP Search Scope Fix

**Summary:** Restricted SE-NTRAL MCP search to `search_site` (site_id: `se-ntral`) only. `search_global` is now explicitly prohibited.

**Problem:** `search_global` searches across all indexed Quick sites, not just SE-NTRAL. This caused cross-site data leakage — results from other Quick sites were returned alongside SE-NTRAL content.

**Solution:** Added hard guardrail requiring `search_site` (site_id: `se-ntral`) only. `search_global` is now explicitly prohibited.

**Changes:**
- SE-NTRAL ops skill — Search scope guardrail with explicit `search_global` prohibition
- SE-NTRAL reference — New Section 0: Search Scope Guardrail (CRITICAL) with rationale and context

---

## v9.2.3 (February 4, 2026)

- Task creation hardening, MCP troubleshooting escalation fixes

## v9.2.2 (February 3, 2026)

- MCP troubleshooting hardening (token diagnostics)

## v9.2.1 (February 3, 2026)

- MCP troubleshooting hardening (pypi.shopify.io fix)

## v9.3 (January 2026)

- Quick CLI setup for SE-NTRAL MCP, PDF processing, merchant archiving, SE compensation model context

## v9.2 (January 2026)

- Task manager foundations, Product Feedback capability, MDC context optimization
