# SE Assistant Changelog

## v11.0.0 — Cursor 2.4 Subagent Architecture (February 13, 2026)

**Complete architectural transformation.** Migrated from monolithic MDC rules to hybrid Cursor 2.4 subagent system with 4 specialized agents, 15 progressive-loading skills, 8 lean routing rules, and comprehensive governance/UX improvements.

### Architecture: Monolithic → Hybrid Composable

**Before (v9):** Single orchestrator rule (753 lines) + 6 monolithic agent rules (400-2000 lines each) = ~7,900 lines loaded per interaction

**After (v11):** 1 core rule + 6 lean routing rules (~100 lines each) + 4 Cursor 2.4 subagents + 15 skills (progressive loading) = ~500 lines typical load (80% reduction)

### New: Cursor 2.4 Subagents (`.cursor/agents/`)

**Focused execution with model selection and context isolation:**
- **`call-evaluator.md`** — Structured call feedback, competency ratings (Challenger, Demo2Win frameworks)
- **`competitive-researcher.md`** — Fast model competitive research (Klue, Vault, SE-NTRAL), mandatory attribution
- **`platform-researcher.md`** — Fast model platform capability research, pricing, documentation (source rigor, context verification)
- **`solution-designer.md`** — Solution design with strict hierarchy, mandatory checks before custom development

### New: Progressive-Loading Skills (`.cursor/skills/`)

**15 workflow skills with YAML frontmatter and on-demand reference loading:**
- **`call-prep`** — Call preparation digests (digest-format.md reference)
- **`competitive-intelligence`** — Battle cards, S.T.A.R. positioning
- **`daily-briefing`** — Morning/EOD/standup briefings (briefing-format.md reference)
- **`editor-shoppy`** — Content drafting, editing, values alignment
- **`merchant-research`** — BigQuery-powered analysis (48+ SQL queries)
- **`merchant-sync`** — Context sync (Gmail/Slack/Drive/Salesforce) with Fellow MCP integration
- **`prioritization`** — Work prioritization dashboard (scoring-model.md reference)
- **`product-feedback`** — Product gap documentation
- **`salesforce-ops`** — Salesforce writes, merchant folder lifecycle
- **`se-coach`** — Challenger, Demo2Win, Enneagram coaching (evaluation-framework.md reference)
- **`se-ntral-ops`** — SE-NTRAL integration (se-ntral-reference.md)
- **`setup`** — Onboarding, configuration (setup-workflow.md reference)
- **`solutions-architect`** — Platform expertise, API research (architecture-patterns.md, regional-solutioning.md references)
- **`troubleshooting`** — MCP diagnostics (mcp-templates.md reference)
- **`workspace-review`** — OODA-style systematic improvement loop

### Refactored: Lean Routing Rules (`.cursor/rules/`)

**Slimmed from 400-2000 lines to 30-100 lines each (identity + routing only):**
- **`core.mdc`** (alwaysApply) — Universal principles, routing, identity (~120 lines) — replaces 753-line orchestrator
- **`account-manager.mdc`** — Merchant lifecycle, sync routing (~30 lines, down from 1,933)
- **`competebot.mdc`** — Competitive intel routing (~30 lines, down from 260)
- **`editor-shoppy.mdc`** — Drafting, values routing (~40 lines, down from 1,069)
- **`se-coach.mdc`** — Coaching, evaluation routing (~20 lines, down from 427)
- **`solutions-architect.mdc`** — Platform expertise routing (~50 lines, down from 1,094)
- **`merchant-context.mdc`** (glob: `merchants/**`) — Auto-attached merchant guidance (~80 lines)
- **`task-context.mdc`** (glob: `tasks/**`) — Auto-attached task guidance (~50 lines)
- **`research-methodology.mdc`** — Facts→Patterns→Anomalies→Sources framework (~150 lines)

### Deleted: Monolithic Rules

**4 large rules decomposed into skills and subagents:**
- `orchestrator.mdc` (753 lines) → Decomposed into `core.mdc` + skills
- `digest.mdc` (165 lines) → Absorbed into `call-prep` skill
- `setup-handler.mdc` (1,121 lines) → Moved to `setup` skill
- `troubleshooting.mdc` (972 lines) → Moved to `troubleshooting` skill

### New: BigQuery Query Library (`queries/`)

**48+ validated SQL files for data-driven merchant research:**
- **CRO Signals** (Fabian-validated): bounce rate benchmarking, conversion trends, purchase funnel, devices, referrers, searches
- **Performance** (Mateusz-validated): RUM aggregation, suspicious traffic detection
- **Catalog Analysis**: architecture, product richness, comprehensive metrics
- **Customer Lifecycle**: behavior patterns, segmentation
- **App Audit**: comprehensive merchant app audit with optimization recommendations

### Fellow MCP Integration

**Meeting transcript enrichment with human-curated Fellow notes:**
- **READ-ONLY Fellow MCP server** — Enriches Gemini transcripts with Fellow.app notes, action items, AI summaries
- **Automatic DIFF + MERGE** — Google Meeting ID links transcript + Fellow note; intelligent deduplication
- **Provenance marking** — All Fellow content tagged with `*(Fellow)*` for source attribution
- **Graceful fallbacks** — Transcript-only mode when Fellow unavailable
- **merchant-sync skill integration** — Fellow notes automatically checked during meeting transcript extraction
- **Comprehensive documentation** — `fellow-integration.md` reference with DIFF logic, merge algorithm, error handling

### Governance & Anti-Hallucination

**4-tier source classification:**
- **Tier 1 (Verified):** Help Docs, Dev Docs, RFP Microsite
- **Tier 2 (Authoritative):** Salesforce, Changelog
- **Tier 3 (Communal):** SE-NTRAL, Slack, Scout
- **Tier 4 (External):** Web search

**Uncertainty language standards:** "I don't know, but can infer...", "I'm not sure, but it could be worth reaching out to..."

**Reference link protocol:** Every factual claim includes source link; never fabricate URLs

**AI self-check:** Source tier verification, uncertainty flagging

### UX Improvements

**Contextual warmth:** Time-of-day greetings, day-of-week awareness, seasonal awareness, session continuity

**Hyperlink everything:** Slack profiles, Salesforce records, SE-NTRAL merchants, Help Center articles

**Code blocks for copy:** All drafted messages in plain code blocks (no language tag) for one-click copy

**Intelligent next-step suggestions:** Contextual prompts after merchant creation, sync completion, platform questions, coaching evaluations

**Response formatting standards:** `reference/response-formatting.md` — Central formatting reference for all outputs

### Ecosystem Documentation

**`reference/se-assistant-ecosystem.md`** — Full SE Assistant + SE-NTRAL relationship, architecture, update flow, Cursor settings

**`CONTRIBUTING.md`** — Branch naming, PR workflow, product owners (BenHomerShopify, WilliamBedard), SE-NTRAL impact checklist

**Core rule ecosystem awareness** — SE Assistant understands its purpose and relationship to SE-NTRAL

### Setup Enhancements

**Cursor settings verification (Step 1.2):** Model, mode, layout checks during onboarding

**"Validate my setup" maintenance flow:** Includes Cursor settings validation

**Salesforce identity auto-fetch:** Automated during setup

### Codebase Improvements

**Single version source:** `VERSION` file at root (no hardcoded versions in rules/skills/README)

**`.cursorignore`** — Noise reduction for code indexing (excludes merchant raw data)

**Comprehensive query library:** All BigQuery queries documented in `queries/README.md`

**Restored content** from v10.0 migration: SA Architecture Patterns (476 lines), SA Regional Solutioning (102 lines), Sidekick Positioning, SE Coach Evaluation (182 lines)

### Migration Path

**Zero capability loss.** Every feature from v9 has documented v11 destination. Full audit across 7,937 lines of v9 rules confirmed.

**Backward compatibility:** Old commands still work; routing automatically maps to new architecture

---

## v9.5.1 — SE-NTRAL Search Scope Fix (February 10, 2026)

**Summary:** Restricted SE-NTRAL MCP search to `search_site` (site_id: `se-ntral`) only. `search_global` is now explicitly prohibited.

**Problem:** `search_global` searches across all indexed Quick sites, not just SE-NTRAL. This caused cross-site data leakage.

**Solution:** Added hard guardrail requiring `search_site` (site_id: `se-ntral`) only.

**Changes:**
- SE-NTRAL ops skill — Search scope guardrail with explicit `search_global` prohibition
- SE-NTRAL reference — New Section 0: Search Scope Guardrail (CRITICAL) with rationale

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
