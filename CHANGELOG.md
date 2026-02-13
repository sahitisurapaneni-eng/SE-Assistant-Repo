# SE Assistant Changelog

## v10.1.1 — Fellow MCP Integration (February 13, 2026)

**Meeting transcript enrichment with human-curated Fellow notes.**

### Fellow MCP Integration
- **READ-ONLY Fellow MCP server** — Enriches Gemini transcripts with human-curated notes, action items, and AI summaries from Fellow.app
- **Automatic DIFF + MERGE** — Google Meeting ID links transcript + Fellow note; intelligent deduplication avoids content redundancy
- **Provenance marking** — All Fellow content tagged with `*(Fellow)*` for clear source attribution
- **Graceful fallbacks** — Transcript-only mode when Fellow unavailable or no matching note exists
- **merchant-sync skill integration** — Fellow notes automatically checked during meeting transcript extraction (Step 4)
- **Comprehensive documentation** — Dedicated `fellow-integration.md` reference doc with DIFF logic, merge algorithm, and error handling
- **MCP setup guide** — OAuth instructions, tool reference, and troubleshooting in `mcp-templates.md`

### Files Modified
- `.cursor/skills/merchant-sync/SKILL.md` — Fellow MCP workflow integration
- `.cursor/skills/merchant-sync/references/fellow-integration.md` — NEW: Dedicated Fellow integration reference
- `.cursor/skills/merchant-sync/references/sync-protocol.md` — Meeting notes template with Fellow source tagging
- `.cursor/skills/troubleshooting/references/mcp-templates.md` — Fellow MCP configuration and setup guide

---

## v10.0.0 — Constellation Launch Readiness (February 12, 2026)

**Major overhaul incorporating Cursor 2.4 best practices, hybrid subagent architecture, and comprehensive UX/governance improvements.**

### Hybrid Architecture (Cursor 2.4)
- **4 new subagents** (`.cursor/agents/`): `platform-researcher` (fast model), `competitive-researcher` (fast model), `solution-designer`, `call-evaluator` — focused execution with model selection
- **Existing rules preserved** for routing/identity — hybrid approach keeps proven routing while adding parallelisable subagents
- **6 new skills**: `competitive-intelligence`, `editor-shoppy`, `product-feedback`, `salesforce-ops`, `se-coach`, `solutions-architect`
- **YAML frontmatter** added to all skills for Cursor 2.4 routing compatibility

### Ecosystem Documentation
- **`reference/se-assistant-ecosystem.md`** — Full documentation of SE Assistant + SE-NTRAL relationship, architecture, update flow, recommended Cursor settings
- **Core rule ecosystem awareness** — SE Assistant now understands its own purpose and relationship to SE-NTRAL

### Contribution Guidelines
- **`CONTRIBUTING.md`** — Branch naming, PR workflow, product owners (BenHomerShopify, WilliamBedard), SE-NTRAL impact checklist
- **Core rule contribution awareness** — guides users building new features on branch naming, PR process, and SE-NTRAL impact

### Information Source Hierarchy
- **4-tier source classification** in core rule: Tier 1 (Verified — Help Docs, Dev Docs, RFP Microsite), Tier 2 (Authoritative — Salesforce, Changelog), Tier 3 (Communal — SE-NTRAL, Slack, Scout), Tier 4 (External — web search)
- **RFP/RFI protocol** added to Solutions Architect — vault-set-search first for formal responses
- **Confidence indicators**: Verified, Likely, Inferred, Unknown

### Anti-Hallucination Hardening
- **Uncertainty language standards**: "I don't know, but can infer...", "I'm not sure, but it could be worth reaching out to...", etc.
- **Reference link protocol**: Every factual claim must include a source link where possible; never fabricate URLs
- **AI self-check** updated with source tier verification and uncertainty flagging

### Response UX Standards
- **`reference/response-formatting.md`** — Central formatting reference for all outputs (code blocks, hyperlinks, attribution)
- **Contextual warmth** — Time-of-day greetings, day-of-week awareness, seasonal awareness, session continuity
- **Hyperlink everything** — Slack profiles, Salesforce records, SE-NTRAL merchants, Help Center articles
- **Code blocks for copy** — All drafted messages in plain code blocks with no language tag for one-click copy

### Intelligent Next-Step Suggestions
- **Contextual suggestions** after key interactions: new merchant creation, sync completion, platform questions, coaching evaluations
- **Copy-friendly prompts** — backtick-wrapped suggestions users can paste directly

### Setup Enhancement
- **Cursor settings check** (Step 1.2) — Model, mode, layout verification during onboarding
- **"Validate my setup"** maintenance flow now includes Cursor settings

### Codebase Cleanup
- **Single version source**: `VERSION` file at root — no hardcoded versions in rules, skills, or README
- **Account-manager rule trimmed** — Salesforce write operations moved to `salesforce-ops` skill
- **vault-set-search** added to MCP environment documentation

---

## v10.3.0 — Feature Parity + Staging Ready (February 11, 2026)

**Complete architectural refactor with full feature parity.** Migrated from monolithic rules to composable skills architecture. Fixed all broken references, restored all critical content, and prepared for staging merge.

### Architecture Migration (v10.0 → v10.3)
- **Monolithic → Composable:** Rules slimmed from 400-2000 lines to 30-80 lines each; detailed logic moved to skill reference files
- **Skills system:** 11 new SKILL.md files with progressive-loading references
- **Glob rules:** `merchant-context.mdc` and `task-context.mdc` auto-attach by file path
- **Deleted:** `workflows/core/`, `workflows/reference/`, `orchestrator.mdc`, `digest.mdc`, `setup-handler.mdc`, `troubleshooting.mdc` — all content migrated to skills

### Bug Fixes — Broken References
- **`.cursor/workspace/tasks.json`** — Fixed 3 broken `workflows/core/` paths → new skill-owned script locations
- **`sync-protocol.md`** — Fixed broken `pdf-to-markdown.py` path
- **`github-cli-setup-guide.md`** — Fixed 3 broken setup-workflow paths

### Restored Content (Lost in v10.0 migration)
- **SA Architecture Patterns** (476 lines) — App Store search, tech stack assessment, POS hardware validation, integration patterns, creative primitive solutions, product feedback, API research
- **SA Regional Solutioning** (102 lines) — D2C vs B2B checkout parity, payments solutioning, plan tier awareness
- **Sidekick Positioning** — AI positioning protocol for merchant conversations
- **SE Coach Evaluation** (182 lines) — Competency scoring, Demo2Win visual checklist, Enneagram coaching, HTML artifact structure

### New Capabilities
- **BigQuery Query Library** (`queries/`) — 48+ validated SQL files for merchant research
- **Merchant Research skill** — Data-driven analysis (conversion, acquisition, catalog, apps, performance)
- **Workspace Review skill** — OODA-style systematic improvement loop
- **Research Methodology rule** — Facts→Patterns→Anomalies→Sources framework
- **`.cursorignore`** — Noise reduction for code indexing

---

## v10.1.0 — ProServe (February 9, 2026)

**Unified field assistant for SE and PS teams.** Integrated Professional Services capabilities from Growth Services Brain, added role-based routing, BigQuery research, and new shared/PS-specific skills.

### Role Recognition System
- **Role-based routing** via `personal-config.md` — SE or PS role determines agent preferences, skill availability, Salesforce field names, and output formats
- **Conflict resolution** — when both roles have workflows for the same trigger, role determines which agent/skill activates
- **Graceful role guards** — PS-only skills explain their purpose to SE users and suggest alternatives

### New Agents
- **PS Consultant** (`ps-consultant.mdc`) — Advisory frameworks (Blair Enns, David Baker, Jonathan Stark), engagement lifecycle (Discover→Diagnose→Recommend→Plan→Execute→Review), diagnostic delivery standards, proposal methodology
- **Research Methodology** (`research-methodology.mdc`) — Shared Facts→Patterns→Anomalies→Sources framework for all data-driven research

### New Skills
- **Merchant Research** — BigQuery-powered analysis (conversion, acquisition, catalog, apps, performance, behavior, customer lifecycle). Uses 48+ validated SQL queries from `queries/` directory
- **Time Tracking** (PS-only) — Calendar-to-JSONL billable time recording, report generation, deduplication
- **Proposal Drafting** (PS-only) — Advisory proposals with 3-option pricing, diagnostic reports, discovery questionnaires, 2026 pricing tiers. Includes reference templates: `what-we-know-template.md`, `three-options-rationale.md`, `partnership-approach-standard.md`
- **Workspace Review** — OODA-style systematic improvement loop: complete outstanding work, identify systemic improvements, document learning

### New Infrastructure
- **BigQuery Query Library** (`queries/`) — 48 validated SQL files: CRO signals (Fabian-validated), performance (Mateusz-validated), working queries for apps, catalog, customer lifecycle, traffic, and more
- **Research types reference** — Maps natural language triggers to specific queries and output formats

### Enhanced Existing Rules
- **Account Manager** — Role-aware Salesforce fields, shop ID resolution for BigQuery, case handoff support
- **Solutions Architect** — Research methodology integration, BigQuery query library awareness
- **Editor Shoppy** — Role-aware tone (SE partnership vs PS advisory), diagnostic delivery guard for PS
- **Competebot** — Role-aware SE-NTRAL queries
- **Merchant Context** — Two-level context caching, temporal boundaries, engagement status indicators, research file naming

### Enhanced Existing Skills
- **Merchant Sync** — Incremental intelligence ("since last check" pattern), data/synthesis separation, delta reporting
- **Daily Briefing** — Standup generation ("standup", "geekbot" triggers), yesterday/today/blockers format
- **Setup** — Role selection step, role-specific Salesforce field configuration, PS-specific initialization (time tracking JSONL)
- **Prioritization** — Role-aware scoring (SE: revenue+probability+urgency, PS: phase+deadline+utilization+health)

### Naming
- Renamed from "SE Assistant" to "Shopify Field Assistant" to reflect unified SE+PS usage
- Version bumped from v10.0.0 to v10.1.0

---

## v10.0.1 — File Consolidation (February 9, 2026)

**Consolidated templates/ and reference/ into skill-owned locations.** Follows progressive-loading pattern: each skill owns its own templates and references.

### Moved to skill `references/` folders

| File | From | To |
|------|------|----|
| `personal-config-template.md` | `templates/` | `skills/setup/references/` |
| `briefing-document-template.md` | `templates/` | `skills/merchant-sync/references/` |
| `git-tracking-fix.md` | `reference/` | `skills/setup/references/` |
| `github-cli-setup-guide.md` | `reference/` | `skills/setup/references/` |
| `mcp-speed-aliases.sh` | `reference/` | `skills/troubleshooting/references/` |

### Moved to shared `reference/`

| File | From | To |
|------|------|----|
| `technical-assessment-template.md` | `templates/` | `reference/` |
| `launch-plan-template.md` | `templates/` | `reference/` |

### Removed

- `templates/` directory — eliminated; contents distributed to skill `references/` or shared `reference/`

### Remaining in `reference/` (shared, not owned by a single skill)

- `shopify-reference-library.md` — used by Solutions Architect across contexts
- `se-playbook-reference.md` — SE-wide methodology reference
- `technical-assessment-template.md` — used by Solutions Architect agent
- `launch-plan-template.md` — SE-specific launch case tracking

### Path references updated

- `solutions-architect.mdc` — template path updated
- `setup/references/setup-workflow.md` — three template path references updated
- `README.md` — shared files section updated

---

## v10.0.0 — Constellation (February 9, 2026)

**Major architectural overhaul.** Migrated from monolithic rules-only system to a composable stack using Cursor's full feature set: lean rules, progressive-loading skills, glob-based context rules, and .cursorignore for clean indexing.

### Architecture Changes

**New composable stack (4 layers):**
- **Layer 1 — Always-Applied Core** (`core.mdc`, ~120 lines): Identity, routing, universal principles. Down from 753-line orchestrator.
- **Layer 2 — Agent-Requested Rules** (6 lean agents, ~100-200 lines each): Identity + decision framework only. Procedures moved to skills.
- **Layer 3 — Glob-Attached Context** (`merchant-context.mdc`, `task-context.mdc`): Auto-attach when working with merchant or task files.
- **Layer 4 — Skills** (7 skills with progressive loading): Workflows load on demand via SKILL.md + references/.

**Context reduction:** ~80% per typical interaction (v9: ~2,800 lines loaded → v10: ~500 lines).

### Rules (`.cursor/rules/`)

| Rule | Type | Lines | Purpose |
|------|------|-------|---------|
| `core.mdc` | alwaysApply | ~120 | Identity, routing, principles |
| `account-manager.mdc` | agent-requested | ~120 | Merchant lifecycle, sync, Salesforce |
| `solutions-architect.mdc` | agent-requested | ~180 | Platform expertise, architecture |
| `editor-shoppy.mdc` | agent-requested | ~150 | Content drafting, values alignment |
| `competebot.mdc` | agent-requested | ~150 | Competitive intelligence |
| `se-coach.mdc` | agent-requested | ~100 | Discovery/demo coaching |
| `merchant-context.mdc` | glob (merchants/**) | ~80 | Auto-attached merchant guidance |
| `task-context.mdc` | glob (tasks/**) | ~50 | Auto-attached task guidance |

### Skills (`.cursor/skills/`)

| Skill | Purpose | Key References |
|-------|---------|---------------|
| `daily-briefing` | Morning + EOD workflows | briefing-format.md |
| `merchant-sync` | Full sync protocol | sync-protocol.md, salesforce-write.md, folder-structure.md |
| `call-prep` | Call preparation digests | digest-format.md |
| `prioritization` | Work prioritization dashboard | scoring-model.md |
| `setup` | SE Assistant onboarding | setup-workflow.md |
| `troubleshooting` | MCP diagnostics | mcp-templates.md |
| `se-ntral-ops` | SE-NTRAL integration | se-ntral-reference.md |

### Removed

- `orchestrator.mdc` (753 lines) → Decomposed into `core.mdc` + skills
- `digest.mdc` (165 lines) → Absorbed into `skills/call-prep/`
- `setup-handler.mdc` (1,121 lines) → Moved to `skills/setup/`
- `troubleshooting.mdc` (972 lines) → Moved to `skills/troubleshooting/`
- `workflows/` directory → Migrated to `skills/` and `reference/`

### New Files

- `.cursorignore` — Excludes merchant raw data from code indexing
- `reference/` — Shared reference docs (migrated from `workflows/reference/`)

### Zero Capability Loss

Every feature from v9.5 has a documented v10 destination. Full audit confirmed across all 7,937 lines of v9 rules.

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
