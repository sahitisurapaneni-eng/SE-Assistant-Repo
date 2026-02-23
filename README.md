# SE Assistant v10.0

AI-powered assistant for Shopify Solutions Engineering (SE) teams, shared across teams via GitHub.

## Architecture

v10.0 uses **Cursor 2.4 primitives** — rules (always-on context), skills (workflows), and subagents (context-isolated execution):

```
.cursor/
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
├── skills/                         # 19 skills (progressive-loading workflows)
│   ├── call-prep/                  # Call preparation digests
│   ├── competitive-intelligence/   # Battle cards, positioning, S.T.A.R.
│   ├── daily-briefing/             # Morning + EOD + standup briefings
│   ├── drive-export/               # Export assessments + VTPs to Google Drive
│   ├── editor-shoppy/              # Drafting, editing, values guardian
│   ├── merchant-research/          # BigQuery-powered analysis
│   ├── merchant-sync/              # Context sync (Gmail/Slack/Drive/SF)
│   ├── prioritization/             # Work prioritization dashboard
│   ├── privacy-advisor/            # Privacy guidance (GDPR, DPAs, compliance)
│   ├── product-feedback/           # Product gap documentation
│   ├── salesforce-ops/             # SF writes + merchant folder lifecycle
│   ├── se-coach/                   # Challenger, Demo2Win, Enneagram
│   ├── se-ntral-ops/               # SENTRAL integration
│   ├── setup/                      # Onboarding + configuration
│   ├── solutions-architect/        # Platform expertise, API research
│   ├── troubleshooting/            # MCP diagnostics
│   ├── technical-assessment/       # Generate or validate TAs (ENT/EMEA/AMER-APAC template auto-selection)
│   ├── vtp-generator/              # Vetted Technical Plans for ENT deals (generate/assist/validate)
│   └── workspace-review/           # OODA review loop
│
queries/                            # BigQuery query library (49 SQL files)
```

**How it works:**
- `rules/core.md` loads universal principles on every chat (alwaysApply: true)
- `rules/merchant-context.mdc` and `task-context.mdc` auto-attach via `globs` patterns
- Subagents are used for context-heavy parallel research (4 focused specialists)
- Skills load progressively: SKILL.md first, then references/ on demand
- Cursor's main agent routes automatically based on skill/subagent descriptions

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
- `.cursor/skills/` — 19 skills (each skill owns its own templates in `references/`)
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

MCPs are configured in `~/.cursor/mcp.json`. The setup skill handles installation.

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

Complete architectural overhaul: monolithic rules replaced with composable Cursor 2.4 primitives. 4 rules, 4 subagents, 19 skills. ~80% context reduction per interaction. Zero capability loss from v9.5.

See [CHANGELOG.md](CHANGELOG.md) for full history and [docs/MIGRATION-SUMMARY.md](docs/MIGRATION-SUMMARY.md) for migration details.
