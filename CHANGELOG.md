# SE Assistant Changelog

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
