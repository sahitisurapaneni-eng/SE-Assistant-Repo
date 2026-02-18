# Shopify Field Assistant Changelog

## v11.2.0 — Technical Assessment Skill (February 18, 2026)

**New skill:** `technical-assessment` — Generate or validate technical assessments for any segment and region. Automatically selects the correct regional template (ENT, EMEA, or AMER/APAC) from `personal-config.md` and pre-populates known fields from `briefing-document.md` and Salesforce context before leaving structured blanks for SE input.

**Two operational modes:**
- **Mode G (Generate)** — Selects template, loads merchant context, pre-populates contacts/dates/partner/GMV, drafts narrative sections (Why Shopify/Why Now, goals, pain points), leaves `[TBD — SE to complete]` markers for requirements and tech stack rows not covered by context. Reports which sections need SE input before offering Drive export.
- **Mode V (Validate)** — Detects which template was used (ENT/EMEA/AMER-APAC) and runs template-specific completeness checks. Outputs critical issues (must fix before close-won) and warnings with suggested fixes.

**Template detection in Mode V** uses structural markers: H1 containing "Enterprise" → ENT, H1 containing "EMEA" → EMEA, `[Required]` markers → AMER/APAC.

### Changes
- **Added `technical-assessment` skill** — 185 lines, 2 operational modes, template-specific validation per variant
- **Updated `solution-designer` agent** — Removed 13 lines of embedded TA template selection logic; replaced with single reference to dedicated skill. Removed "assessment" from keyword list to eliminate routing conflict.

---

## v11.1.3 — VTP Generator (February 18, 2026)

**New skill:** `vtp-generator` — Generate, guide, or validate Vetted Technical Plans (VTPs) for Enterprise deals. VTPs are post-sales handoff documents defining the aligned technical strategy between Shopify and a merchant before implementation begins, covering approved solutions, project scope, timelines, RACI, and stakeholder responsibilities.

**Three operational modes:**
- **Mode G (Generate)** — Drafts a full VTP from existing merchant context (`briefing-document.md` + `technical-assessment.md` + Salesforce data). Detects applicable sections automatically (B2B, POS, Subscriptions, etc.), uses vetted Shopify example language from the reference template, and saves to `merchants/[Name]/vetted-technical-plan.md`.
- **Mode A (Guided Assist)** — Section-by-section interactive Q&A with targeted questions per section and a progress indicator. Saves incrementally.
- **Mode V (Validate)** — Audits an existing VTP against a comprehensive checklist (missing contacts, empty scope exclusions, vague custom solution references, incomplete RACI, plan tier mismatch) and outputs annotated critical/warning findings.

**ENT Guard:** Warns and requires confirmation if `personal-config.md` segment ≠ enterprise.

**Drive export:** VTPs can be exported to Google Drive as `Vetted Technical Plan.gdoc` (same folder structure as technical assessments).

### Changes
- **Added `vtp-generator` skill** — 447 lines, 3 operational modes, ENT guard, Drive export offer
- **Added `reference/Shopify VTP [TEMPLATE] V2.1 - DRAFT.md`** — Source template (pre-vetted Shopify example language for all 9 Solution Outline sections)
- **Updated `drive-export` skill** — Added VTP as second supported document type (`vetted-technical-plan.md` → `Vetted Technical Plan.gdoc`); document type auto-detection from trigger phrases

---

## v11.1.2 — Drive Export + Regional Assessment Templates (February 17, 2026)

**New skill:** `drive-export` — Export technical assessments to Google Drive as formatted Google Docs. On-demand sync maintaining local markdown as source of truth. Includes rip-and-replace warnings, automatic folder structure management (SE Name/Merchant Name/Technical Assessment.gdoc), Shopify-wide view permissions, and HTML conversion preserving all template formatting.

**Regional assessment templates:** Technical assessment template split into 3 region/segment-specific variants with automatic selection logic:
- `global-ent-template.md` — Enterprise segment + $10M+ deal size (most comprehensive, executive-focused)
- `emea-template.md` — EMEA region (regional compliance focus)
- `amer-apac-template.md` — Americas/Asia Pacific + LA/MM/XS/Retail segments

Solution Designer agent handles automatic template selection based on personal-config.md. Backward compatible — legacy template preserved for existing assessments.

### Changes
- **Added drive-export skill** — 154 lines, gworkspace-mcp integration, rip-and-replace workflow with mandatory user confirmation
- **Regional assessment templates** — 3 specialized templates (603 lines total) replacing one-size-fits-all approach
- **Template selection logic** — Solution Designer auto-selects template based on segment + deal size + region
- **Setup workflow updates** — Added Drive folder ID configuration to personal-config-template.md
- **Merchant sync enhancements** — Drive export integration, updated sync protocol
- **Merchant context updates** — Regional template awareness

### Files Updated
- Skills: drive-export (new), merchant-sync, setup
- Agents: solution-designer
- Rules: merchant-context.mdc
- References: sync-protocol.md, setup-workflow.md, personal-config-template.md
- Templates: technical-assessment-templates/ (new directory with 3 variants + README)

**Note:** Legacy technical-assessment-template.md preserved for backward compatibility with existing merchant assessments.

---

## v11.1.1 — SENTRAL Rebrand + Privacy Advisor (February 17, 2026)

**Product rebranding update:** All references to "SE-NTRAL" (the web application) have been updated to "SENTRAL" across documentation, skills, agents, and references. Technical identifiers (URLs like `se-ntral.quick.shopify.io`, MCP name `se-ntral`, repository references) remain unchanged.

**New skill:** `privacy-advisor` — Provides contextual privacy guidance for SE merchant conversations. Includes 60-entry knowledge base covering GDPR, DPAs, cross-border transfers, AI privacy, consent management, and data security. Two operational modes: direct Q&A (Mode 1) and batch questionnaire processing (Mode 3). Mode 2 (passive alerts) deferred to future release.

### Changes
- **Rebranded SE-NTRAL → SENTRAL** throughout user-facing content
- **Added privacy-advisor skill** — 60 Q&A entries across 6 categories, anti-hallucination enforcement, escalation paths to #revenue-legal
- Updated 20+ files: skills, agents, rules, references, README, validation scripts
- Preserved technical identifiers: URLs, MCP configuration, repository names
- No architectural changes — v11.1 skills/subagents/rules structure unchanged

### Files Updated
- Core documentation: README.md, reference files, response formatting
- Skills: se-ntral-ops, merchant-sync, salesforce-ops, product-feedback, competitive-intelligence, workspace-review, setup, solutions-architect
- Agents: solution-designer, competitive-researcher
- Rules: core.md, task-context.mdc
- References: se-ntral-reference.md, sync-protocol.md, architecture-patterns.md, regional-solutioning.md
- Validation: tests/validate-workspace.py, .cursor/workspace/tasks.json

**Note:** This is a documentation-only update. No functionality changes.

---

## v11.1.0 — Cursor 2.4 Best Practices Alignment (February 11, 2026)

**QA audit and restructuring to align with official Cursor primitives documentation.** Reduced 20 subagents to 4 rules + 4 subagents + 15 skills, fixing dead-zone files, miscategorized primitives, and phantom references.

### Key Changes (v11.0 → v11.1)
- **Deleted `always-loaded-instructions.md`** — was in `.cursor/` (dead zone), content moved to `.cursor/rules/core.md` with `alwaysApply: true`
- **20 subagents → 4 subagents** — only context-isolated research/eval agents remain; rest converted to skills or rules
- **Deleted orchestrator subagent** — Cursor's main agent handles routing natively; sequencing logic moved to `core.md`
- **3 background subagents → 2 glob rules** — `merchant-context.mdc` and `task-context.mdc` now use proper `globs` frontmatter; research validator became a rule
- **Created 6 new skills** — `editor-shoppy`, `product-feedback`, `salesforce-ops`, `se-coach`, `solutions-architect` (SKILL.md wrappers), `competitive-intelligence` (absorbed positioner)
- **Fixed 2 skills missing frontmatter** — `merchant-research` and `workspace-review`
- **Flattened `.cursor/agents/`** — removed subdirectory nesting (not supported by Cursor discovery)
- **Moved docs out of agents/** — `MIGRATION-SUMMARY.md` and `ROUTING-TEST-SUITE.md` → `docs/`
- **Restored multi-agent sequencing** — explicit dependency chains in `core.md` (was dropped in v11.0)
- **Restored research thresholds** — anomaly detection thresholds and dual freshness checks re-added
- **Removed archive folder** — old MDC files preserved on `staging` branch, no longer shipped

### Architecture Summary
| Primitive | Count | Purpose |
|-----------|-------|---------|
| Rules | 4 | Always-on context (core, merchant, task, research) |
| Subagents | 4 | Context-isolated parallel execution (platform, competitive, solution, call-eval) |
| Skills | 15 | Progressive-loading workflows (briefing, sync, research, coaching, etc.) |

---

## v11.0.0 — Cursor 2.4 Subagent Architecture (February 11, 2026)

**Initial migration to Cursor 2.4's subagents and skills paradigm.** Decomposed 9 MDC agents into 20 specialized subagents with parallel execution, progressive loading, and fast model routing. Superseded by v11.1.0 after QA audit revealed misaligned primitives.

### Architecture Transformation (v10.3 → v11.0)
- **9 MDC agents → 20 specialized subagents** — Aggressive decomposition for performance
- **Always-loaded instructions** — 96 lines → 50 lines (48% reduction)
- **Context per invocation** — 192-368 lines → 112-175 lines (40-52% reduction)
- **Average agent size** — 74 lines → 19 lines (74% reduction)
- **New capabilities** — 5 parallel execution pools, background auto-loading, hybrid orchestrator

### New Subagent Structure
**Orchestration:**
- `se-assistant-orchestrator` — Routing, dependency detection, parallel pool coordination

**Research (3 subagents):**
- `platform-researcher` (fast) — Feature/pricing research, high-risk validation
- `competitive-researcher` (fast) — Intelligence gathering via Klue/Vault/SE-NTRAL
- `api-specialist` (fast) — GraphQL API research, schema introspection, code validation

**Design (1 subagent):**
- `solution-designer` (inherit) — Architecture patterns, solution hierarchy, tech stack assessment

**Content (3 subagents):**
- `content-drafter` (inherit) — Draft emails/proposals from scratch
- `content-editor` (fast) — Polish existing content
- `values-guardian` (inherit) — Strategic review through Shopify values lens

**Merchant Operations (3 subagents):**
- `context-syncer` (fast) — Gmail/Slack/Drive sync, parallel MCP queries
- `salesforce-writer` (fast) — Salesforce field updates via Gumloop
- `merchant-folder-manager` (fast) — Folder lifecycle, Shop ID resolution

**Evaluation (2 subagents):**
- `call-evaluator` (inherit) — Competency ratings, Challenger/Demo2Win frameworks
- `enneagram-coach` (fast) — Type-specific coaching insights

**Competitive (2 subagents):**
- `competitive-researcher` (fast) — Research only, no positioning
- `competitive-positioner` (inherit) — S.T.A.R. objection handling, positioning by tier

**Feedback (1 subagent):**
- `product-feedback-drafter` (fast) — Draft product feedback for Salesforce

**Background (3 subagents):**
- `merchant-context-loader` (fast, background) — Auto-loads on merchants/**/*.md
- `task-context-loader` (fast, background) — Auto-loads on tasks/**
- `research-quality-validator` (fast, background) — Enforces Facts-Patterns-Anomalies-Sources framework

### New Skills
- **competitive-intelligence** — Battle cards, S.T.A.R. framework, positioning by tier (extracted from competebot.mdc)

### Performance Optimizations
- **Parallel execution** — 5 pools for simultaneous operations (research, content creation, merchant sync, competitive response)
- **Fast model routing** — 15 of 20 subagents (75%) eligible for 2-3x faster response
- **Progressive loading** — SKILL.md + on-demand references/ for 70-80% context savings
- **Background subagents** — Glob-triggered auto-loading without manual invocation

### Migration Details
- **MDC files archived** — All `.cursor/rules/*.mdc` moved to `.cursor/rules/archive-v10.3/` for rollback
- **Routing test suite** — 50 queries across all subagent categories (>95% accuracy target)
- **Always-loaded discipline** — Universal principles only, no agent-specific content
- **Skills preserved** — All 11 existing skills verified for progressive loading pattern

### Efficiency Gains
- Agent logic lines: 760 → 421 (45% reduction)
- Always-loaded content: 96 → 50 (48% reduction)
- Context per invocation: 192-368 → 112-175 (40-52% reduction)
- Fast model eligible: 0% → 75% (15 of 20 subagents)
- Parallel execution pools: 0 → 5 (new capability)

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
