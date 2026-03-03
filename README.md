# SE Assistant

AI-powered assistant for Shopify Solutions Engineering (SE) teams. Works with both **Cursor** and **Claude Code** — full feature parity between IDEs.

## Architecture

SE Assistant uses a dual-IDE architecture — the same 20 skills available in both Cursor and Claude Code:

```
.cursor/                            # Cursor IDE
├── rules/                          # 4 rules (always-on context)
│   ├── core.md                     # Universal principles (alwaysApply: true)
│   ├── merchant-context.mdc        # Auto-loads on merchants/**/*.md
│   ├── task-context.mdc            # Auto-loads on tasks/**
│   └── research-methodology.md     # Facts-Patterns-Anomalies-Sources
│
├── agents/                         # 4 subagents (context-isolated)
│   ├── platform-researcher.md      # Shopify features, pricing, APIs
│   ├── competitive-researcher.md   # Klue, Vault, SENTRAL research
│   ├── solution-designer.md        # Technical architecture design
│   └── call-evaluator.md           # Competency ratings, scorecards
│
└── skills/                         # 20 skills (progressive-loading workflows)
    └── [see list below]

.claude/                            # Claude Code
└── skills/                         # 20 skills (mirrors .cursor/skills/)
    └── [same skill list]

CLAUDE.md                           # Root config (Universal Principles, inlined agents)
queries/CLAUDE.md                   # Research methodology (auto-loads in queries/ context)
tasks/CLAUDE.md                     # Task system (auto-loads in tasks/ context)
.mcp.json                           # MCP server config template

queries/                            # BigQuery query library (49 SQL files)
```

### Skills (20 total, available in both IDEs)

| Skill | Purpose |
|-------|---------|
| call-prep | Call preparation briefings from calendar + merchant context |
| competitive-intelligence | Battle cards, S.T.A.R. objection handling, positioning |
| daily-briefing | Morning/EOD briefings, standup, geekbot |
| demo-followup | Branded HTML follow-up email after pre-sales demo |
| drive-export | Export TAs and VTPs to Google Drive as Docs |
| editor-shoppy | Draft/edit emails, proposals, post-call follow-ups |
| merchant-research | BigQuery merchant analysis (conversion, apps, catalog) |
| merchant-sync | Sync merchant context from Gmail, Slack, Drive, Salesforce |
| prioritization | Priority dashboard from Salesforce Opportunities + Cases |
| privacy-advisor | GDPR, CCPA, DPA guidance for merchant conversations |
| product-feedback | Draft Salesforce product feedback for gaps/limitations |
| salesforce-ops | Salesforce write operations + merchant folder lifecycle |
| se-coach | Discovery/demo coaching (Challenger + Demo2Win) |
| se-ntral-ops | SENTRAL queries, attribution, task sync |
| setup | SE Assistant onboarding and MCP configuration |
| solutions-architect | Platform expertise, API research, solution design |
| technical-assessment | Generate/validate TAs (ENT, EMEA, AMER/APAC templates) |
| troubleshooting | Diagnose MCP connection issues |
| vtp-generator | Generate/validate Vetted Technical Plans (ENT only) |
| workspace-review | OODA-loop workspace review |

**How it works (Cursor):**
- `rules/core.md` loads universal principles on every chat (alwaysApply: true)
- `rules/merchant-context.mdc` and `task-context.mdc` auto-attach via `globs` patterns
- Subagents are used for context-heavy parallel research (4 focused specialists)
- Skills load progressively: SKILL.md first, then references/ on demand
- Cursor's main agent routes automatically based on skill/subagent descriptions

**How it works (Claude Code):**
- `CLAUDE.md` loads universal principles and inlined agent personas
- `queries/CLAUDE.md` auto-loads when working in the `queries/` subdirectory
- `tasks/CLAUDE.md` auto-loads when working in the `tasks/` subdirectory
- Skills in `.claude/skills/` route automatically based on descriptions
- `.mcp.json` configures all 13 MCP servers (requires personalization — see Setup)

## Setup

```bash
# Clone the repo
git clone git@github.com:shopify-playground/se-assistant.git "SE Assistant"
cd "SE Assistant"

# Run setup
# In Cursor, ask: "Set up the assistant"
```

The setup skill walks you through personal-config.md creation, MCP installation, and Salesforce identity auto-fetch.

## Quick Start

Just ask naturally — Cursor routes automatically:

| What you want | What to say |
|---------------|-------------|
| Morning briefing | "Start my day" |
| Sync merchant context | "Run the sync" |
| Technical question | "Does Shopify support X?" |
| Draft an email | "Draft reply to [merchant] email" |
| Competitive positioning | "How do I position against [competitor]?" |
| Work priorities | "What should I focus on?" |
| Call preparation | "Prep for my calls tomorrow" |
| SE coaching | "Coach me on this discovery call" |
| Research merchant | "Research conversion for [merchant]" |
| App audit | "Run an app audit for [merchant]" |
| Generate standup | "Generate standup" |
| Review workspace | "Review workspace" |
| New merchant | "New Opportunity: Acme Corp" |
| Update Salesforce | "Update next steps for [opportunity]" |
| Export to Drive | "Export [merchant] to Drive" |
| Generate / validate TA | "Generate TA for [merchant]" / "Validate my TA" |
| Generate VTP (ENT) | "Generate VTP for [merchant]" |
| Validate setup | "Validate my setup" |

## What's Shared vs Personal

**Shared via Git (everyone gets updates):**
- `.cursor/rules/` — 4 rules (core, merchant-context, task-context, research-methodology)
- `.cursor/agents/` — 4 subagents (platform-researcher, competitive-researcher, solution-designer, call-evaluator)
- `.cursor/skills/` — 20 skills (each skill owns its own templates in `references/`)
- `queries/` — BigQuery query library
- `reference/` — shared reference docs and templates (technical-assessment-templates/, legacy template)
- `VERSION`, `CHANGELOG.md`, `CONTRIBUTING.md`, `tasks/schema.json`, `.cursorignore`, `.gitignore`

**Personal (gitignored):**
- `personal-config.md` — your role, Salesforce ID, calendar rules, preferences
- `merchants/` — your merchant folders and context
- `tasks/active/*.json` — your task instances
- `tasks/time-records.jsonl` — your time tracking data (PS only)
- `current-q-priorities.md` — your priority dashboard

## MCP Requirements

**Core (required):** `gworkspace-mcp`, `revenue-mcp`, `playground-slack-mcp`, `se-ntral`
**Advanced:** `gumloop-mcp-tools`, `support-core`, `vault-mcp`, `data-portal-mcp`, `scout`, `dev-mcp`

MCPs are configured in:
- `.mcp.json` (repo root) — Claude Code users
- `~/.cursor/mcp.json` (home directory) — Cursor users

The setup skill handles installation.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for branch naming, PR workflow, and SENTRAL impact guidelines.

**Product owners:** Ben Homer ([BenHomerShopify](https://github.com/BenHomerShopify)), William Bedard ([WilliamBedard](https://github.com/WilliamBedard))

## Updating

```bash
cd "SE Assistant"
git pull origin main
```

Cursor shows a notification when updates are available if git tracking is configured.

## Version

**v10.0.0 — Constellation Architecture + Cursor 2.4 Best Practices** (February 2026)

Complete architectural overhaul: monolithic rules replaced with composable Cursor 2.4 primitives. 4 rules, 4 subagents, 20 skills. ~80% context reduction per interaction. Zero capability loss from v9.5.

See [CHANGELOG.md](CHANGELOG.md) for full history and [docs/MIGRATION-SUMMARY.md](docs/MIGRATION-SUMMARY.md) for migration details.
