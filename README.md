# SE Assistant v10.3

AI-powered assistant for Shopify Solutions Engineering (SE) teams, shared across teams via GitHub.

## Architecture

v10.3 uses a **composable stack** — four layers that load progressively based on context:

```
.cursor/
├── rules/                          # Lean rules (identity + routing)
│   ├── core.mdc                    # Always-applied (~100 lines)
│   ├── account-manager.mdc         # Agent-requested (Salesforce + sync)
│   ├── solutions-architect.mdc     # Agent-requested (platform expertise)
│   ├── editor-shoppy.mdc           # Agent-requested (drafting + values)
│   ├── competebot.mdc              # Agent-requested (competitive intel)
│   ├── se-coach.mdc                # Agent-requested (coaching + evaluation)
│   ├── research-methodology.mdc    # Agent-requested (data analysis)
│   ├── merchant-context.mdc        # Glob: merchants/**/*.md
│   └── task-context.mdc            # Glob: tasks/**
│
├── skills/                         # Progressive-loading workflows
│   ├── daily-briefing/             # Morning + EOD + standup briefings
│   ├── merchant-sync/              # Context sync with incremental intelligence
│   ├── merchant-research/          # BigQuery-powered analysis [NEW]
│   ├── call-prep/                  # Call preparation digests
│   ├── prioritization/             # Work prioritization
│   ├── setup/                      # Onboarding
│   ├── troubleshooting/            # MCP diagnostics
│   ├── se-ntral-ops/               # SE-NTRAL integration
│   └── workspace-review/           # OODA review loop
│
queries/                            # BigQuery query library (48+ SQL files) [NEW]
```

**How it works:**
- `core.mdc` loads on every interaction — reads `personal-config.md`
- Agent rules load only when the AI decides they're relevant (by description match)
- Glob rules auto-attach when you open merchant or task files
- Skills load progressively: SKILL.md first, then references/ on demand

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

Just ask naturally — the orchestrator routes automatically:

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

## What's Shared vs Personal

**Shared via Git (everyone gets updates):**
- `.cursor/rules/` — all rules
- `.cursor/skills/` — all skills (each skill owns its own templates in `references/`)
- `queries/` — BigQuery query library
- `reference/` — shared reference docs and templates not owned by a single skill
- `tasks/schema.json`, `.cursorignore`, `.gitignore`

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

## Updating

```bash
cd "SE Assistant"
git pull origin main
```

Cursor shows a notification when updates are available if git tracking is configured.

## Version

**v10.1.0 — ProServe** (February 9, 2026)

See [CHANGELOG.md](CHANGELOG.md) for full history.
