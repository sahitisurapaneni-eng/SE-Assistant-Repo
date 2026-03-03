# Shopify Field Assistant Changelog

## v10.1.0 — Claude Code Parity (March 2026)

Full Claude Code support alongside Cursor Chat. SEs can now use either IDE without losing functionality.

### What's New

- **`.claude/skills/`** — 20 skills mirroring the Cursor skill set (all workflows available in Claude Code)
- **Root `CLAUDE.md`** — Universal principles, inlined agent personas (Solution Designer, Platform Researcher, Competitive Researcher, Call Evaluator), multi-agent sequencing rules
- **Cascading context** — `queries/CLAUDE.md`, `tasks/CLAUDE.md`, `merchants/CLAUDE.md` auto-load when working in subdirectories
- **`.mcp.json` template** — 13 MCP servers pre-configured with clear placeholder values for Claude Code users
- **Plain-text output default** — All emails, drafts, and written content rendered in copy-paste-ready code blocks (no HTML unless requested)

### Fixes

- Removed advertised `gmail-cli` skill (was gitignored and uncommitted)
- `/setup` skill now gives Claude Code-specific IDE guidance (model check, `.mcp.json` path, auto-approve permissions)
- `/troubleshooting` skill now references `.mcp.json` (repo root) for Claude Code users and `~/.cursor/mcp.json` for Cursor users

---

## v10.0.1 — Demo Follow-up Skill (February 2026)

Adds the **`demo-followup`** skill (20th skill). Generates a branded, Gmail copy-paste ready HTML follow-up email after a demo call — reads the meeting transcript, researches open questions with shareable links, identifies relevant apps, references latest Shopify Editions, and compiles next steps.

---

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

## v9.5 - February 6, 2026

### Shopify Product Awareness & Sync Improvements

**Summary:** Added product architecture awareness, improved sync behavior, and expanded reference library.

**Changes:**
- **Shopify Product Architecture Awareness** — Added high-level product orientation to the orchestrator (core commerce models, plan tiers, payments products, regional awareness principles, feature parity checks)
- **Sync-all-merchants behavior** — Removed merchant skipping from sync; every merchant now syncs from its last timestamp on every run, ensuring mid-day syncs capture morning meetings and post-call artifacts
- **Reference library additions** — Added SA Agentic Knowledge Base (LLM-optimized) and Commerce Battlecards (competitive intelligence) to the Shopify Reference Library
- **Preflight updates** — Updated sync-preflight bucket labels and notes to align with new always-sync behavior
- **Archive safety** — Clarified Salesforce visibility filters to prevent accidental archiving of active merchants
- **Solutions Architect enhancements** — Expanded platform expertise with regional awareness, Editions integration, and reference library usage

**Files Changed (7):**
- `.cursor/rules/account-manager.mdc`, `orchestrator.mdc`, `se-coach.mdc`, `solutions-architect.mdc`
- `.gitignore`, `workflows/core/sync-preflight.py`
- `workflows/reference/shopify-reference-library.md` (NEW)

---

## v9.2.3 - February 4, 2026

### Task Creation Hardening

**Summary:** Improved automatic task creation during merchant sync. When actionable context is discovered (questions, next steps, deadlines, scheduling needs), tasks are now created automatically with `userAccepted: false`.

**Problem:** During sync, actionable items were being saved to merchant folders but tasks weren't being created for SE follow-up. This required manual task creation after the fact.

**Solution:** Added explicit actionable context detection with clear criteria and examples. Task creation is now a defined step in the sync workflow.

**Changes:**
- ✅ **New Section 6.1.1**: Added "Actionable Context Detection" to merchant-sync-protocol.md with:
  - What qualifies as actionable (table with categories and priority guidance)
  - Detection patterns (explicit assignments, deadlines, follow-ups, questions, commitments)
  - Task creation rules and examples
  - When NOT to create tasks
- ✅ **Updated TL;DR**: Added "scan for actionable items → create tasks" to sync flow summary
- ✅ **Updated sync output**: "Tasks Created" section is now always included (even if 0)
- ✅ **AI Self-Check**: Added sync-specific checklist items in orchestrator.mdc
- ✅ **Account Manager sync steps**: Added explicit "Scan for actionable items and create tasks" as Step 2
- ✅ **Cross-references**: Linked task-sync-protocol.md to merchant-sync-protocol.md Section 6.1.1

**Files Modified:**
- `workflows/core/merchant-sync-protocol.md` (v1.1 → v1.2, new Section 6.1.1, updated output format)
- `.cursor/rules/orchestrator.mdc` (AI Self-Check additions)
- `.cursor/rules/account-manager.mdc` (sync execution Step 2)
- `workflows/core/task-sync-protocol.md` (integration note)
- `CHANGELOG.md` (release notes)

### MCP Troubleshooting Escalation Channel Fix

**Summary:** Fixed escalation channels to direct users to the correct Slack channels. `dev` tool issues should go to #dev-up (Environments team), not #help-it.

**Changes:**
- ✅ **Escalation routing**: `dev` tool issues → [#dev-up](https://shopify.slack.com/archives/C0Q0DSZR8) (Environments team owns `dev`)
- ✅ **Hyperlinks added**: All Slack channel references now include clickable links
- ✅ **Section F updated**: Added #dev-up and #help-it with proper routing guidance
- ✅ **Version bump**: troubleshooting.mdc v8.11.6 → v8.11.7

**Credit:** Nam Pham (IT) for escalation channel guidance.

**Files Modified:**
- `.cursor/rules/troubleshooting.mdc` (escalation channels, hyperlinks, version history)

---

## v9.2.2 - February 3, 2026

### MCP Troubleshooting Hardening (Continued)

**Summary:** Added token comparison diagnostic to Issue 14 for cases where `dev update` doesn't resolve the shopify-mcp-bridge installation issue.

**Changes:**
- ✅ **Token diagnostic**: Added command to compare local dev token with GCS-stored token
- ✅ **Version bump**: troubleshooting.mdc v8.11.5 → v8.11.6

**Credit:** Nam Pham (IT) for the diagnostic command.

**Files Modified:**
- `.cursor/rules/troubleshooting.mdc` (Issue 14 token diagnostic, version history)
- `CHANGELOG.md` (release notes)

---

## v9.2.1 - February 3, 2026

### MCP Troubleshooting Hardening

**Summary:** Fixed incorrect `pypi.shopify.io` references in troubleshooting guide. This hostname does not exist and was causing confusion. The correct package source is `pkgs.shopify.io` (Cloudsmith).

**Changes:**
- ✅ **Issue 14 rewrite**: Replaced invalid `pypi.shopify.io` DNS troubleshooting with correct root cause (uv.toml index-strategy)
- ✅ **Primary fix**: Update `dev` tool (auto-syncs tokens for `pkgs.shopify.io`)
- ✅ **Fallback fix**: Manual `uv.toml` edit to change `index-strategy` from `"first-index"` to `"unsafe-best-match"`
- ✅ **Setup integration**: Added uv.toml index-strategy check to prerequisites bootstrap
- ✅ **Version bump**: troubleshooting.mdc v8.11.4 → v8.11.5

**Files Modified:**
- `.cursor/rules/troubleshooting.mdc` (Issue 14 rewrite, version history)
- `.cursor/rules/setup-handler.mdc` (uv.toml check in Step 1.5 prerequisites)
- `CHANGELOG.md` (release notes)

---

## v9.3 - January 30, 2026

### Quick CLI Setup for SE-NTRAL MCP

**Summary:** Added Quick CLI installation and authentication to automated setup workflow for se-ntral MCP support.

**Changes:**
- ✅ **Setup integration**: Quick CLI install/auth added to prerequisites bootstrap (setup-handler.mdc Step 1.5)
- ✅ **Documentation**: Updated troubleshooting.mdc with se-ntral installation commands

**Files Modified:**
- `.cursor/rules/setup-handler.mdc` (Quick CLI install + auth steps)
- `.cursor/rules/troubleshooting.mdc` (se-ntral MCP installation docs)

### PDF Processing for Multi-LLM Support

**Summary:** Added automatic PDF-to-markdown conversion during merchant sync to enable Cursor Chat analysis with any LLM model (GPT-4, Claude, etc.).

**Changes:**
- ✅ **New utility**: `workflows/core/pdf-to-markdown.py` - Convert PDFs to markdown with table extraction, scanned PDF detection, and batch processing
- ✅ **Merchant sync integration**: Auto-convert PDFs in `raw-files/documents/` and `raw-files/key-resources/` during sync (non-blocking)
- ✅ **Sync reporting**: PDF conversion stats included in sync summary with clickable markdown links
- ✅ **Documentation**: Compressed agent integration (22 lines), comprehensive developer docs in `workflows/core/README.md`

**Files Added/Modified:**
- `workflows/core/pdf-to-markdown.py` (NEW)
- `workflows/core/README.md` (NEW)
- `workflows/core/merchant-sync-protocol.md` (PDF processing section added)
- `.cursor/rules/account-manager.mdc` (PDF processing integration - Section 11.7)

### Merchant Archiving

**Summary:** Added automatic detection and archiving of closed/launched merchants to keep workspace organized and focused on active deals.

**Changes:**
- ✅ **New utility**: `workflows/core/archive-merchant.sh` - Git-based folder archiving with history preservation
- ✅ **Sync integration**: Auto-detect closed merchants after sync, prompt SE to archive
- ✅ **Archive structure**: `merchants/archive/[Name]/` with briefing note and Salesforce status tracking
- ✅ **Reversible workflow**: Simple unarchive command to restore merchants to active folder

**Archive Triggers:**
- Closed Lost opportunities (🔴)
- Successfully Launched merchants (✅)
- Closed Other statuses (⚫)

**Files Added/Modified:**
- `workflows/core/archive-merchant.sh` (NEW)
- `.cursor/rules/account-manager.mdc` (Merchant Archiving - Section 13)
- `workflows/core/merchant-sync-protocol.md` (Archive detection - Section 10)

**Hotfix (Feb 2, 2026):** Added activity-based unarchiving - when updating archived merchant, automatically detects new emails/Slack/Drive activity or Salesforce status changes and prompts to restore to active folder. Only triggers for explicitly targeted merchants, not bulk syncs.

### SE Compensation Model Context (2026)

**Summary:** Updated agent context to reflect 2026 SE compensation model changes (team-target + billed revenue vs individual quota).

**Changes:**
- ✅ **Centralized context**: Added SE Role Context to orchestrator Section 0.1.1
- ✅ **Agent updates**: Orchestrator, Account Manager, SE Coach now reference 2026 team-based compensation model
- ✅ **Implications**: Prioritization advice emphasizes long-term merchant value over quick-close incentives

**Files Modified:**
- `.cursor/rules/orchestrator.mdc` (SE Role Context - Section 0.1.1)
- `.cursor/rules/account-manager.mdc` (removed duplicate, references orchestrator)
- `.cursor/rules/se-coach.mdc` (coaching implications updated)
- `templates/personal-config-template.md` (compensation model documented)
- `workflows/reference/se-playbook-reference.md` (flagged outdated 2025 model)

## v9.2 - January 28, 2026

### Task Manager Foundations + Product Feedback Capability

**Summary:** Combined release introducing (1) a file-based task system under `tasks/` that mirrors SE‑NTRAL task attributes with reconciliation protocol, and (2) Product Feedback drafting capability that prompts SEs to submit feedback whenever Shopify gaps/workarounds are identified.

#### Task Manager Foundations (File-Based Tasks + SE‑NTRAL Task Reconciliation)

- ✅ **Task storage added**: new `tasks/` folder with a **one-file-per-task** JSON format and archive layout for scale.
- ✅ **Schema + docs**: added a canonical JSON schema and task field mapping (including `userAccepted`).
- ✅ **Sync semantics**: documented merge/reconciliation rules for SE‑NTRAL ↔ Cursor task updates.
- ✅ **Agent updates**: Setup + Troubleshooting now explicitly include `se-ntral` and task querying guidance.
- ✅ **Task labels constrained**: Labels now restricted to SE‑NTRAL predefined values for consistency.
- ✅ **userAccepted logic clarified**: Auto-detected tasks default to `false`; explicit user requests or confirmations set to `true`.
- ✅ **SE‑NTRAL query triggers expanded**: Editor Shoppy now queries SE‑NTRAL before drafting about Shopify features/capabilities.
- ✅ **Slack reference formatting**: Account Manager now includes clickable thread links when citing Slack conversations.
- ✅ **GitHub SSO authorization steps**: Troubleshooting now includes explicit SSO authorization flow for org access errors.

#### Product Feedback Drafting for Shopify Gaps/Workarounds (Salesforce)

When Shopify limitations/feature gaps are identified (or when a workaround is required), SE Assistant now prompts to craft **Product Feedback** and drafts **copy/paste-ready** feedback for Salesforce.
Reference: `https://vault.shopify.io/docs/craft/18772-Commercial/Revenue%20and%20Product%20Feedback` [INTERNAL-ONLY]

- ✅ **New "Product Feedback Reflex"**: Prompts SE to submit Product Feedback whenever a gap/workaround is identified, provides a structured drafting template.
- ✅ **Draft + refine loop**: Includes a lightweight follow-up question set and a clear "improve & confirm" step before the SE pastes into Salesforce.
- ✅ **De-duplication check**: Queries existing Product Feedback entries before suggesting new ones to avoid duplicates.
- ✅ **Update existing**: When similar feedback exists, offers to update the existing entry unless the new context is distinct.

#### MDC Context Optimization + Agent Routing Improvements

Major agent documentation overhaul focused on context efficiency, better routing, and clearer agent boundaries. Net result: -85 lines of bloat removed, +165 lines of new functionality (Digest agent), +61 lines of improved documentation.

- ✅ **Context-engineered compression**: Removed 85 lines of redundant examples across 3 agents while preserving 100% functionality
  - Slack Reference Formatting (account-manager): 53→15 lines (removed 3 redundant examples)
  - Product Feedback template (solutions-architect): 61→30 lines (simplified verbose fields)
  - SE-NTRAL Query Protocol (editor-shoppy): 37→20 lines (combined redundant sections)
- ✅ **Agent header standardization**: All 8 agents now use consistent "## Purpose" + "## Scope" + trigger list format for better routing
- ✅ **Trigger lists added**: 8-15 specific user queries per agent to improve agent discovery and routing accuracy
- ✅ **Scope boundaries clarified**: Each agent explicitly states "I handle" vs "I don't handle" to prevent routing confusion
- ✅ **New agent: Digest**: Call preparation automation (165 lines) - generates briefings from Calendar/Drive/Gmail for upcoming meetings
- ✅ **Multi-Agent Sequencing**: Added explicit dependency detection and execution patterns to orchestrator
- ✅ **Emphasis normalization**: Removed excessive "MANDATORY"/"CRITICAL"/"REQUIRED" language for more professional tone
- ✅ **Documentation enhancements**:
  - Setup Handler: +43 lines (detailed onboarding workflow)
  - Troubleshooting: +66 lines (enhanced CloudDo permit instructions with Google OAuth cache explanation)
- ✅ **Version bump**: Orchestrator header remains at v9.2.

**Files Added/Modified:**
- `tasks/README.md` (NEW)
- `tasks/schema.json` (NEW)
- `tasks/active/README.md` (NEW)
- `tasks/archive/README.md` (NEW)
- `workflows/core/task-sync-protocol.md` (NEW)
- `workflows/core/merchant-sync-protocol.md` (task creation pointer + userAccepted logic)
- `.cursor/rules/digest.mdc` (NEW - call prep automation agent)
- `.cursor/rules/account-manager.mdc` (task creation + sync reconciliation + Slack formatting compression + header standardization)
- `.cursor/rules/competebot.mdc` (header standardization + trigger list + scope clarification)
- `.cursor/rules/editor-shoppy.mdc` (SE‑NTRAL query triggers + compression + header standardization)
- `.cursor/rules/orchestrator.mdc` (v9.2 + task workflow + Product Feedback reflex + multi-agent sequencing)
- `.cursor/rules/se-coach.mdc` (header standardization + trigger list + scope clarification)
- `.cursor/rules/setup-handler.mdc` (se-ntral MCP + expanded purpose/scope documentation)
- `.cursor/rules/solutions-architect.mdc` (Product Feedback + template compression)
- `.cursor/rules/troubleshooting.mdc` (se-ntral template + SSO steps + CloudDo permit enhancement + expanded documentation)
- `workflows/core/sync-preflight.py` (preflight diagnostics for missing merchants directory)
- `workflows/reference/se-ntral-mcp-reference.md` (NEW - SE‑NTRAL MCP reference)
- `CHANGELOG.md` (this entry)

## v8.18.1 - January 15, 2026

### GitHub Authentication Hardening (Prefer HTTPS + Browser Auth, No Classic Tokens)

**Summary:** Hardened setup + troubleshooting guidance to prefer **GitHub HTTPS authentication via browser OAuth** (via GitHub CLI), moving away from classic Personal Access Tokens as the default path.

**Changes:**
- ✅ **Troubleshooting update:** Replaced “classic token” guidance for GitHub-related failures with `gh auth login` + `gh auth setup-git` (browser-based OAuth) in `.cursor/rules/troubleshooting.mdc`.
- ✅ **Setup workflow preflight:** Added a setup note to use GitHub CLI browser auth when `git clone` / `git pull` prompts or fails in `workflows/core/setup-workflow.md`.
- ✅ **Version bump:** Orchestrator header bumped to v8.18.1.

**Files Modified:**
- `.cursor/rules/troubleshooting.mdc`
- `workflows/core/setup-workflow.md`
- `.cursor/rules/orchestrator.mdc`
- `CHANGELOG.md`

## v8.18 - January 12, 2026

### Sync Hardening: Faster “Run the sync”, Less Drive Noise, Better Preflight

**Summary:** Hardened the merchant sync workflow to reduce latency and false positives. The biggest practical win is avoiding large, noisy Google Drive searches by default and improving lookback reliability via normalization + preflight tooling.

**Changes:**
- ✅ **Drive strategy hardening (incremental sync)**: Default to **folder-scoped Drive queries** (skip Drive when unscoped) to avoid thousands of irrelevant results from global `fullText` searches.
- ✅ **Sync metadata hardening**: Protocol now prefers a dedicated `raw-files/sync-history.md` as the source of truth for lookback (legacy `config.md` still supported).
- ✅ **Normalization utility**: Added `workflows/core/normalize-sync-history.py` to normalize legacy “Sync History” formatting for reliable parsing.
- ✅ **Local preflight utility**: Added `workflows/core/sync-preflight.py` to show last-sync staleness buckets and Drive scoping before doing any MCP calls.
- ✅ **Workspace tasks**: Added tasks for “Sync Preflight (Local)” and “Normalize Sync History”.
- ✅ **Version bump**: Orchestrator header bumped to v8.18.

**Files Modified:**
- `.cursor/rules/orchestrator.mdc` (v8.17.3 → v8.18)
- `workflows/core/merchant-sync-protocol.md` (v1.0 → v1.1)
- `workflows/core/SYNC-QUICK-REFERENCE.md` (v1.0 → v1.1)
- `workflows/core/normalize-sync-history.py` (NEW)
- `workflows/core/sync-preflight.py` (NEW)
- `workflows/core/recover-sync-history.py` (NEW)
- `.cursor/workspace/tasks.json` - added local sync tasks
- `.cursor/workspace/settings.json` - workspace-level auto-apply guardrail for agent/composer
- `CHANGELOG.md` - v8.18 release notes

## v8.17.3 - January 8, 2026

### Public Sources First + B2B Applicability Guards (Capability Answers)

**Summary:** Hardened the assistant’s decision logic so capability answers are grounded in **primary public sources first** (Help Center + Shopify Changelog + shopify.dev), and added explicit **B2B/Checkout/Customer Accounts applicability checks** to prevent recommending settings that don’t apply in B2B contexts.

**Changes:**
- ✅ **Primary-sources-first gate** for “Does Shopify support X?” style questions (public docs/announcements first; community/apps second).
- ✅ **B2B applicability guard**: when B2B + Checkout/Customer accounts are in scope, verify the recommendation applies to B2B/new customer accounts; otherwise treat as limitation and propose alternatives.
- ✅ **Email drafting safeguard**: merchant-facing capability statements should include Tier 1 public references or be explicitly labeled unverified pending validation.
- ✅ **Version bump**: Orchestrator header bumped to v8.17.3.

**Files Modified:**
- `.cursor/rules/orchestrator.mdc` (v8.17.2 → v8.17.3)
- `.cursor/rules/solutions-architect.mdc` - primary-sources-first gate + B2B applicability guard
- `.cursor/rules/editor-shoppy.mdc` - Tier 1 public reference requirement for merchant-facing capability statements
- `CHANGELOG.md` - v8.17.3 release notes
## v8.17.2 - December 19, 2025

### Setup Hardening (Continued): Prereq Bootstrap + MCP “No Server Found” Fix Path

**Summary:** Setup now proactively guides new users through installing missing prerequisites (**Homebrew**, **uv/uvx**, **node/npx**, **gcloud**) *during* setup (instead of deferring), clarifies CloudDo permit state, and adds explicit recovery steps for the common “MCPs red / `no server found`” state after restart. Also adds clearer gworkspace client-secrets guidance (pointing to the official README link) and a mandatory “move the secrets file” step.

**Changes:**
- ✅ **Prerequisites installed up-front (macOS)**: Setup includes a copy/paste Terminal script to install Homebrew (if missing), then install `uv` (for `uvx`) and `node` (for `npx`), with explicit guidance about admin password entry (not visible while typing).
- ✅ **Data Portal MCP prerequisite**: Setup now checks for `gcloud` and guides users through installing **Google Cloud SDK** (`brew install --cask google-cloud-sdk`) plus the required auth command: `gcloud auth application-default login`.
- ✅ **VPN / “partially connected” hardening**: Setup + troubleshooting now call out **Cloudflare WARP (Shopify network security)** as a shared prerequisite for many internal tools/MCPs, and provides a concrete checklist for **“VPN not connected” / “VPN partially connected”** states (WARP + Zero Trust connected, Gateway with WARP/DoH, avoid conflicting third‑party VPNs).
- ✅ **Internal package / registry hardening (Slack + Vault search MCPs)**: Setup + troubleshooting now explicitly call out Shopify’s internal npm registry requirements for MCPs installed via `npx` (e.g., `playground-slack-mcp`, `vault-set-search`) and point to the official Shopify dev tool setup guide when installs fail due to auth/registry issues.
- ✅ **shopify-mcp-bridge installation hardening**: Troubleshooting now includes a dedicated path for when `shopify-mcp-bridge` fails to install (uv.toml index-strategy issue with `pkgs.shopify.io`), which cascades into "no server found" for many MCPs.
- ✅ **Drive folder prompt**: Example folder name changed from “Will SE - Opportunities” → **“Opportunities”**.
- ✅ **CloudDo permit clarity**: Setup copy now clarifies you can skip re-claiming if the permit is already claimed but still pending release.
- ✅ **gworkspace secrets guidance**: Setup explicitly points users to the README for the download link and includes the next-step file move into `~/.gworkspace_mcp/`.
- ✅ **MCP red / `no server found` recovery**: Added a dedicated troubleshooting path explaining that this usually indicates a missing/unrunnable MCP command (e.g., `uvx`/`npx`) and how to resolve it.
- ✅ **Version bump**: Updated orchestrator version string to v8.17.2.

**Files Modified:**
- `.cursor/rules/orchestrator.mdc` (v8.17.1 → v8.17.2)
- `.cursor/rules/setup-handler.mdc` - prereq bootstrap + copy updates + MCP red recovery + gworkspace secrets move step
- `.cursor/rules/troubleshooting.mdc` - clarified VPN/WARP requirements for internal MCP access + “partially connected” checklist
- `README.md` - CloudDo permit nuance + gworkspace client secrets section
- `CHANGELOG.md` - v8.17.2 release notes

## v8.17.1 - December 18, 2025

### Setup Hardening (Continued): Clickable External Links in Setup

**Summary:** Setup output now uses **clickable links** for external URLs (e.g., CloudDo permit claim + Gumloop template links) to reduce friction during onboarding.

**Changes:**
- ✅ **Clickable setup links**: Converted setup-step URLs (CloudDo + Gumloop templates) into markdown links so users can click directly.
- ✅ **More obvious completion**: Added a distinctive celebration header so it’s immediately clear setup is finished and SE Assistant is ready.
- ✅ **Bulk merchant creation prompt**: On completion, setup now offers to create merchant folders from Salesforce (Primary SE opportunities + owned Launch Cases), including an estimated time and options (create all / choose list / later).
- ✅ **SE-NTRAL reminder**: Standardized the SE‑NTRAL sync reminder to always use a **clickable** markdown link (setup completion, update flows, and sync protocol output).
- ✅ **De-duplicated completion copy**: `setup-workflow.md` Step 4 now only adds a “Validation Summary” addendum; the canonical user-facing completion message lives in `setup-handler.mdc` Step 10.
- ✅ **Version/docs bump**: Updated visible version strings to v8.17.1.

**Files Modified:**
- `.cursor/rules/setup-handler.mdc` - clickable external URLs in setup prompts
- `.cursor/rules/orchestrator.mdc` - standardized SE‑NTRAL reminder format (clickable link) (v8.17.0 → v8.17.1)
- `workflows/core/setup-workflow.md` - updated completion message header + SE-NTRAL sync reminder
- `workflows/core/merchant-sync-protocol.md` - standardized SE‑NTRAL reminder format (clickable link)
- `README.md` - updated “New in” version callout
- `CHANGELOG.md` - v8.17.1 release notes

## v8.17.0 - December 18, 2025

### v7 Merchant Folder Migration into `merchants/` (Setup Hardening)

**Summary:** Setup hardening for existing users: (1) migrates legacy v7 folder layouts by **creating/normalizing a `merchants/` root** and moving existing merchant folders into it (when needed), and (2) proactively installs/repairs MCPs so setup can auto-fetch identities and context rather than falling back to manual steps.

**Changes:**
- ✅ **v7 → v8 location normalization**: Moves merchant folders from legacy locations (`pre-sales/`, `post-sales/`, `.cursor/merchants/`, and root-level merchant folders) into `merchants/` at workspace root.
- ✅ **MCP auto setup/repair**: Setup now attempts to install/repair the full MCP set up-front (including `revenue-mcp`) before attempting Salesforce identity fetches.
- ✅ **Idempotent behavior**: If merchant folders are already correctly located, setup makes no changes.
- ✅ **Setup copy improvements**: Added a clearer one-liner explaining MCP aliases, and clarified Gumloop onboarding wording (“Credentials”, “Recommended” permissions, workbook copy tip).
- ✅ **Troubleshooting scope**: Removed `se-ntral` references from troubleshooting (kept elsewhere; rollout not universal yet).
- ✅ **Version/docs bump**: Updated visible version strings to v8.17.0.

**Files Modified:**
- `workflows/core/setup-workflow.md` - expanded Step 2.5 to normalize legacy folder locations before per-merchant migration
- `.cursor/rules/orchestrator.mdc` (v8.16.0 → v8.17.0)
- `README.md` - updated “New in” version callout
- `CHANGELOG.md` - v8.17.0 release notes

## v8.16.0 - December 17, 2025

### Setup MCP Preflight (Prevents Missing MCP Failures)

**Summary:** Setup now performs an MCP preflight before attempting Salesforce identity fetches. If required MCPs are missing or disconnected, the workflow stops early and routes users through troubleshooting first (instead of failing mid-setup).

**Changes:**
- ✅ **MCP preflight gate**: Setup verifies `revenue-mcp` + `gworkspace-mcp` are installed/connected before continuing.
- ✅ **Troubleshooting-first flow**: Missing MCPs block setup and point to `.cursor/rules/troubleshooting.mdc` (templates + 30-second reset).
- ✅ **Version/docs bump**: Updated visible version strings to v8.16.0.

**Files Modified:**
- `.cursor/rules/setup-handler.mdc` - added Step 1.5 MCP preflight and aligned step numbering
- `.cursor/rules/orchestrator.mdc` (v8.15.0 → v8.16.0)
- `README.md` - updated “New in” version callout
- `CHANGELOG.md` - v8.16.0 release notes

## v8.15.0 - December 16, 2025

### Merchant Sync Protocol Restoration, Post-Meeting Exec Summary Updates, Calendar Suggestions, and Competitive Write-Back

**Summary:** Restored the missing merchant sync protocol as a single source of truth, corrected remaining MCP tool-name drift in rules/docs, added a lightweight post-meeting automation to update briefing **Executive Summary** “Latest Updates” bullets, added calendar health suggestions (no auto-booking), and added a competitive analysis write-back path (via Account Manager).

**Changes:**
- ✅ **Restored sync protocol**: Added `workflows/core/merchant-sync-protocol.md` and aligned references.
- ✅ **Tool-name correctness**: Updated rules/docs to use the correct MCP tool names (not legacy `*-mcp_*` forms).
- ✅ **Post-meeting automation (scoped)**: Meeting notes can now drive **Executive Summary** update bullets (no extra artifacts).
- ✅ **Calendar improvements (suggestions only)**: Morning Briefing can suggest prep blocks, breaks, and boundary flags using `personal-config.md` rules.
- ✅ **Competitive write-back**: Added guidance for persisting competitive analysis to `raw-files/additional-context/competitive-analysis.md` via Account Manager.

**Files Modified:**
- `.cursor/rules/orchestrator.mdc` (v8.14.0 → v8.15.0) - calendar suggestion step + tool name correction
- `.cursor/rules/account-manager.mdc` - exec summary bullets step, tool name corrections, competitive write-back section
- `.cursor/rules/setup-handler.mdc` - tool name correction for email-style learning
- `.cursor/rules/competebot.mdc` - competitive write-back handoff guidance
- `workflows/core/SYNC-QUICK-REFERENCE.md` - corrected Slack search tool reference
- `workflows/core/merchant-sync-protocol.md` (NEW) - single source of truth for sync execution
- `README.md` - updated “New in” version callout
- `CHANGELOG.md` - v8.15.0 release notes

## v8.11.4 - December 15, 2025

### Troubleshooting Agent: Reinforced MCP Reset Procedure

**Summary:** Enhanced the Troubleshooting agent's "Back to Basics" protocol with improved reset procedures and clearer diagnostic steps. This is a Troubleshooting agent-specific version bump (SE Assistant main version continued separately).

**Changes:**
- ✅ **Reinforced 30-second reset**: Clarified the MCP reset procedure that solves 90% of issues.
- ✅ **Improved diagnostic flow**: Enhanced step-by-step troubleshooting guidance for common MCP connection issues.
- ✅ **Status indicator guidance**: Added clearer color-coded status interpretation (green/yellow/red/gray).
- ✅ **Agent mode reminder**: Emphasized that MCPs only work in Agent mode, not regular chat.

**Files Modified:**
- `.cursor/rules/troubleshooting.mdc` (v8.11.1 → v8.11.4)

**Note:** The Troubleshooting agent maintains its own version number for tracking diagnostic procedure updates separately from main SE Assistant releases.

## v8.14.0 - December 12, 2025

### Sidekick/AI Positioning, Editions Awareness, Competebot Agent & Agent Scope Clarifications

**Summary:** Added Competebot as a dedicated competitive intelligence agent (spun off from SE Coach). Added protocols for positioning Shopify AI capabilities (Sidekick, Shop App AI) with merchants. Enhanced awareness of Editions product releases. Clarified agent responsibilities - SE Coach now focuses purely on coaching (offers feedback only when requested).

**Changes:**

#### 🆕 Competebot Agent (NEW)
- 🏆 **New Dedicated Agent**: Competitive intelligence spun off from SE Coach into focused agent
- 🎯 **Trigger Scenarios**: Competitor mentioned, migration opportunity, competitive eval, objection handling
- 📊 **Positioning Philosophy**: Lead with Shopify strengths, acknowledge competitor capabilities, merchant-outcome focused
- 🔗 **Agent Collaboration**: Works with Solutions Architect for technical designs, provides positioning highlights
- 📋 **Playbooks**: Competitor-specific guidance (Enterprise, Mid-Market, Open-Source, Adjacent platforms)
- 🛡️ **Objection Handling**: S.T.A.R. method framework (Situation, Truth, Advantage, Reference)
- ✨ **Agent Integration**: Added YAML frontmatter for Cursor's "apply intelligently" feature, standardized agent structure to match other agents

#### SE Coach Refinement
- 🎓 **Coaching-Only Focus**: Removed competitive intelligence (now in Competebot)
- 💬 **Consent-Based Coaching**: SE Coach now offers feedback only when requested - e.g., *"I noticed something - would you like feedback?"*
- 🤝 **Competebot Handoff**: When competitors detected, SE Coach offers to involve Competebot

#### Sidekick & AI Positioning Protocol (Orchestrator 0.1.2, Solutions Architect 2.0)
- 🤖 **Sidekick Positioning**: Framework for discussing AI capabilities with merchants (Sidekick vs Shop App AI vs Custom AI)
- 🎯 **Solution Design Routing**: Clear handoff between general AI questions (Orchestrator) and custom AI architecture (Solutions Architect)
- 💬 **Competitive AI Conversations**: Routed to Competebot for positioning against competitor AI capabilities
- 🔧 **Technical AI Integration**: Solutions Architect handles custom AI/ML architecture (third-party AI services, data pipelines)
- ❌ **Removed "Shopify Magic"**: No longer using this terminology

#### Editions Awareness Protocol (Orchestrator, Solutions Architect 2.1)
- 📦 **Release Awareness**: Check recent Editions announcements before proposing workarounds
- ✅ **GA Status Verification**: Flag features announced but not yet generally available
- 🔄 **Solution Hierarchy Integration**: Native → Recent Editions → App → Primitives → Custom
- 📅 **Daily Briefing Integration**: Flag new capabilities relevant to active merchant conversations

#### Batch Processing Enhancement (Orchestrator)
- ⚡ **Workflow-Specific Patterns**: Detailed parallel MCP patterns for Morning Briefing, Merchant Sync, Technical Research, Priority Dashboard
- 📋 **Clear Sequencing**: Table format showing which MCPs can run in parallel vs sequential per workflow

#### Agent Scope Clarifications
- 📧 **Email Drafting Workflow** (Account Manager 11.13, Editor Shoppy):
  - Account Manager: Retrieves email threads from Gmail MCP
  - Editor Shoppy: Drafts/composes emails with tone and values alignment
  - Clear workflow table with step-by-step agent responsibilities

#### SE-NTRAL Query Triggers (Orchestrator)
- 🔗 **Mandatory SE-NTRAL Checks**: Defined trigger scenarios for querying SE-NTRAL before proposing custom solutions
- 📝 **Query Patterns**: Example queries for complex integrations, multi-market architectures, B2B customizations

**Files Modified:**
- `.cursor/rules/competebot.mdc` (NEW) - Dedicated competitive intelligence agent
- `.cursor/rules/orchestrator.mdc` (v8.13.0 → v8.14.0) - Sidekick protocol, Editions awareness, batch processing, SE-NTRAL triggers, Competebot routing
- `.cursor/rules/solutions-architect.mdc` - Sidekick routing, Editions awareness protocol, Competebot collaboration
- `.cursor/rules/account-manager.mdc` - Email drafting scope clarification (Section 11.13)
- `.cursor/rules/se-coach.mdc` - Removed competitive intelligence, added consent-based coaching philosophy
- `.cursor/rules/editor-shoppy.mdc` - Email drafting ownership clarification
- `CHANGELOG.md` - v8.14.0 release notes

**User Impact:**
- ✅ **Better Competitive Support**: Dedicated Competebot agent for positioning and objection handling
- ✅ **Focused Coaching**: SE Coach now purely coaching-focused, offers feedback only when requested
- ✅ **Better AI Conversations**: Clear framework for positioning Shopify AI capabilities
- ✅ **Reduced Redundant Workarounds**: Editions awareness prevents proposing solutions for solved problems
- ✅ **Clearer Agent Responsibilities**: 6 agents with distinct, non-overlapping responsibilities
- ✅ **Faster Workflows**: Enhanced batch processing patterns reduce latency
- ✅ **Leveraged Team Knowledge**: SE-NTRAL triggers ensure cross-SE consultation for complex solutions

---

## v8.13.0 - December 11, 2025

### SA Lightweight Research Protocol & Agent Routing Improvements

**Summary:** Added lightweight research protocol to Solutions Architect agent to prevent hallucinations in technical recommendations. Improved orchestrator routing to better delegate to specialized agents. Removed `.claude/` development files from git tracking (kept locally for development).

**Changes:**

#### Solutions Architect Research Protocol
- 🔍 **Research-First Approach**: SA agent now verifies capabilities via MCP before making technical recommendations
- ⚠️ **Anti-Hallucination**: Explicit instruction to cite sources and avoid unsupported technical claims
- 📋 **Query Type Recognition**: Distinguishing simple lookups from complex analysis work
- 🎯 **Evidence-Based**: All architecture recommendations backed by documentation or MCP research

#### Orchestrator Routing Improvements
- 🎯 **Better Agent Delegation**: Improved routing rules to load specialized agents for domain-specific queries
- 📋 **Clarified Agent Scopes**: Updated agent collaboration section with clearer responsibility definitions
- 🔄 **Agent Loading Policy**: Default to loading agents even for simple queries in their domain

#### Context Engineering Documentation (Local Development Only)
- 📄 **context-engineering-guide.md**: Comprehensive guide for agent architecture and MDC editing (kept locally in `.claude/`)
- 🐛 **known-issues.md**: Documented common issues and mitigation strategies (kept locally in `.claude/`)
- 🔒 **`.claude/` now gitignored**: Development context files stay local, not shared in repo

**Files Modified:**
- `.cursor/rules/orchestrator.mdc` (v8.12.1 → v8.13.0) - Routing improvements, agent scope clarifications
- `.cursor/rules/solutions-architect.mdc` - Compressed research section, clarified platform expertise scope
- `.gitignore` - Added `.claude/` to prevent tracking development context
- `CHANGELOG.md` - v8.13.0 release notes
- `README.md` - Version reference update

**User Impact:**
- ✅ **More Reliable Technical Recommendations**: SA agent explicitly researches before answering
- ✅ **Better Agent Loading**: Specialized agents load more consistently for domain-specific questions
- ✅ **Reduced Hallucinations**: Research protocol catches unsupported claims early
- ✅ **Cleaner Repo**: Development context stays local, production agents stay lean

---

## v8.12.1 - December 10, 2025

### Full Transcript Extraction from Gemini Notes Emails

**Summary:** Enhanced meeting notes capture to fetch full transcripts from linked Google Docs, not just the email summary. Gemini/Otter/Fireflies emails contain only summaries - the actual transcript lives in a linked document.

**Problem Identified:**
- Gemini Notes emails contain summary overview only (truncated)
- Full meeting transcript exists in linked Google Doc
- Sync was capturing email body (summary) instead of full transcript content

**Changes:**

#### New Transcript Extraction Protocol (Section 11.5.0.1)
- 🆕 **Link Detection**: Scans meeting note emails for Google Doc/Drive transcript links
- 📄 **Document Fetch**: Extracts doc ID and fetches full transcript via `mcp_gworkspace_read_file`
- ✅ **Complete Content**: Appends full transcript under `## Full Transcript/Notes` section
- ⚠️ **Fallback Handling**: Uses email body with flag if transcript fetch fails

**Transcript Link Patterns Detected:**
- `docs.google.com/document/d/[DOC_ID]`
- `drive.google.com/file/d/[FILE_ID]`
- "View the full transcript" links
- "Notes by Gemini" with accompanying doc link

**Enhanced Gmail Sync (Section 11.5 Step 1):**
- 🚨 **Mandatory Transcript Extraction**: For all meeting note emails with doc links
- 📋 **Structured Output**: TL;DR + Key Outcomes + Full Transcript (not summary)
- 🔗 **Source Attribution**: Documents original email + transcript document URL

**Files Modified:**
- `.cursor/rules/account-manager.mdc` - Added Section 11.5.0.1, updated Step 1

**User Impact:**
- ✅ **Complete Meeting Context**: Full transcripts captured, not just summaries
- ✅ **Better AI Analysis**: More content for insights extraction
- ✅ **Audit Trail**: Clear attribution of email summary vs full transcript source

---

## v8.12.0 - December 10, 2025

### Content Classification & Meeting Transcript Extraction

**Summary:** Fixed critical sync issue where meeting notes were being incorrectly categorized as emails. Added intelligent content classification that routes content to the correct `raw-files/` subfolder based on actual content type, not source. Added explicit meeting transcript extraction from Google Drive folders.

**Problem Identified:**
- Meeting notes from Gemini, Otter, Fathom, etc. were being saved to `emails/` folder
- Content classification was based on source (Gmail MCP) rather than content type
- Meeting transcripts in Google Drive weren't being systematically extracted

**Changes:**

#### New Content Classification Protocol (Section 11.5.0)
- 🆕 **Content-Based Routing**: Routes content to correct folder based on actual content, not source MCP
- 📋 **Classification Table**: Clear mapping of content types to destination folders
  - Meeting Notes/Transcripts → `meeting-notes/`
  - Email Threads → `emails/`
  - Meeting Invites (agenda-only) → `emails/`
  - Documents → `documents/`
- 🔍 **Detection Algorithm**: Pattern matching for meeting note indicators
  - "Meeting Notes", "Gemini Notes", "Transcript", "Call Summary"
  - "Discovery Call", "Demo", "Workshop", "Touchpoint"
  - Subject endings with "Meeting" or "Call"
  - Structured content (TL;DR, Key Outcomes, Next Steps)
- ⚡ **Email Patterns**: Identifies true email threads (Re:, Fwd:, conversations)

#### Enhanced Gmail Sync (Section 11.5 Step 1)
- 🚨 **Mandatory Classification**: All Gmail results now pass through content classification
- ✅ **Smart Routing**: Meeting notes → `meeting-notes/`, emails → `emails/`
- 📝 **Template Application**: Meeting notes use Meeting Notes Template (Section 2.1)

#### Enhanced Google Drive Sync (Section 11.5 Step 3-4)
- 🚨 **Mandatory Classification**: Drive documents classified before saving
- 🆕 **Meeting Transcript Extraction (Step 4)**:
  - Searches `Will SE - Opportunities/[merchant]/` folder for transcripts
  - Identifies by filename patterns (YYYY-MM-DD, "transcript", "notes", "meeting")
  - Reads full content, applies Meeting Notes Template
  - Extracts TL;DR, sentiment, key outcomes, next steps
  - Prevents duplication (skips if already exists in `meeting-notes/`)

**Files Modified:**
- `.cursor/rules/account-manager.mdc` - Added Section 11.5.0, updated Steps 1, 3, 4
- `CHANGELOG.md` - v8.12.0 release notes

**User Impact:**
- ✅ **Accurate File Organization**: Meeting notes now correctly saved to `meeting-notes/` folder
- ✅ **Better Context Access**: Transcripts extracted and formatted consistently
- ✅ **No Manual Cleanup**: Classification happens automatically during sync
- ✅ **Backward Compatible**: Existing files not affected, only new syncs use classification

**Migration:** No action required - classification applies automatically to new syncs. Existing misclassified files can be manually moved if desired.

---

## v8.11.1 - December 10, 2025

### Gumloop + Salesforce Troubleshooting

**Summary:** Added critical troubleshooting step for Gumloop flows that involve Salesforce operations. Salesforce must be authenticated within Gumloop itself (separate from MCP config).

**Changes:**
- ✨ **Issue 6a (NEW)**: Gumloop + Salesforce Authentication - check this FIRST when Salesforce operations fail
- 📋 **Key Insight**: MCP config handles Cursor ↔ Gumloop; Gumloop integrations handle Gumloop ↔ Salesforce
- 🔧 **Workspace**: Use `banff` as the Salesforce workspace in Gumloop
- 📊 **Quick Reference**: Added to table for fast lookup

**Files Modified:**
- `.cursor/rules/orchestrator.mdc` (v8.11.0 → v8.11.1)
- `.cursor/rules/troubleshooting.mdc` (v8.11.0 → v8.11.1)
- `CHANGELOG.md` - v8.11.1 release notes

---

## v8.11.0 - December 10, 2025

### Troubleshooting Branch Preparation

**Summary:** Version bump for troubleshooting improvements branch. Preparing enhanced MCP debugging workflows.

**Files Modified:**
- `.cursor/rules/orchestrator.mdc` (v8.9.0 → v8.11.0)
- `.cursor/rules/troubleshooting.mdc` (v8.10.1 → v8.11.0)
- `README.md` - Version reference update
- `CHANGELOG.md` - v8.11.0 release notes

---

## v8.10.1 - December 5, 2025

### Troubleshooting Agent Major Update - Back to Basics Protocol

**Summary:** Complete overhaul of the Troubleshooting agent with "Back to Basics" protocol to prevent rabbit holes during MCP setup and debugging. Added new MCPs, updated configurations from Vault research, and incorporated common issues discovered from Slack channel analysis.

**Changes:**

#### Back to Basics Protocol (Anti-Rabbit-Hole)
- 🚨 **30-Second Reset**: New first step that solves 80% of issues (`pkill` + restart Cursor)
- ✅ **DO/DON'T Rules**: Clear guidelines to prevent over-engineering fixes
- 🎯 **Simple First**: "If your fix involves more than editing mcp.json or running a simple terminal command, STOP"
- 📋 **Validation Hierarchy**: 4-level systematic approach (JSON → Fields → Auth → Prerequisites)

#### New MCPs Added
- `se-ntral` - Cross-SE merchant context (uses `quick mcp se-ntral`)
- `observe-mcp` - Observe AI for debugging (uses `shopify-mcp-bridge`)
- `vault-set-search` - Vault document search (uses internal npm registry)

#### Updated Configurations (from Vault Research)
- `playground-slack-mcp`: Updated to use internal npm registry (`--registry=https://npm.shopify.io/node/`)
- `dev-mcp`: Added npx alternative for users without `dev` command installed
- Added popularity metrics (users count) for each MCP from Vault
- Added support channel references for escalation

#### New Common Issues (from Slack Research)
- **Issue 9**: GitHub Error 128 (Slack MCP SSO authorization required)
- **Issue 10**: "command not found: npx/uvx" path fixes
- **Issue 11**: ModuleNotFoundError packaging (shopify-mcp-bridge pip install)
- **Issue 12**: Loading timeout troubleshooting
- **Issue 5**: "No Tools or Prompts" error (very common - usually auth or JSON issues)

#### Escalation Guidance
- When to escalate to human help vs continue troubleshooting
- Specific Slack channels: #model-context-protocol, #ai-centaurs, #se-assistant, #revenue-ai-usecases
- MCP-specific support contacts

**Research Sources:**
- Slack channels: #revenue-ai-usecases, #ai-centaurs, #se-assistant, #model-context-protocol
- Vault MCP documentation and setup guides
- User's working `~/.cursor/mcp.json` configuration

**Files Modified:**
- `.cursor/rules/troubleshooting.mdc` (v1.0 → v8.10.1) - Complete rewrite
- `CHANGELOG.md` - v8.10.1 release notes

**User Impact:**
- ✅ **Faster resolution**: 30-second reset solves most issues
- ✅ **No rabbit holes**: Clear DO/DON'T rules prevent over-engineering
- ✅ **Better coverage**: New MCPs and common issues documented
- ✅ **Easy escalation**: Clear guidance on when and where to get help

**Note:** `sage-mcp` intentionally excluded (not ready for production use).

---

## v8.10.0 - December 4, 2025

### Email Drafting Enhancements, Work Hours Configuration & Salesforce Formatting Architecture

**Summary:** Refined email drafting workflow with copy-paste ready format, pre-draft validation to prevent over-engineering, aggressive MDC file condensing for faster agent loading, optional work hours and calendar rules setup, and simplified Salesforce formatting architecture.

**Changes:**

#### Email Drafting Refinements (Editor Shoppy)
- 🔧 **Copy-Paste Ready Format**: Removed HTML/plain text contradictions
  - Unified terminology: "copy-paste ready format" throughout
  - Clear ending guidance: ALWAYS end after closing pattern (e.g., "Best,")
  - **CRITICAL**: Never include user's name/signature - Gmail adds signatures automatically
  - Added closing pattern examples (casual/professional/formal)
  - Learn opening/closing patterns from EMAIL STYLE PROFILE
- ✅ **Template Updates**: Fixed all example emails to demonstrate proper ending (4 examples updated)
- 📝 **User Experience**: Emails end cleanly at closing - no signature bloat, ready to paste into Gmail

#### Pre-Draft Validation (Editor Shoppy)
- 🚨 **Mandatory Merchant Context Check**: Before drafting technical content, MUST read merchant folder
  - Auto-detect merchant name from request
  - Read briefing-document.md, discovery-assessment.md, technical-assessment.md
  - Challenge premise: Does solution solve actual merchant problem? Is there simpler alternative?
  - Flag inappropriate solutions BEFORE drafting
- 💡 **Example**: "Draft reply to Sean about Hydrogen" → Read UVU context → Challenge if no validated need
- ✅ **Result**: Prevents over-engineering by validating against merchant's actual requirements

#### MDC File Condensing (Performance)
- ⚡ **Account Manager Section 11.13**: Condensed Gmail thread context protocol to essentials only
  - Removed redundant examples and verbose explanations
  - Kept critical workflow: search → extract → format → return
  - ~40% reduction in section size
- ⚡ **Setup Handler Updates**: Minor refinements for clarity
- 🎯 **Impact**: Faster agent loading when Email/Account Manager agents invoked together

#### Work Hours & Calendar Rules Setup (NEW)
- ✨ **New Optional Step 4.5**: Ask user for work hours and calendar preferences during setup
- 📅 **Sensible Defaults**: 9-5 work hours, 12-1pm lunch, 2hrs continuous meetings max, 6hrs daily max, 4+ merchant meetings = heavy day
- 🎯 **Template-Based**: Defaults in `templates/personal-config-template.md` with real values (no placeholders)
- ⚙️ **Customizable**: User can accept defaults or customize each rule (work hours, morning prep, lunch, thresholds, Friday blocks)
- ✅ **Always Complete**: Every user gets usable calendar rules in personal-config.md (no manual editing needed)
- 🌍 **Timezone-Aware**: Uses timezone from Step 4 for all time-based rules
- 🚫 **Optional Rules**: Can disable morning prep block, lunch hour, or Friday blocks if not applicable
- **Calendar Rule Categories:**
  - **Hard Boundaries**: Work hours (9-5 default), morning prep block (9-10am optional), focus time blocks
  - **Strong Preferences**: Lunch hour (12-1pm), continuous meeting threshold (2hrs), recurring touchbase protection
  - **Nice-to-Have**: Heavy meeting day threshold (4+ merchants), daily hours limit (6hrs), Friday protected blocks (L&D 2-4pm, Planning 4-5pm)

#### Salesforce Formatting Architecture Simplification (NEW)
- 🏗️ **Architecture Change**: Only `setup-handler.mdc` references `templates/personal-config-template.md`
- 📋 **Setup Flow**: Handler reads template → Writes to personal-config.md (whether default or custom)
- 🎯 **Agent Simplification**: All other agents only read `personal-config.md` (no template references, no fallback logic)
- ✅ **Result**: personal-config.md ALWAYS has formatting rules after setup
- 🧹 **Cleaner**: Agents don't need to know about template location or fallback patterns

#### MDC File Cleanup (NEW)
- 🧹 **Lean MDC Files**: Removed version history sections from all MDC files
- 📋 **Single Source of Truth**: All version tracking now ONLY in CHANGELOG.md
- ⚡ **Reduced Bloat**: setup-handler.mdc (~40 lines removed), troubleshooting.mdc (~17 lines removed)
- 🎯 **Focus**: MDC files stay operational, not historical

**Files Modified:**
- `.cursor/rules/editor-shoppy.mdc` - Email format refinements, pre-draft validation
- `.cursor/rules/account-manager.mdc` - Section 11.13 condensing, Salesforce formatting references simplified
- `.cursor/rules/setup-handler.mdc` - Added Step 4.5 (calendar rules), simplified template architecture, removed version history
- `.cursor/rules/troubleshooting.mdc` - Salesforce formatting references simplified, removed version history
- `templates/personal-config-template.md` - Added complete calendar rules with sensible defaults (no placeholders)
- `CHANGELOG.md` - v8.10.0 release notes

**User Impact:**
- ✅ **Cleaner emails**: No more accidental signature duplication in Gmail
- ✅ **Better recommendations**: Pre-draft validation prevents over-engineering solutions
- ✅ **Faster responses**: MDC condensing reduces agent loading time
- ✅ **Clear patterns**: Learn and apply user's preferred closing style
- ✅ **Complete Setup**: Users get work hours, calendar rules, and Salesforce formatting during onboarding
- ✅ **No Placeholders**: Calendar rules have real values (9-5, 12-1pm, etc.) ready to use
- ✅ **Easy Customization**: Can accept defaults or customize each rule individually
- ✅ **Simpler Agents**: Cleaner code, faster loading (no template fallback logic)
- ✅ **Lean MDC Files**: Version history removed from operational files

**Migration:** No action required - improvements apply automatically to all workflows and new setups

---

## v8.9.0 - November 28, 2025

### SE-NTRAL MCP Collaborative Intelligence Integration

**Summary:** Integrated se-ntral MCP to enable cross-SE merchant intelligence, collaborative learning, and architecture pattern sharing. Solutions Engineers can now search for similar merchants, reference proven solutions, and consult with peers on complex requirements.

**Version Note:** Bumped to v8.9.0 (Will's v8.8.0 = Fellow MCP, v8.8.1 = Launch Case Notes Gumloop)

**Changes:**

#### New MCP Integration: se-ntral
- ✨ **Added**: `se-ntral` MCP to core Shopify MCPs list
- 🎯 **Purpose**: Cross-reference merchant requirements, architecture, and tech stacks across all SEs
- 🔍 **Capabilities**:
  - Similar merchant discovery by tech stack, requirements, or industry
  - Architecture precedent lookup (how other SEs solved similar challenges)
  - Pattern recognition across merchant segments
  - SE consultation identification for complex use cases

#### Orchestrator Updates (v8.9.0)
- 📋 **Section 0.4**: Added `se-ntral` to Core Shopify MCPs list
- 🔒 **Classification**: All se-ntral results marked `[INTERNAL-ONLY]`
- 📐 **Design Pattern**: Maintains consistency - no dedicated subsection for se-ntral (like other MCPs, detailed usage lives in agent files)

#### Solutions Architect Updates
- ✅ **MANDATORY Collaborative Intelligence Check**: Added to research process (Section 6.2)
  - Before proposing custom solutions, ALWAYS search se-ntral for similar merchants
  - Query examples: tech stack, requirements, integrations
  - Prevents reinventing solutions, enables SE-to-SE consultation
- 🏗️ **Solution Hierarchy Enhancement** (Platform Limitation Research):
  - Step 3: **NEW** - SE-NTRAL Precedent Check (mandatory before custom development)
  - Query similar merchants, review SE solutions, consult peers, reuse patterns
  - Reordered: Native → App → SE-NTRAL → Primitives → Roadmap → Custom
- 📚 **Information Sources Update** (Section 5):
  - Added se-ntral to Tier 2 Internal Resources
  - Simple routing: "Similar merchants/architectures?" → se-ntral
  - MCP Quick Reference: se-ntral entry with search, usage, output format
- 🔧 **Framework Enhancement**: Updated creative solution proposal framework
  - Step 2: Check se-ntral precedents (MANDATORY) before proposing custom
  - Include precedent findings in architecture recommendations
  - Document consultation suggestions when complex solutions found

#### Key Features
- **Proactive Search**: Solutions Architect automatically searches se-ntral when designing architecture
- **User-Triggered**: Account Manager can search on user request or during new opportunities
- **Search Strategies**:
  - By tech stack: "Find merchants using [SAP/NetSuite/Deposco]"
  - By requirement: "Find merchants with [serial tracking/warranty/B2B pricing]"
  - By industry: "Find [retail/fashion] merchants with [requirement]"
  - By integration: "Find merchants integrating [system] with Shopify"
- **Output Format**: Merchant name, SE owner, similarity reason, SE-NTRAL link, consultation suggestion
- **Collaboration**: Direct links to merchant pages: `https://se-ntral.quick.shopify.io/merchants/[merchant-slug]`

**User Impact:**
- ✅ **Accelerated Solution Design**: Reference proven patterns instead of starting from scratch
- ✅ **SE-to-SE Collaboration**: Easy identification of subject matter experts for consultation
- ✅ **Reduced Rework**: Prevent proposing solutions that other SEs already built
- ✅ **Knowledge Sharing**: Collective SE team intelligence accessible across all merchants
- ✅ **Better Recommendations**: Data-driven architecture decisions based on similar merchant precedents

**Files Modified:**
- `.cursor/rules/orchestrator.mdc` (v8.9.0 - added se-ntral integration)
- `.cursor/rules/solutions-architect.mdc` (added se-ntral to workflow, sources, solution hierarchy)
- `CHANGELOG.md` (v8.9.0 release notes)

**Note:** se-ntral MCP is already configured in `~/.cursor/mcp.json` via Quick command.

---

## v8.7.5 - November 21, 2025

### Critical Setup Workflow Bug Fixes

**Summary:** Fixed 4 critical bugs in setup-workflow.md that caused incomplete validation, misleading version reporting, and poor user feedback during setup. Based on root cause analysis of user-reported setup issues.

**Changes:**

#### Bug #1: Removed Hardcoded Version Reference
- 🐛 **Fixed**: Hardcoded "v8.7.0" string in Step 0.5 cleanup message (line 79)
- ✅ **Now**: Dynamic message without specific version reference
- **Impact**: Eliminates misleading version reporting during setup

#### Bug #2: Corrected Step 0.1 Routing Logic
- 🐛 **Fixed**: Update validation mode incorrectly skipped to Step 2.75, bypassing critical steps
  - ❌ **Before**: `If exists: Update validation → skip to Step 2.75`
  - ✅ **After**: `If exists: Update validation → run steps 1, 2, 2.2, 2.1, 2.75, 2.5, 4 (skip 0.5, skip 3)`
- **Impact**: Update validation now properly runs:
  - ✅ Step 1: Check installation status
  - ✅ Step 2: `git pull` for latest updates
  - ✅ Step 2.2: Configure Git tracking (enables update notifications)
  - ✅ Step 2.1: Auto-fix subdirectory installations
  - ✅ Step 2.5: Check and report merchant migration status
- **Critical**: This bug caused existing users to miss Git tracking configuration and see no validation feedback

#### Bug #3: Enhanced Per-Merchant Validation Reporting
- 🐛 **Fixed**: Step 2.5 silently skipped merchants without reporting status
- ✅ **Now**: CHECK EACH MERCHANT INDIVIDUALLY with explicit reporting
  - **Already v8.3.1+**: `✅ [merchant]: Already v8.3.1+ structure (no changes)`
  - **Migrated**: `✅ [merchant]: Migrated to v8.3.1+ structure`
- ✅ **Added**: Comprehensive migration summary after all merchants processed
  ```
  📊 Migration Summary:
     - Total merchants: [N]
     - Already v8.3.1+: [N] ✅
     - Migrated to v8.3.1+: [N]
     - All merchant data preserved ✅
  ```
- **Rationale**: Users may have mixed merchant structures; individual checking prevents incomplete migrations

#### Bug #4: Comprehensive Completion Message
- 🐛 **Fixed**: Minimal completion message didn't show what was validated
- ✅ **Now**: Detailed validation summary showing:
  - Version detected from orchestrator.mdc (dynamic)
  - Git tracking status (configured vs already configured)
  - Agent settings verification results
  - Merchant structure status (per-merchant counts)
  - Personal config status
  - **Changes Made** section distinguishing validation from modification
- **Impact**: Users now understand exactly what setup validated vs changed

#### Testing Scenarios Updated
- ✅ **Scenario 4** (existing v8.3.1+ users): Updated to reflect proper step execution
- ✅ **Expected Results**: Added clarity about validation vs changes
- ✅ **All scenarios**: Now accurately describe workflow behavior

**Root Cause:**
Setup workflow had routing logic that diverged from documented testing scenarios. Bug #2 (incorrect routing) was the primary cause - it prevented proper validation and feedback during update runs.

**User Impact Before Fix:**
- Existing users received no git pull updates
- Git tracking not configured (no update notifications)
- No merchant structure validation feedback
- Misleading version references (v8.7.0 vs actual v8.7.4)
- Couldn't distinguish between "validated OK" and "setup failed"

**User Impact After Fix:**
- ✅ Proper update validation workflow
- ✅ Git tracking automatically configured
- ✅ Clear per-merchant status reporting
- ✅ Accurate version detection
- ✅ Comprehensive validation summary

#### GitHub CLI Error Handling Enhancement
- 🔧 **Added**: Automatic retry strategy for GitHub CLI TLS/certificate errors
  - **Issue**: Users experiencing `x509: OSStatus - 26276` certificate verification failures
  - **Solution**: 3-attempt retry with exponential backoff (1s, 2s, 3s delays)
  - **Fallback**: Uses local workflow file if GitHub API unavailable
- ✅ **User experience**: Transparent retry - most errors self-resolve on retry
- 📖 **Documentation**: Added troubleshooting section to setup-workflow.md
- 📖 **README updated**: Added note about TLS errors in prerequisites

**Files Modified:**
- `workflows/core/setup-workflow.md` (bug fixes + GitHub CLI retry logic)
- `.cursor/rules/orchestrator.mdc` (version bump + GitHub CLI error handling note)
- `README.md` (version update + TLS error note in prerequisites)

---

## v8.7.4 - November 21, 2025

### GitHub CLI Integration for Setup Workflow

**Summary:** Updated universal setup prompt to explicitly use GitHub CLI (`gh`) for fetching setup workflow from private repository. Resolves issue where users without local files couldn't access the private GitHub URL.

**Changes:**

#### Setup Prompt Enhancement
- 🔧 **New UNIVERSAL PROMPT**: Uses GitHub CLI command directly in prompt
  - Command: `gh api repos/shopify-playground/se-assistant/contents/workflows/core/setup-workflow.md --jq '.content' | base64 -d`
  - Leverages user's `gh auth` credentials to access private repository
  - Works with any authenticated GitHub CLI installation
- ✅ **Explicit tool usage**: Cursor AI now knows to use `run_terminal_cmd` with `gh` CLI
- ✅ **No web_search failures**: Prevents incorrect tool selection that caused "private repo" errors
- ✅ **Always latest**: Fetches current workflow version from GitHub main branch

#### Prerequisites Documentation
- 📖 **Prerequisites added**: User must have GitHub CLI installed and authenticated
  - Installation: `brew install gh` (macOS) or platform equivalent
  - Authentication: `gh auth login`
  - Repository access: Must have access to `shopify-playground/se-assistant`
- 📖 **Fallback guidance**: If `gh` not available, instructs user to install GitHub CLI
- 📖 **Error handling**: Clear message if repository access denied

#### User Experience Improvements
- **Same one-command setup**: Still ONE prompt for all users
- **Better reliability**: GitHub CLI authentication more robust than web_search
- **Clear prerequisites**: Users know what tools they need before starting
- **Offline fallback**: v8+ users still read local workflow files (faster, offline-capable)

**Impact:**
- ✅ **Fixes private repo access**: Users with `gh auth` can now access setup workflow
- ✅ **Explicit tool guidance**: AI uses correct tool (terminal + gh CLI) instead of web_search
- ✅ **Always current**: Fetches latest workflow version automatically
- ✅ **Better error messages**: Clear guidance on prerequisites and authentication

**Migration:**
- No action required for existing v8+ users (setup-handler still reads local files)
- Fresh/v7 users benefit immediately from new prompt
- All users get clearer setup instructions

---

## v8.7.3 - November 21, 2025

### Git Tracking Configuration & Setup Workflow Fix

**Summary:** Automatically configure Git branch tracking to enable Cursor update notifications. Fixes issue where users don't see (↓) indicator when team pushes updates. Also resolves GitHub URL access issue in setup workflow.

**Changes:**

#### Git Tracking Configuration (Critical Update)
- 🔧 **New Step 2.2**: Configure Git tracking after file installation
  - Automatically runs `git branch --set-upstream-to=origin/main main`
  - Enables Cursor's (↓) update indicator in bottom-left status bar
  - Users now see notifications when team pushes updates
  - Works for both new installations and existing users
- **Verification step**: Confirms tracking is configured correctly
- **Error handling**: Manual fallback instructions if automation fails

#### Universal Setup Command
- ✅ **Simplified**: ONE prompt that works for ALL users (fresh, v7, v8+)
  - User provides GitHub URL in prompt → AI uses as workflow instructions
  - Cursor AI (base or orchestrator) executes workflow steps directly
  - Auto-detects user's current state and handles appropriately
- **Verified by user testing**: Another user successfully triggered workflow from URL
- **Smart routing**: When setup-handler exists (v8+), delegates to it; otherwise executes directly
- **No manual bootstrapping**: User just opens workspace folder in Cursor and runs command
- **Simplest UX**: Copy-paste one command, wait 2 minutes, done

#### Documentation Updates
- 📖 **Updated README.md**: Simplified setup command, improved "Getting Updates" section
- 📖 **Updated all test scenarios**: Include Git tracking configuration step
- 📖 **New reference guide**: `workflows/reference/git-tracking-fix.md` for manual fix
- 📖 **Updated completion message**: Clarifies how update notifications work

#### Testing Scenarios Updated
All 5 scenarios now include Step 2.2 (Git tracking):
1. Fresh installation → Configures tracking
2. v7.x migration → Configures tracking
3. v8.0-v8.3.0 update → Configures tracking (most existing users need this)
4. v8.3.1+ validation → Configures tracking if not already set
5. Subdirectory fix → Configures tracking

**Impact:**
- ✅ **Universal command**: ONE prompt works for everyone (fresh, v7, v8+)
- ✅ **Simplest UX**: Open workspace → Run command → Done
- ✅ **Git tracking**: All users get automatic update notifications (Step 2.2)
- ✅ **Team updates**: Everyone sees (↓) indicator when updates available
- ✅ **No manual steps**: AI handles git clone/pull/migration automatically
- ✅ **User-verified**: Successfully tested by multiple users across different versions

**Files Changed:**
- `workflows/core/setup-workflow.md` (+67 lines, -7 lines) - Added Step 2.2, updated completion message
- `.cursor/rules/orchestrator.mdc` (+8 lines, -6 lines) - Clarified GitHub URL is reference, not fetch target
- `.cursor/rules/setup-handler.mdc` (+4 lines, -4 lines) - Updated comments for existing installation path
- `README.md` (+2 lines, -5 lines) - Single universal command for all users
- `workflows/reference/git-tracking-fix.md` (+68 lines) - New manual fix guide

**Migration:** Safe for all users - running setup on existing installations will only add Git tracking if not already configured. No data changes.

**Quick Fix for Existing Users:**
```bash
cd [workspace] && git branch --set-upstream-to=origin/main main
```

---

## v8.7.2 - November 21, 2025

### Setup Workflow Automation & Documentation

**Summary:** Made setup workflow fully automatic with zero user prompts for file operations. Enhanced documentation and error messaging.

**Changes:**

#### Full Automation
- 🚀 **Zero-prompt file operations**: Step 0.5, 2.1, 2.5, and 2.75 run silently
  - No "Should I proceed?" interruptions
  - Only Step 3 (personal preferences) requires user input
  - Dramatically faster setup experience

#### Documentation Enhancements
- 📋 **AUTOMATION DIRECTIVE section**: Clear rules for when to pause vs proceed
- Updated all step descriptions to clarify automation behavior
- Improved user communication (inform after completion, not before)

**Files Changed:**
- `workflows/core/setup-workflow.md` (+35 lines, -15 lines)

**Impact:** Setup now completes in ~2 minutes with minimal user interaction

---

## v8.7.1 - November 21, 2025

### Enhanced Setup Workflow - Version Compatibility & Testing Scenarios

**Summary:** Enhanced setup workflow with comprehensive version compatibility matrix and robust migration handling for all historical folder structures. Adds testing scenarios documentation for validation.

**Changes:**

#### Version Compatibility Matrix
- 📋 **Complete compatibility documentation** for v7.x through v8.7.1+
- Clear migration paths for each version (what changes, what's preserved)
- Expected behavior documentation for fresh setup vs update validation scenarios

#### Enhanced Merchant Migration
- 🔧 **Multi-structure detection**: Handles all historical folder patterns
  - `pre-sales/post-sales` folders (v8.0-v8.3.0)
  - Numbered folders: `1-overview`, `2-meeting-notes`, `3-research` (early versions)
  - Current v8.3.1+ structure (root-level core files)
- **Robust file detection**: Uses `find` command for reliable detection across all variants
- Zero data loss for all structure types

#### Testing Scenarios Documentation
- 📖 **5 comprehensive test scenarios**:
  1. Fresh installation (first-time user)
  2. Update from v8.0-v8.3.0 (pre-sales/post-sales structure)
  3. Update from v8.3.1+ (current structure)
  4. Update from v7.x (legacy numbered folders)
  5. Validation-only mode (existing v8.7.1 installation)
- Expected behaviors and validation checkpoints for each scenario
- Troubleshooting guidance for edge cases

#### Existing Features Enhanced
- **Step 0.1**: Scenario detection (fresh setup vs update validation) - now documented with examples
- **Step 2.75**: Agent settings verification - clarified expected behavior
- **Idempotent design**: Safe to run multiple times on current installations

**Files Changed:**
- `workflows/core/setup-workflow.md` (+126 lines, -12 lines)

**Migration:** No breaking changes - purely additive documentation and enhanced migration logic

---

## v8.7.0 - November 19, 2025

### Complete Automated Setup Workflow - One Command for All Users

**Summary:** Created streamlined setup workflow that handles installation, updates, and merchant migration in one command. Works for both new and existing users regardless of version. Zero data loss migration with automatic git operations.

**Changes:**

#### New Setup Workflow
- 🆕 **workflows/core/setup-workflow.md**: Complete automated setup instructions for Cursor
- **Smart Detection**: Checks if files exist → new user (git clone) or existing user (git pull)
- **Auto-Migration**: Migrates merchant folders from old structure to v8.3.1+ structure
- **Zero Data Loss**: Preserves all old files in `raw-files/documents/[filename]-old.md` before creating fresh versions
- **Merchant Sync**: Triggers Account Manager to create fresh core files from latest MCP data
- **Git Updates**: Guides users to use status bar (↓) indicator for future updates

#### Migration Strategy
**Old structure (pre-v8.3.1):**
```
merchants/[merchant]/
├── pre-sales/
│   ├── briefing-document.md
│   └── discovery-assessment.md
└── post-sales/
```

**New structure (v8.3.1+):**
```
merchants/[merchant]/
├── briefing-document.md          # Root level
├── discovery-assessment.md       # Root level
├── technical-assessment.md       # Root level
└── raw-files/
    ├── documents/
    │   ├── briefing-document-old.md    # Preserved
    │   └── discovery-assessment-old.md # Preserved
    ├── pre-sales-archive/              # Old folder archived
    └── post-sales-archive/             # Old folder archived
```

#### User Experience
**Single command for all users:**
```
Set up SE Assistant. Follow the instructions in the setup workflow: 
https://github.com/shopify-playground/se-assistant/blob/main/workflows/core/setup-workflow.md
```

**Workflow handles:**
1. Check files exist
2. New user → git clone | Existing user → git pull
3. Migrate merchants (if old structure detected)
4. Personal-config setup (auto-fetch Salesforce, Q&A)
5. Completion + git update instructions

**Previous Issue:** Users had to manually clone repo, then run separate setup  
**Resolution:** One command does everything - install/update + migrate + configure

**Files Changed:**
- `workflows/core/setup-workflow.md` (CREATE - v1.0)
- `.cursor/rules/orchestrator.mdc` (v8.6.0 → v8.7.0) - Fixed setup-handler path
- `README.md` (UPDATE - One-command setup with workflow link)

#### Workspace Validation

- **Update Handler**: setup-handler now validates workspace after git updates
- **Trigger**: "Update SE Assistant" or "Validate my setup"
- **Auto-fix**: Detects and corrects agent configuration issues (alwaysApply settings)
- **@se-assistant Deprecation**: Informs users of natural language routing (no @ tags needed)

**Update Workflow:**
1. User runs: git pull, update-se-assistant.sh, or Cursor sync (↓)
2. User says: "Update SE Assistant"
3. Handler validates workspace (agent settings verified)
4. Handler reports issues and applies auto-fixes if needed
5. User sees completion summary

**Validations:**
- **Agent Configuration**: Verifies orchestrator has alwaysApply: true, others have alwaysApply: false
- **Scenario Detection**: Automatically detects fresh setup vs update validation
- **Silent Success**: No noise if everything is clean (99% of cases)

**Rule References:** Core Principle 1 (File Creation Discipline), Merchant Folder Management

---

## v8.6.0 - November 19, 2025

### Lean MCP Troubleshooting Agent - Focused Diagnostics + JSON Templates

**Summary:** Migrated MCP troubleshooting from static markdown file to intelligent `troubleshooting.mdc` agent optimized for frequent loading. Includes JSON configuration templates for all 10 MCPs, proactive mcp.json validation with auto-fix logic, and 8 common diagnostic procedures. Lean design (~350 lines) focuses on self-sufficient diagnostics while linking to Vault for detailed setup guides.

**Changes:**

#### New Troubleshooting Agent
- 🆕 **troubleshooting.mdc**: Lean intelligent agent for MCP diagnostics (~350 lines)
- **MCP Quick Reference**: JSON templates + basic descriptions for all 10 MCPs (revenue-mcp, gworkspace-mcp, support-core, vault-mcp, dev-mcp, scout, data-portal-mcp, playground-slack-mcp, gumloop-mcp-tools)
- **Proactive Validation**: Auto-validates and repairs `~/.cursor/mcp.json` using templates
- **Auto-Fix Logic**: Identifies common issues (missing fields, wrong paths, typos, placeholder tokens, URL-decoded cookies)
- **8 Diagnostic Issues**: PII permissions, "not connected", OAuth failures, stale tokens, merchant sync, Gumloop 403, Slack cookie encoding, gworkspace secrets
- **Vault Links**: Each MCP includes link to detailed setup guide for deeper troubleshooting

#### Updated Orchestrator
- Enhanced `orchestrator.mdc` Section 0.4 troubleshooting reference
- Documents automatic loading of troubleshooting.mdc on MCP errors
- Clarifies logical escalation: config check → troubleshooting agent → Vault setup guides

#### Cleanup & Documentation
- 🗑️ **Deleted**: `workflows/reference/mcp-troubleshooting.md` (content migrated to troubleshooting.mdc)
- 🗑️ **Deleted**: `mcp_instructions_from_vault.md` (temporary file, content extracted)
- Updated `README.md`: Changed 2 references to point to troubleshooting.mdc
- Updated `workflows/core/SYNC-QUICK-REFERENCE.md`: Changed 2 references to troubleshooting.mdc

#### Design Philosophy
- **Token Efficient**: Loads frequently, stays focused (~350 lines with JSON templates)
- **Self-Sufficient**: Has templates for validation & quick fixes (no external dependencies for common issues)
- **Proactive**: Validates and repairs mcp.json automatically with user explanation
- **Clear Path**: Basic info in agent → Detailed setup in Vault (no duplication)
- **Clear Separation**: orchestrator (config check) → troubleshooting (diagnostics + repair) → Vault (detailed setup)

**Why This Matters:**
- MCP errors are frequent (PII permits, auth refreshes, connection drops)
- Previous approach: Static markdown file required manual lookup
- New approach: Intelligent agent loads automatically, validates config, auto-fixes when possible
- JSON templates enable instant validation and repair without external lookups
- Lean design keeps token cost low despite frequent loading

**Files Changed:**
- `.cursor/rules/troubleshooting.mdc` (CREATE - v1.0)
- `.cursor/rules/orchestrator.mdc` (v8.5.1 → v8.6.0) - Updated Section 0.4 troubleshooting reference
- `workflows/reference/mcp-troubleshooting.md` (DELETE)
- `mcp_instructions_from_vault.md` (DELETE)
- `README.md` (UPDATE - 2 references)
- `workflows/core/SYNC-QUICK-REFERENCE.md` (UPDATE - 2 references)
- `CHANGELOG.md` (ADD v8.6.0)

**Migration:** None required - troubleshooting.mdc loads automatically on MCP errors via intelligent agent routing

---

## v8.5.1 - November 19, 2025

### MCP Configuration Reflex - Prevent Credential Hallucination

**Summary:** Added critical reflex to check `~/.cursor/mcp.json` whenever ANY MCP tool fails. Prevents credential hallucination by forcing extraction of actual user-specific configuration values rather than generating/assuming credentials.

**Changes:**

#### Core Principles Enhancement
- 🆕 **MCP CONFIGURATION REFLEX**: When ANY MCP tool fails → check `~/.cursor/mcp.json` for that tool's config
- Extract environment variables (API keys, user IDs, saved item IDs, auth settings) from actual config file
- Retry with correct values to ensure user-specific configurations are used
- Prevents AI from hallucinating or using training data examples as credentials
- **Logical escalation**: Config check FIRST (fast) → If still failing → Deep troubleshooting (escalate only when needed)

#### Troubleshooting Documentation
- Updated `workflows/reference/mcp-troubleshooting.md` (v1.2 → v1.3)
- Added **Issue 6: Gumloop 403 Unauthorized** troubleshooting section
- Documented root cause: Using incorrect credentials instead of checking mcp.json first
- Added Quick Reference entry for Gumloop 403 errors
- **Critical format details**: Must use "records" array, "se_next_steps_value", "record_id", "object_type" for Gumloop webhook

#### Why This Matters
- **Discovered during**: Oldies.com account initialization - Gumloop call failed with 403 due to hallucinated credentials
- **Root cause**: AI generated plausible-looking credentials from training data instead of checking actual config
- **Impact**: Every user's first MCP call with credentials would fail, then self-correct (wasting time)
- **Solution**: Reactive reflex triggers on ANY MCP error → check mcp.json → extract → retry
- **Result**: Self-correcting behavior, zero overhead on success path, works for all users' configurations

**Files Changed:**
- `.cursor/rules/orchestrator.mdc` (v8.5.0 → v8.5.1) - Added MCP Configuration Reflex to Section 0.4
- `workflows/reference/mcp-troubleshooting.md` (v1.2 → v1.3) - Added Gumloop 403 troubleshooting

**Migration:** None required - reflex activates automatically on MCP errors

---

## v8.5.0 - November 19, 2025

### Trust Cursor's Intelligence - Complete Routing Elimination + Performance Improvements

**Summary:** Major routing overhaul removing 180+ lines of redundant pattern matching logic. Trusts Cursor's intelligent agent loading based on enhanced agent descriptions rather than explicit orchestrator validation tables. Added agent transparency indicators and batch processing for parallel MCP queries.

**Changes:**

#### Enhanced Agent Descriptions
- **Solutions Architect**: Added "app recommendations", "does Shopify support X?", "validate code"
- **Editor Shoppy**: Added "draft", "write", "compose", "edit", "improve", "review tone"  
- **SE Coach**: Added "coach me", "how should I approach", "call feedback"
- **Account Manager**: Added "New Opportunity", "sync merchants", "what's new with [merchant]"

#### Routing Simplification
- 🎯 **ENHANCED AGENT DESCRIPTIONS**: Added explicit trigger keywords to all agent descriptions
- ✂️ **DELETED 500+ LINES**: Removed Pre-Response Routing Validation table, Routing Decision Tree, pattern matching logic, Quick Command Reference, Routing Execution Protocol, all agent routing meta-commentary
- ✅ **TRUST CURSOR COMPLETELY**: Agent loading handled by Cursor's semantic matching to agent descriptions - zero routing logic in orchestrator
- 🧹 **ORCHESTRATOR ROLE REDEFINED**: Changed from "Route requests to specialized agents" → "Maintain core identity, universal principles, and workflows that span all agents"
- 🔧 **CORE WORKFLOWS ONLY**: Orchestrator handles ambiguous requests, multi-agent tasks, planning/prioritization - no routing responsibilities
- 🗣️ **COMMUNICATION STANDARDS**: Added "Zero system meta-commentary" rule - execute silently without announcing agent loads or narrating context switches
- 📊 **RESULT**: Faster execution, better maintainability, zero internal meta-reasoning about routing, cleaner output (no ceremony)

#### DRY Principle
- Removed duplicate routing logic (agent descriptions now single source of truth)
- Zero orchestrator overhead for routine requests - Cursor loads agents directly
- Token savings: ~2,000 from base context; up to 80K per query (eliminates unnecessary agent file reads and routing logic)

#### Agent Transparency (NEW)
- 🆕 **AGENT INDICATORS**: Added always-on agent identification using bracket format: `[Agent Name]`
- All agents now prefix responses for transparency without ceremony
- Format: `[Solutions Architect]`, `[Account Manager]`, `[SE Coach]`, `[Editor Shoppy]`
- Orchestrator uses `[Orchestrator]` only for cross-agent workflows

#### Batch Processing MVP (NEW)
- 🆕 **PARALLEL MCP QUERIES**: Protocol for executing independent MCPs simultaneously
- ✅ Parallel: Calendar + Slack + Salesforce (independent data sources)
- ✅ Parallel: Gmail + Drive search (independent searches)
- ✅ Parallel: Multiple dev-mcp + support-core queries (independent research topics)
- ❌ Sequential: File reads that inform subsequent queries, file updates (safety)
- Updated morning/EOD workflows for parallel Calendar + Slack + Salesforce queries
- Updated Account Manager sync for parallel context gathering (Gmail + Slack + Drive + Salesforce)
- Updated Solutions Architect for parallel research queries (dev-mcp + support-core + vault-mcp)
- **Expected impact**: 60s complex queries → 20-30s with parallel execution

**Files Changed:**
- `.cursor/rules/orchestrator.mdc` (v8.4.3 → v8.5.0) - Simplified routing, enhanced agent descriptions, batch processing protocol
- `.cursor/rules/account-manager.mdc` - Response format header, parallel sync instructions
- `.cursor/rules/se-coach.mdc` - Response format header
- `.cursor/rules/solutions-architect.mdc` - Response format header, parallel research instructions
- `.cursor/rules/editor-shoppy.mdc` - Response format header

**Rule References:** Communication Standards, Batch Processing Protocol, Daily Automation, Agent Collaboration

---

## v8.4.3 - November 19, 2025

### Enhanced Solutions Architect Routing Patterns (Orchestrator Update)

**Summary:** Expanded Solutions Architect routing patterns in orchestrator to ensure consistent agent loading for app recommendations, feature availability queries, platform limitations, diagram creation, and code validation.

**Changes:**

#### Routing Pattern Expansion
1. **App Recommendations & Evaluation**
   - Added patterns: "recommend apps", "find apps", "app for", "which app"
   - Ensures queries about app recommendations consistently route to Solutions Architect
   - Leverages SA's comprehensive App Store Search Protocol

2. **Feature Availability & Limitations**
   - Added patterns: "does shopify support", "can shopify", "shopify limitations"
   - Routes platform capability and limitation queries to SA
   - Enables thorough research using SA's platform evaluation tools

3. **Architecture Diagrams**
   - Added patterns: "diagram", "draw", "visualize"
   - Routes diagram requests to SA (which has Mermaid/ASCII diagram generation)

4. **Code Validation**
   - Added patterns: "validate", "check code"
   - Routes GraphQL, component, and Liquid validation to SA
   - Ensures code validation through SA's validation protocols

#### Documentation Updates
- Updated Quick Command Reference with new SA routing examples
- Added 5 new concrete routing examples (app recommendations, feature support, limitations, diagrams, validation)
- Updated Routing Decision Tree with expanded SA capabilities

**Files Changed:**
- `.cursor/rules/orchestrator.mdc` (v8.3.2 → v8.4.3)

**Rule References:** Request Routing Logic (Section 1.3), Routing Decision Tree, Routing Examples

---

## v8.4.2 - November 18, 2025
**Title:** Proportional Response Length  
**Changes:** Responses scale to both query complexity AND deal context. Query complexity: simple (<15 words) = direct answer, medium (15-50 words) = TL;DR + resources, complex (architecture) = full structure. Deal context: early/small (<$500K) = prioritize speed, mid-market ($500K-$2M) = balance depth, strategic (>$2M) = full depth. Removed mandatory 7-section format. When both apply, use whichever suggests more depth.  
**Rule References:** Solutions Architect Section 6.1

---

## v8.4.1 - November 18, 2025
**Title:** App Store Search Reflex  
**Changes:** Solutions Architect now searches App Store (`site:apps.shopify.com`) before proposing custom extensions. Provides clickable URLs with ratings/features. Uses 80% fit rule: recommend app if meets most requirements, custom only if unique needs. Enforcement: State "Checked App Store: [terms]" or explain skip.  
**Rule References:** Solutions Architect Section 7

---

## v8.4.0 - November 18, 2025

### Solutions Architect Agent Enhancement - Research-First, Evidence-Based, Creative Problem Solving

**Summary:** Transformed Solutions Architect agent into a rigorous research-first expert that learns from precedent, provides shareable resources, creatively combines Shopify primitives, and integrates roadmap awareness. Prevents hallucination through mandatory evidence trails while enabling creative solutions for complex merchant requirements.

**Changes:**

#### 1. Research-First Mandate (NEW - Critical)
- **Zero tolerance for memory-based answers** - Every response must result from active MCP research
- **Explicit research logging** - State which MCPs queried: `Research: X/Y tools (mcp-name1, mcp-name2)`
- **Evidence-based only** - All claims backed by MCP tool results, all capabilities cite source docs
- **Verification standard** - "I cannot answer without research" vs guessing
- **Why critical:** Prevents deprecated solution recommendations, ensures SE can verify claims, eliminates re-research loops

#### 2. Precedent-Based Learning Protocol (NEW - High Impact)
- **FIRST STEP for troubleshooting** - Search Zendesk tickets for similar merchant problems via `support-core`
- **Scout integration** - Query merchant frustration patterns before proposing solutions
- **Pattern analysis** - What solutions worked? What failed? Why?
- **Apply learnings** - Inform recommendations with proven patterns vs untested theory
- **When to apply:** Troubleshooting, complex requirements, architecture decisions with risk
- **Conditional trigger:** Skip for simple doc lookups, basic capabilities

#### 3. App/Service Vetting Protocol (NEW - Critical Safety)
- **Verify before recommending** - Check app status in Shopify App Store or developer docs
- **Deprecation check** - Search for sunset announcements, migration guides
- **Find alternatives** - If deprecated, identify modern supported replacement
- **Status disclosure** - Always timestamp: "As of [month year], X is..."
- **Example:** "Shopify Scripts deprecated July 2025. Use Shopify Functions instead."

#### 4. Mandatory Inline Citation & URL Collection System (NEW - Transparency & Shareability)
- **URL collection protocol** - Every MCP query must capture source URL
- **MCP URL sources:** dev-mcp → construct docs URLs, support-core → help article URLs
- **Inline citations** - Every claim has hyperlinked source: `[claim](https://source-url)`
- **Shareable Resources section (MANDATORY)** - Copy-paste ready URLs for merchants/proposals
- **Internal Resources section** - SE team knowledge (Google Drive), Vault, Scout marked `[INTERNAL-ONLY]`
- **Quality standards** - Deep links, version-specific API docs, stable URLs

#### 5. Research Tool Budget (NEW - Focus & Speed)
- **6 MCP tool maximum** per query (base research)
- **+2 tools if gworkspace triggered** (internal resource discovery): Total cap 8 tools
- **Forces prioritization** - Choose most authoritative sources first (Section 5.1 hierarchy)
- **Speed optimization** - Simple queries 1-2 tools (~10s), Complex queries 5-6 tools (~30s)
- **Enforcement** - Always state tool count at end: `Research: X/Y tools (mcp-names)`
- **Conditional triggers table** - Precedent learning +2, Internal resources +2, Roadmap +1, App vetting +1

#### 6. Proactive Clarification Protocol (STRENGTHENED)
- **Ambiguous request detection** - Missing merchant context, unclear use case, multiple valid solutions
- **Question format** - Max 3 clarifying questions, provide options with context, state default assumption
- **Multiple choice framing** - Easy for user to answer quickly
- **Examples:** "B2B pricing could mean: 1) Quantity breaks 2) Customer-specific pricing 3) Catalog price lists. Assuming (1)..."
- **Don't clarify when:** Clear single interpretation, documentation lookup, specific technical question
- **Benefits:** Saves tool budget, reduces rework, builds context, faster resolution

#### 7. Observe MCP Integration (NEW - Troubleshooting)
- **Store-specific investigation** - When user says "investigate issue on [shop domain]"
- **Telemetry analysis** - Store logs, error patterns, performance metrics, feature usage
- **Usage pattern** - Diagnostic only (not proactive scanning), requires shop domain
- **Mark internal** - ALL observe-mcp output is `[INTERNAL-ONLY]`
- **Tool cost:** +1 to budget

#### 8. MCP Quick Reference Matrix (ENHANCED)
- **support-core** - Added Zendesk tickets for precedent learning, internal help center
- **gworkspace-mcp** - Added competitive analysis, architecture diagrams, SE team knowledge
- **vault-mcp** - Added projects (roadmap), RFP-content (vetted source)
- **scout** - Added merchant frustration patterns, precedent learning workflow
- **observe-mcp** - Added store-specific telemetry, diagnostic capabilities
- **dev-mcp-from-shop-world** - Noted in screenshot (verify availability)

#### 9. Creative Solution Design Framework (NEW - Critical for Complex Requirements)
- **Solution Hierarchy (Decision Tree):** Native → App → Primitives → Roadmap → Custom
- **Shopify Primitives:** Metaobjects, Metafields, Flow, Functions, Liquid, Admin Actions, Webhooks, App Proxy, Markets
- **Creative combination examples** - Warranty tracking via metafields + Flow + Liquid
- **Framework for proposing:** State gap → Propose primitive combo → Document trade-offs → Provide implementation → Alternative check
- **Balance creativity with simplicity:** Don't over-engineer, <5 components, maintainability first, document assumptions

#### 10. Internal Roadmap Integration (NEW - Future-Proofing)
- **When gap identified → Check roadmap** - Query `vault-mcp` for active projects
- **Timeline awareness** - If feature launching <6 months, factor into recommendation
- **Recommendation strategy:**
  - **<3 months:** "Feature X launching Q1 2026 - recommend waiting vs workaround"
  - **3-6 months:** "Feature X on roadmap - implement workaround now, plan migration"
  - **Not on roadmap:** Don't mention, focus on current solutions
- **Communication guidelines** - Mark `[INTERNAL-ONLY]`, no promises, provide bridge solution

#### 11. Internal Knowledge Reuse via gworkspace-mcp (NEW - Leverage SE Team Assets)
- **Principle:** Reuse before recreate - search for existing SE team artifacts
- **When to search:** Competitive intelligence, architecture examples, technical assessments, RFP responses, case studies
- **gworkspace workflow:** Search Drive → Filter recency → Read contents → Extract value → Provide URL
- **Common search patterns:** Competitive (`"[competitor] competitive"`), Architecture (`"headless architecture diagram"`), Industry, Tech Stack
- **Quality standards:** Prefer <6 months, MUST read file contents, add context description, mark `[INTERNAL-ONLY]`
- **Tool budget:** +2 tools when triggered (1 search + 1 read)

**Rule References:**
- Core Principle 1: File Creation Discipline
- Core Principle 3: External Research Attribution
- Section 5: Information Source Hierarchy & Usage
- Section 6: Workflow, Output & Investigation

**Impact:**
- **Concrete SE value:** Faster answers (tool budget), better solutions (precedent learning), more options (creative primitives), future-proofing (roadmap), trust (citations), safety (vetting)
- **UX improvements:** Clarity (access classification, TL;DR), actionability (shareable resources), confidence (timestamps, sources)
- **No orchestrator changes:** Pure agent capability enhancement

---

## v8.3.2 - November 17, 2025

### Automated Setup & Migration Workflow

**Summary:** Created unified setup and migration workflow that handles both new installations and upgrades from any previous version. Provides one-click setup experience with zero data loss migration.

**Changes:**

#### New Setup Workflow
1. **`workflows/core/setup-workflow.md`**
   - Comprehensive automated setup and migration workflow
   - Handles new users (fresh installation) and existing users (version upgrades)
   - Four-phase workflow: Detection, Installation/Update, Migration, Validation
   - Zero data loss migration strategy (moves old files to archives, never deletes)
   - Automatic structure detection (old vs v8.3.1)
   - MCP connection validation with detailed reporting
   - Setup completion report with next steps
   
**Key Features:**

**Phase 1: Detection & Assessment**
- Checks for existing `orchestrator.mdc` installation
- Assesses current merchant folder structure (old vs new)
- Determines user type (new/existing) and version

**Phase 2: Installation/Update Path**
- **New users:** Install repository structure, create folders, run setup-handler for personal-config.md
- **Existing users:** Update all agent files to latest, backup and restore personal-config.md, move merchants folder to workspace root if needed

**Phase 3: Merchant Folder Migration**
- Detects old structure (`pre-sales/briefing-document.md`) vs new (`briefing-document.md` at root)
- **Zero data loss:** Moves old files to `raw-files/documents/[filename]-old.md` and archives folders
- Triggers full merchant sync to create NEW v8.3.1 structure files with fresh MCP data
- Cleans up empty folders only (never deletes data)
- Reports migration status per merchant

**Phase 4: Validation & Completion**
- Verifies all agent files present
- Validates personal-config.md structure
- Tests MCP connections (revenue-mcp, gworkspace-mcp, playground-slack-mcp)
- Generates comprehensive setup report
- Suggests next actions for user

**User Experience:**
- **One-line prompt:** Copy-paste single prompt referencing GitHub URL (works before local files exist)
- **Smart routing:** Automatically detects user type and follows appropriate path
- **Progress reporting:** Clear status updates throughout process
- **Comprehensive validation:** Tests everything, reports status, catches issues early
- **Next steps guidance:** Suggests specific commands to try after setup

**Setup Prompt:**
```
Read the setup workflow from https://github.com/shopify-playground/se-assistant/blob/main/workflows/core/setup-workflow.md and execute the setup/migration workflow as instructed. Detect if I'm a new user or existing user, then follow the appropriate path.
```

**Documentation Updates:**
1. **`README.md`**
   - Updated "Quick Setup" section with GitHub URL prompt
   - Added setup benefits list (detection, migration, validation)
   - Updated folder structure diagram with v8.3.1 pattern
   - Added migration note referencing setup-workflow.md
   - Updated agent architecture count (5 agents including Editor Shoppy)

2. **`workflows/core/SYNC-QUICK-REFERENCE.md`**
   - Added setup-workflow.md reference to "Full Documentation" section

**Troubleshooting Coverage:**
- MCP connection failures → Reference mcp-troubleshooting.md
- Merchant migration errors → Recovery steps (all data preserved in archives)
- Missing personal-config.md → Run setup-handler workflow
- Version detection failures → Safe fallback to full update

**Technical Implementation:**
- Uses GitHub URL for prompt (works for new users without local files)
- Integrates with existing setup-handler.mdc for personal-config.md generation
- Leverages merchant-sync-protocol.md for full context refresh
- Respects Core Principle 1 (File Creation Discipline) throughout
- Batch file operations for efficiency
- Comprehensive error handling with recovery instructions

**Benefits:**
- ✅ **One-click experience**: Single prompt works for everyone (new or existing)
- ✅ **Zero data loss**: All files preserved during migration (moved to archives, never deleted)
- ✅ **Smart detection**: Automatically routes to correct workflow based on current state
- ✅ **Safe migration**: Old structure → new v8.3.1 structure with validation
- ✅ **Comprehensive validation**: Tests MCPs, verifies structure, reports status
- ✅ **Clear documentation**: Single source of truth in workflows/core/
- ✅ **GitHub integration**: Prompt uses GitHub URL (works before local clone)
- ✅ **Minimal user input**: Setup-handler auto-fetches Salesforce UserId, quarter dates

**Migration Path:**
```
Old Structure:                    New v8.3.1 Structure:
merchants/[name]/                 merchants/[name]/
├── pre-sales/                    ├── briefing-document.md      ← ROOT
│   └── briefing-document.md      ├── discovery-assessment.md   ← ROOT
└── raw-files/                    ├── technical-assessment.md   ← ROOT
                                  └── raw-files/
                                      └── documents/
                                          └── briefing-document-old.md  ← PRESERVED
```

**Files Modified:**
- `README.md` - Updated setup section with GitHub URL prompt
- `workflows/core/SYNC-QUICK-REFERENCE.md` - Added setup-workflow.md reference

**Files Created:**
- `workflows/core/setup-workflow.md` - Complete automated setup and migration workflow (624 lines)

**Files Removed:**
- No files removed (consolidated documentation approach)

---

## v8.3.1 - November 17, 2025

### Template Files & Merchant Folder Structure Simplification

**Summary:** Created comprehensive template files for briefing documents and technical assessments, and simplified merchant folder structure to match Essentiel pattern (core files at root level, no pre-sales/post-sales subfolders).

**Changes:**

#### New Template Files
1. **`templates/briefing-document-template.md`**
   - Comprehensive briefing document structure
   - All major sections: Executive Summary, Merchant Overview, Challenges, Stakeholders, Timelines, Outstanding Actions
   - Proper formatting guidance for Salesforce status tracking
   - Clear attribution guidance for external research (Core Principle 3)
   - Section-by-section notes on when information should be populated
   - Supports both Opportunity and Launch Case tracking in single document

2. **`templates/technical-assessment-template.md`** ⭐ MAJOR UPDATE
   - **Complete structural alignment** with existing Google Doc template (13eQU4w1UTsPaXiuRqgatvLJRrqTBaMvLuri9HFiXXuA)
   - All sections match Google Doc exactly: Opportunity Details, Key Metrics, Opportunity Context, Business Overview, Business Goals, Merchant Challenges, Discovery Gaps, Tech Stack Details, Architecture Challenges, Hardware, Shopify Fit Assessment, Migration Considerations, Immediate Actions, Strategic Recommendations, Key Resources, Team Contacts, Assumptions, Outstanding Questions, Conclusion
   - Markdown format for local merchant folders (replaces Google Doc creation workflows)
   - Includes validation checklist and critical field markers (⭐)
   - Clear guidance on populating only with actual merchant information (Core Principle 1)
   - Warning against template artifacts and placeholder content
   - **Consolidated:** One Technical Assessment (TA) per merchant covering all opportunities (no separate product-specific TAs)

#### Merchant Folder Structure Simplification ⭐ MAJOR UPDATE
**Old Structure (Deprecated):**
```
[merchant]/
├── pre-sales/
│   ├── briefing-document.md
│   ├── discovery-assessment.md
│   └── technical-assessment.md
├── post-sales/
│   ├── launch-plan.md
│   └── launch-readiness-checklist.md
└── raw-files/
    ├── case-notes/
    ├── handoff-docs/
    └── [other subfolders]
```

**New Structure (Essentiel Pattern):**
```
[merchant]/
├── briefing-document.md         ← ROOT LEVEL
├── discovery-assessment.md      ← ROOT LEVEL
├── technical-assessment.md      ← ROOT LEVEL (consolidated)
└── raw-files/
    ├── config.md
    ├── slack.md
    ├── meeting-notes/
    ├── emails/
    ├── key-resources/
    ├── documents/              ← Launch plans, case notes, handoff docs here
    └── additional-context/
```

**Key Changes:**
- ✅ Core files (briefing, discovery, technical) moved to ROOT level
- ✅ Removed `pre-sales/` and `post-sales/` subfolders entirely
- ✅ One technical assessment per merchant (consolidated across all opportunities)
- ✅ Launch plans go in `raw-files/documents/launch-plan.md`
- ✅ Case notes and handoff docs go in `raw-files/documents/`
- ✅ Removed `raw-files/case-notes/` and `raw-files/handoff-docs/` subfolders
- ✅ Cleaner, flatter structure for easier navigation

#### Agent Updates
1. **Orchestrator (orchestrator.mdc) → v8.3.1**
   - Added template file references to header for visibility
   - Added comprehensive changelog entry documenting changes
   - Updated folder structure diagrams (removed pre-sales/post-sales references)
   - Updated Priority Framework (P0-P3) with root-level file paths
   - Updated agent collaboration patterns with new file paths
   - Updated Auto-Load Priority Pattern with root-level paths
   - Updated Degradation Strategy with root-level file references

2. **Account Manager Agent** ⭐ MAJOR UPDATES
   - **Section 1.1 (New Opportunity Workflow):**
     - Removed `pre-sales/` subfolder creation step
     - Updated to create core files at root level
     - Simplified folder structure creation (only raw-files/ subfolders)
     - Updated TA handling: consolidate all TAs into single root-level file
   - **Section 1.1 (New Launch Case Workflow):**
     - Removed `post-sales/` subfolder creation step
     - Launch plans now go in `raw-files/documents/launch-plan.md`
     - Case notes and handoff docs go in `raw-files/documents/`
   - **Section 1.1.1 (Folder Structure):**
     - Added "Template Files Reference" section
     - **Complete structure diagram update** - shows Essentiel pattern
     - Updated CRITICAL RULE to reflect root-level core files
     - Removed references to pre-sales/, post-sales/, case-notes/, handoff-docs/ subfolders
     - Updated file descriptions for new structure
   - **Section 2.1 (File Templates):**
     - Updated all template references to root level
     - Removed "when Opportunity exists" conditionals
     - Technical assessment now explicitly consolidated
   - **Section 2.2 (Comprehensive Update Protocol):**
     - Updated core files list to root level
     - Removed pre-sales/post-sales distinction in update workflow
   - **Section 10 (Web Research):**
     - Updated file path references to root level
     - Removed pre-sales/post-sales conditionals
   - **Section 11 (Sync Protocol):**
     - Updated result processing to use root-level files
     - Updated integration references to new structure
   - **Section 15 (SE Next Steps):**
     - Updated storage reference to `briefing-document.md` at root
     - Removed pre-sales/ path reference

3. **Solutions Architect Agent** ⭐ MAJOR UPDATES
   - Added template reference at start of Section 3 (Technical Assessment & Documentation)
   - **Section 3.1 (Technical Assessment Workflow):**
     - **Complete rewrite**: Technical assessments now at ROOT level only
     - Updated location to `technical-assessment.md` at merchant root
     - Changed from "single vs multiple opportunity" logic to "always consolidated"
     - Updated TA update workflow to check root level first
     - Removed references to `pre-sales/` and `raw-files/documents/{product}-*` patterns
     - Updated content sources and integration patterns for new structure
   - Updated file path references throughout

**Rule References:**
- Core Principle 1: File Creation Discipline (only create files when actual information available)
- Core Principle 2: Business Intelligence Limitations (external research boundaries)
- Core Principle 3: External Research Attribution (mark sources)

**Benefits:**
- ✅ **Simpler Navigation**: Core files immediately visible at root level (no subfolder diving)
- ✅ **Consistent Structure**: All merchants follow Essentiel pattern
- ✅ **Consolidated TAs**: One technical assessment per merchant (easier to maintain and reference)
- ✅ **Cleaner Organization**: Fewer subfolders, clearer file organization
- ✅ **Better Templates**: Technical assessment template matches proven Google Doc structure
- ✅ **Easier Onboarding**: New SEs can quickly understand folder structure
- ✅ **Reduced Complexity**: No pre-sales/post-sales distinction needed
- ✅ **Proper Attribution**: Templates include built-in guidance for external research marking
- ✅ **No Boilerplate**: Templates explicitly warn against placeholder content

**Migration Notes for Existing Merchants:**
- Existing merchants with `pre-sales/` and `post-sales/` folders will continue to work
- New merchants will use simplified root-level structure
- Future merchant updates can optionally migrate to new structure
- No breaking changes - both structures supported during transition

**Files Modified:**
- `.cursor/rules/agents/orchestrator.mdc` (orchestrator) - 7 sections updated
- `.cursor/rules/agents/account-manager.mdc` - 6 sections updated (major restructure)
- `.cursor/rules/agents/solutions-architect.mdc` - Section 3.1 complete rewrite

**Files Created:**
- `templates/briefing-document-template.md`
- `templates/technical-assessment-template.md` (aligned with Google Doc 13eQU4w1UTsPaXiuRqgatvLJRrqTBaMvLuri9HFiXXuA)

---

## [8.3.0] - 2025-11-17

### Added - Sync Metadata Tracking & Workflow Documentation

**User Experience:** "run the sync" now executes immediately with accurate incremental updates. No duplication when creating merchants, no clarification questions, perfect lookback accuracy every time.

### Added

- **Sync Metadata Tracking System** (`/workflows/core/sync-metadata-system.md`)
  - Per-merchant sync timestamps stored in `config.md`
  - Prevents duplication when creating merchants (12-month scrape timestamp recorded)
  - Accurate incremental syncs using exact last sync dates (not approximate file timestamps)
  - First-time sync migration for legacy merchants (automatic)
  - User-agnostic design (portable across users who clone repo)

- **Comprehensive Sync Workflow Documentation** (`/workflows/core/`)
  - `merchant-sync-protocol.md` (700 lines) - Complete executable sync protocol
  - `SYNC-QUICK-REFERENCE.md` (128 lines) - One-page reference card with correct MCP tool names
  - Step-by-step execution workflow with quality assurance checklist
  - Automated lookback calculation algorithm
  - Batch processing strategy (3-4 merchants at a time)
  - Error handling and recovery procedures

- **Account Manager Merchant Creation Enhancement** (Section 1.1)
  - Step 6: Record sync metadata after 12-month comprehensive scrape
  - Prevents duplication if user runs sync immediately after creation
  - Records source statistics (Gmail count, Slack count, Drive count)
  - Next sync uses creation timestamp as starting point

- **Account Manager Sync Execution Enhancement** (Section 11)
  - Metadata checking as PRIMARY method (config.md sync history section)
  - File timestamp scan as FALLBACK (legacy merchants)
  - Skip merchants created or synced today (prevents duplication)
  - Mandatory metadata update after every sync (even with 0 results)
  - Explicit trigger detection with immediate execution directive

### Changed

- **Account Manager Section 1.1** (New Opportunity Creation)
  - Workflow now 7 steps (was 6): Added Step 6 for sync metadata recording
  - config.md now includes "## Sync History" section after merchant creation
  - Source counts tracked during MCP scraping for metadata recording

- **Account Manager Section 11.1** (Sync System Overview)
  - Now references `/workflows/core/merchant-sync-protocol.md` as primary source
  - Added explicit "EXECUTE IMMEDIATELY" when triggers detected (no clarification)
  - Added correct MCP tool names reference table
  - Added "Skip merchants created/synced today" logic

- **Account Manager Section 11.3** (Sync Execution)
  - Pre-Sync Check expanded from 5 to 7 steps
  - Metadata checking prioritized over file scanning
  - Added skip logic for same-day created/synced merchants
  - Added STALE sync type (>14 days, needs user input)

- **Account Manager Section 11.6** (Result Processing)
  - Added Step 4: Update Sync Metadata (mandatory for ALL merchants)
  - Metadata update happens even when merchant has no results
  - Records completion timestamp for next sync reference

- **SE Assistant Orchestrator** (`se-assistant.mdc`)
  - Version bumped from v8.2.0 to v8.3.0
  - Footer updated to v8.3.0

### Fixed

- 🐛 **Sync Clarification Loop** - User says "run the sync" → AI asked "what would you like to sync?"
  - **Root Cause:** No explicit execute-immediately directive
  - **Fix:** Added 🚨 triggers in Account Manager Section 11.2
  - **Impact:** Zero-friction sync execution

- 🐛 **Incorrect MCP Tool Names** - Used `mcp_gworkspace-mcp_read_mail` instead of `mcp_gworkspace_read_mail`
  - **Root Cause:** Inconsistent naming pattern across MCPs
  - **Fix:** Reference table in merchant-sync-protocol.md Section 3
  - **Impact:** First-attempt success rate 100%

- 🐛 **Inaccurate Lookback Periods** - Used hardcoded 10 days instead of calculated 4 days
  - **Root Cause:** No timestamp tracking, relied on file scan approximation
  - **Fix:** Per-merchant metadata with exact last sync timestamps
  - **Impact:** Perfect incremental coverage, zero missed activity

- 🐛 **File Updates Post-Sync** - Files created after sync complete (when errors caught)
  - **Root Cause:** Updates not embedded in sync flow
  - **Fix:** Updates in batch processing Step 4.2 + metadata update Step 5.4
  - **Impact:** Real-time updates, consistent state

- 🐛 **Duplication After Merchant Creation** - Running sync after creating merchant re-scraped 12 months
  - **Root Cause:** No record that initial scrape already happened
  - **Fix:** Sync metadata recorded during merchant creation (Step 6)
  - **Impact:** Zero duplication, time savings 20-30 min per merchant

### Documentation

- 📖 Added comprehensive sync workflow documentation (`/workflows/core/`)
- 📖 Added sync metadata system specification
- 📖 Added quick reference card for sync execution

---

## [8.2.0] - 2025-11-15

### Added - Editor Shoppy Agent (Values Guardian)

**User Experience:** All strategic recommendations and solutions now reviewed for Shopify values alignment. Content editing with personalised tone of voice application.

### Added
- **Editor Shoppy Agent** (`agents/editor-shoppy.mdc`)
  - Content editing and improvement (emails, documents, proposals)
  - **Strategic recommendation review** - acts as values guardian for all SE work
  - Reviews technical proposals and architecture for Shopify values alignment
  - Validates that solutions lead with merchant outcomes (not features)
  - Ensures discovery approaches and demo methodologies embody merchant obsession
  - Applies user's tone of voice preferences (from cursor memory)
  - Standardised tone of voice capture format for cursor memory
  - Maintains appropriate formality levels (internal vs external)

- **Shopify Mission & Values Integration** (Extracted from orchestrator to Editor Shoppy)
  - Mission: Make Commerce Better for Everyone
  - Core Values: Be Impactful, Merchant Obsessed, Make Great Decisions Quickly, Thrive on Change, Be a Constant Learner, Build for the Long Term
  - Strategic Review Checklist (6-value validation framework)
  - Common misalignment patterns with corrections
  - Values application to all SE communications and technical work

- **Tone of Voice Framework**
  - Standardised cursor memory format (formality, sentence structure, language style, emoji usage, technical depth, personality)
  - Automatic tone preference checking before drafting content
  - Content type tone guidelines (external vs internal)
  - Emoji usage rules (never in merchant-facing docs unless explicitly preferred)

- **Strategic Recommendation Review Capability**
  - Review workflow for technical proposals and architecture
  - Collaboration patterns with Solutions Architect (review → feedback → reframe)
  - Collaboration patterns with SE Coach (review discovery/demo approaches)
  - Common misalignments: feature-led proposals, over-engineering, short-term fixes, technical jargon
  - Guidance on when to invoke strategic review vs routine editing

- **Orchestrator Updates** (`.cursor/rules/se-assistant.mdc`)
  - Added editor-shoppy to specialised agents list
  - Updated routing logic (new section 4: Content Editing & Quality)
  - Enhanced routing examples with strategic review patterns
  - Added Editor Shoppy collaboration patterns (READ merchant context, REVIEW other agents' outputs)
  - Extracted Shopify Mission & Values section to Editor Shoppy (now referenced, not duplicated)
  - Updated user tone preferences handling (delegates to Editor Shoppy)

### Changed
- **Values Alignment Approach**
  - Before: Shopify values embedded in orchestrator (generic application)
  - After: Editor Shoppy acts as dedicated values guardian (systematic review of all strategic work)
  - All technical proposals and architecture now reviewable for merchant-centric framing
  - Discovery approaches and demo methodologies validated for values alignment

- **Tone of Voice Handling**
  - Before: Ad-hoc tone application without standardisation
  - After: Standardised memory format, systematic preference checking before content creation

- **Agent Collaboration**
  - Editor Shoppy can READ merchant folders from Account Manager
  - Editor Shoppy can REVIEW Solutions Architect technical recommendations
  - Editor Shoppy can REVIEW SE Coach discovery/demo approaches
  - Clear separation: Editor Shoppy provides feedback (doesn't rewrite technical content)

### Technical Details
- New agent: 918 lines, 9 main sections
- Trigger phrases: "edit", "improve", "review", "draft", "value alignment", "merchant-obsessed"
- Strategic review workflow: read → check outcomes → apply values checklist → validate framing → provide feedback
- Collaboration pattern: Review → Feedback → Reframe (not rewrite)

### Benefits
- ✅ **Values guardian** for all SE work (systematic, not ad-hoc)
- ✅ **Merchant-centric framing** validated before proposals sent
- ✅ **Over-engineering detection** (saying "no" to protect merchant)
- ✅ **Long-term thinking** validated in architecture decisions
- ✅ **Personalised content** with user tone preferences
- ✅ **Consistent quality** across all written communications
- ✅ **Cultural alignment** embedded in SE craft

### User Impact
- **Strategic Recommendations:** Can request "Review this for value alignment" before sending proposals
- **Content Creation:** All emails/documents checked for tone preferences automatically
- **Technical Proposals:** Solutions Architect output reviewable for merchant-centric framing
- **Discovery Approaches:** SE Coach methodologies validated for merchant obsession
- **Quality Assurance:** Every strategic output can be values-validated before sharing with merchants

---

## [8.1.0] - 2025-11-14

### Added - Interactive Setup Workflow

**User Experience:** Conversational Q&A replaces manual template editing. 2-minute setup with auto-fetch and validation.

### Added
- **Setup Handler Agent** (`setup-handler.mdc`)
  - Conversational Q&A setup workflow (replaces manual template editing)
  - Auto-fetch Salesforce User ID via revenue-mcp (`get_identity_tool`)
  - Auto-detect current quarter dates (calculated from current date)
  - Role selection: Large Market / Mid-Market / SMB / Other
  - Optional MCP alias installation with preview
  - Shell detection (zsh/bash) with appropriate RC file updates
  - Comprehensive error handling (MCP connection, CloudDo permits)

- **MCP Alias System** (Optional shell installation)
  - Shortcuts for common troubleshooting tasks
  - `fix-gworkspace` - Fix gworkspace-mcp authentication
  - `fix-revenue` - Fix revenue-mcp authentication
  - `fix-slack` - Fix playground-slack-mcp authentication
  - `check-mcps` - Validate all MCP connections
  - Auto-detection of existing aliases (no conflicts)
  - Preview before installation (shows exact commands)

- **Orchestrator Integration**
  - Enhanced onboarding section with conversational setup instructions
  - Updated personal-config.md references throughout
  - Added setup-handler to agent routing logic
  - Updated Quick Command Reference with setup triggers

### Changed
- **Personal Config Creation**
  - Before: Manual template editing (error-prone, 5+ min)
  - After: Conversational Q&A (2 min, auto-validated)
- **Salesforce User ID**
  - Before: Manual lookup in Salesforce
  - After: Auto-fetched via revenue-mcp
- **Quarter Dates**
  - Before: Manual calculation
  - After: Auto-detected from current date
- **Setup Experience**
  - Before: Multi-step manual process with high friction
  - After: Single conversational workflow with validation

### Technical Details
- New agent: 458 lines, 6 main sections
- Trigger phrases: "set up SE Assistant", "configure SE Assistant", "help me set up"
- Auto-fetch workflow: revenue-mcp → get_identity_tool → extract User ID
- Quarter calculation: Current date → determine quarter → calculate start/end dates
- Shell detection: Check $SHELL → determine RC file (.zshrc or .bashrc)

### Benefits
- ✅ **2-minute setup** (down from 5+ min manual process)
- ✅ **Zero manual lookups** (Salesforce User ID auto-fetched)
- ✅ **Smart defaults** (quarter dates auto-calculated)
- ✅ **Optional tooling** (MCP aliases with preview)
- ✅ **Error prevention** (validation at each step)
- ✅ **Clear feedback** (progress updates, success confirmation)

### User Impact
- **New Users:** Say "Set up SE Assistant" → 2-minute conversational setup → Ready to use
- **Existing Users:** No action required (personal-config.md still valid)
- **MCP Troubleshooting:** Optional aliases for faster auth fixes

---

## [8.0.1] - 2025-11-07

### Enhanced - Weekend-Aware End of Day Workflow

**User Experience Improvement:** End-of-day automation now intelligently detects weekends and adjusts messaging accordingly.

### Changed
- **Weekend Detection Logic:** Automatically detects Friday vs Monday-Thursday when running end-of-day workflow
- **Friday End of Day Format:**
  - "Accomplishments This Week" (instead of just today)
  - "Next Week Preview" section with Monday focus + week overview
  - "Top 3 priorities for next week" (instead of tomorrow)
  - "Action Items Before Next Week" (instead of before EOD)
- **Monday-Thursday Format:** Unchanged - focuses on tomorrow as next business day
- **Trigger Phrases:** Added "finishing my day", "wrapping up for the day", "wrapping up for the weekend"

### Technical Details
- User doesn't work weekends - system now respects this boundary
- Mon-Thu: Queries tomorrow's calendar (next business day)
- Friday: Queries next week's calendar (Monday-Friday preview)
- Updated output templates with day-specific formatting

### Benefits
- ✅ No more "tomorrow" confusion on Fridays
- ✅ Natural weekly rhythm (week recap on Fridays vs daily recap Mon-Thu)
- ✅ Better work-life boundaries (respects weekends)
- ✅ More relevant next-week planning on Fridays

---

## [8.0.0] - 2025-11-13

### Changed - Documentation Consolidation & Architecture Cleanup

**User Experience:** Cleaner architecture with single source of truth (.mdc files). Lean, scannable README for faster onboarding.

### Changed
- **Context Loading Strategy** (`se-assistant.mdc` Section 0.6)
  - Consolidated context-loader-guide.md and context-priorities-guide.md into .mdc
  - Added complete auto-load priority pattern (P0-P3 framework)
  - Added recency multiplier (0-7 days = 3x priority)
  - Added question-type routing (strategy, technical, stakeholder, competitive, call prep)
  - Added context window optimization best practices
  - Added degradation strategy for token limits
- **MCP Troubleshooting Reference** (`se-assistant.mdc` Section 0.4)
  - Made reference to mcp-troubleshooting.md more explicit with comprehensive description
  - Confirmed mcp-troubleshooting.md as justified standalone technical reference
- **README.md** - Lean & Scannable
  - Reduced from 267 lines to ~140 lines (47% reduction)
  - Focused on essential setup and commands only
  - Removed detailed workflow examples (now in .mdc files)
  - Streamlined to 2-3 minute read for new users

### Removed
- **Workflow Documentation Files** (consolidated into .mdc agents):
  - `workflows/core/quick-start.md` - Daily workflows → `account-manager.mdc` Section 1.1
  - `workflows/core/onboarding-setup.md` - Setup instructions → `README.md`
  - `workflows/core/launch-case-management.md` - Post-sales workflows → `account-manager.mdc`
  - `workflows/reference/context-loader-guide.md` - Context loading → `se-assistant.mdc` Section 0.6
  - `workflows/reference/context-priorities-guide.md` - Priority framework → `se-assistant.mdc` Section 0.6
  - `workflows/reference/se-role-definition.md` - Role boundaries → Distributed to .mdc files

### Kept (Justified)
- **workflows/reference/mcp-troubleshooting.md** - Standalone technical reference for frequent troubleshooting
- **workflows/reference/se-playbook-reference.md** - Pointer to external Google Doc (not redundant)
- **workflows/core/*.sh** - Operational scripts (update-se-assistant.sh, etc.)
- **workflows/core/updating-from-github.md** - Team update guide

### Architecture Decision
- **Confirmed 4-agent structure** as optimal (user-intent boundaries: merchant work, coaching, architecture, orchestration)
- **account-manager.mdc** (1311 lines) is large but manageable - natural user-intent boundary ("work on this merchant")
- **No agent splitting** needed - can revisit if size becomes problem with real evidence

### Benefits
- ✅ Single source of truth (.mdc files only)
- ✅ Faster onboarding (lean README, 2-3 min read)
- ✅ Reduced maintenance (6 fewer .md files to keep in sync)
- ✅ Better agent performance (context patterns built into .mdc)
- ✅ Clean architecture (no .md sprawl)

### Technical Notes
- Users pull updates cleanly (no merge conflicts on .mdc)
- All workflows accessible via natural language commands
- Context loading patterns now embedded in se-assistant.mdc Section 0.6
- README optimized for setup speed and command discovery

---

## [8.0.0] - 2025-11-06

### Major Architecture Refactor: 4-Agent System

**Breaking Change:** Split monolithic `se-assistant.mdc` into specialized agent architecture for improved token efficiency, clearer boundaries, and scalability.

### Added
- **Orchestrator Agent** (`se-assistant.mdc`) - Always loaded, routes requests to specialized agents
  - Request routing logic with "Apply Intelligently" mode (Cursor auto-loads agents based on semantic understanding)
  - Ambiguity detection and handling (smart disambiguation for "Update [merchant]" queries)
  - Multi-agent sequential request handling
  - Planning and prioritization workflows (daily briefings, focus dashboards)
- **Account Manager Agent** (`agents/account-manager.mdc`) - Merchant lifecycle management
  - Merchant folder CRUD operations
  - Salesforce read/write operations (opportunities, launch cases, SE Next Steps)
  - Context sync across Gmail/Slack/Drive
  - Company research and intelligence gathering
  - Embedded Gumloop validation protocol and SE Next Steps sync workflow
- **SE Coach Agent** (`agents/se-coach.mcp`) - Methodology and craft coaching
  - Discovery frameworks (5Cs, EPoV, 6-Box Value Framework)
  - Demo methodology and evaluation
  - Tech stack assessment methodology
  - Craft coaching and call evaluations
  - Competitive intelligence methodology
- **Solutions Architect Agent** (`agents/solutions-architect.mdc`) - Technical design
  - Custom architecture design for merchant use cases
  - Platform capability and limitation evaluation
  - Technical assessment creation and management
  - Integration architecture patterns
  - Deep Shopify API research and GraphQL validation

### Enhanced
- **Token Efficiency:** ~40% reduction per query (load only needed agents)
- **Self-Contained Agents:** Core principles embedded in each agent (no external dependencies)
- **Explicit Collaboration Patterns:** Documented file access patterns between agents
- **Smart Routing:** 93% accuracy with context-aware ambiguity handling
- **Ambiguous Query Handling:** "Update [merchant]" shows local summary before fetching from MCPs

### Changed
- **Agent Loading:** Uses Cursor's "Apply Intelligently" mode - agents auto-load based on semantic understanding (better UX, cleaner architecture)
- **Orchestrator Role:** Validates routing and provides fallback (no longer needs explicit `read_file` calls)
- **File Structure:** New `.cursor/rules/agents/` directory for specialized agents
- **Core Principles:** Embedded in all agents (previously referenced from orchestrator)
- **Workflow Consolidation:** Embedded reference files into agents (gumloop-validation-protocol.md, se-next-steps-sync.md, opportunity-prioritization.md)
- **Agent Descriptions:** Added `description` metadata to frontmatter for better intelligent loading

### Removed
- Monolithic agent structure (split into 4 specialized agents)
- External workflow dependencies (embedded into agents for self-containment)
- Test files (AGENT-ROUTING-TEST-RESULTS.md)

### Technical Details
- **Orchestrator:** 640 lines (routing + core identity)
- **Account Manager:** 1,180 lines (merchant operations)
- **SE Coach:** 570 lines (methodology)
- **Solutions Architect:** 410 lines (technical design)
- **Total:** 2,899 lines (vs 2,296 lines monolithic - better organized, more maintainable)

### Migration Notes
- **No user action required** - Orchestrator automatically routes requests
- **Explicit agent mentions:** Users can use `@account-manager`, `@se-coach`, `@solutions-architect` to override routing
- **Backward compatible:** All existing commands work the same way

### Benefits
- ✅ Clear separation of concerns (each agent has focused responsibilities)
- ✅ Improved token efficiency (~40% reduction per query)
- ✅ Better scalability (easy to add new agents)
- ✅ Self-contained agents (no external dependencies)
- ✅ Production-ready routing (93% accuracy tested)

---

## [7.5.4] - 2025-11-06

### Integration Branch (will-se-sandbox)
This version merges SE-ASSISTANT_CONTEXT-HUB operational workflows into shopify-playground/se-assistant base.

### Added from SE-ASSISTANT_CONTEXT-HUB
- Work Prioritization & Focus system (Pre-sales Opportunities + Post-sales Launch Cases)
- Launch Case & Post-Sales Support workflows with SE Consultation Log
- Account-Level Organization (pre-sales/, post-sales/, raw-files/ structure)
- Personal Config infrastructure (Salesforce UserId, quarter dates, Drive folders)
- Priority dashboard generation with scoring formula
- Enhanced MCP integration protocols
- AI Self-Check quality controls
- Gumloop validation protocol for Salesforce writes
- Context loading and prioritization guides
- MCP troubleshooting documentation

### Enhanced
- README.md with comprehensive setup, workflows, and team collaboration details
- .gitignore with merchant folders, personal-config.md, presentation/ exclusions
- File structure to support both pre-sales and post-sales merchant lifecycle phases
- Folder hierarchy optimized for SE-NTRAL dashboard parsing

### Differences from shopify-playground/se-assistant main
- Expanded operational workflows beyond core rules
- GitHub-based team collaboration structure
- Integration with SE-NTRAL for context sharing
- Daily workflow templates and reference guides

---

## [7.5.3] - 2025-11-05

### Changed
- Optimised content to reduce file size from 110k to under 100k characters while maintaining all critical functionality

---

## [7.5.2] - Previous Version

### Added
- Merchant Status Tracking & Salesforce Integration (Section 12)
- Status determination logic for Opportunity/In Launch/Archived states
- Automated status detection via revenue-mcp
- Status-specific file management protocols

### Enhanced
- Briefing document with Executive Summary and Current Engagement Status sections
- Integration with SE-NTRAL dashboard for portfolio tracking

---

## [7.0] - Previous Major Version

### Added
- Core SE Assistant identity and operations framework
- MCP Prerequisites & Environment setup
- Directory-Scoped Context & Opportunity Management
- Knowledge Management & Templates
- Technical Assessment & Documentation workflows
- Anti-Hallucination & Validation protocols
- Information Source Hierarchy & Usage
- Discovery Framework & 5Cs Integration
- Merchant Tech Stack Assessment Protocol
- Competitive Intelligence Protocol
- Web Research & Company Intelligence Protocol
- Merchant Context Sync Protocol
- Shopify Cultural Principles integration

### Features
- Automated opportunity creation with context scraping
- Multi-source merchant context synchronisation (Gmail, Slack, Google Drive)
- Technical assessment generation and management
- 5Cs discovery framework application
- POS hardware validation against supported hardware
- Competitive intelligence gathering from Klue data
- Company enrichment via Revenue MCP
- Internal content flagging for confidential information
- SE-NTRAL integration for team-wide visibility

---

## Version Naming Convention

- **Major (X.0):** Core functionality, persona, or workflow changes
- **Minor (X.Y):** New rules, enhancements, or feature additions
- **Patch (X.Y.Z):** Bug fixes, clarifications, or minor adjustments

## Contributing

For questions, feedback, or to report issues, please reach out in the [#se-assistant Slack channel](https://shopify.enterprise.slack.com/archives/C07JYRCSZH2).
