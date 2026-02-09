# SE Assistant v10-Constellation

AI-powered Solutions Engineering assistant for Shopify, shared across SE teams via GitHub.

## Architecture

v10 uses a **composable stack** — four layers that load progressively based on context:

```
.cursor/
├── rules/                          # Lean rules (identity + routing)
│   ├── core.mdc                    # Always-applied (~120 lines)
│   ├── account-manager.mdc         # Agent-requested
│   ├── solutions-architect.mdc     # Agent-requested
│   ├── editor-shoppy.mdc           # Agent-requested
│   ├── competebot.mdc              # Agent-requested
│   ├── se-coach.mdc                # Agent-requested
│   ├── merchant-context.mdc        # Glob: merchants/**/*.md
│   └── task-context.mdc            # Glob: tasks/**
│
└── skills/                         # Progressive-loading workflows
    ├── daily-briefing/             # Morning + EOD briefings
    ├── merchant-sync/              # Context sync from Gmail/Slack/Drive
    ├── call-prep/                  # Call preparation digests
    ├── prioritization/             # Work prioritization dashboard
    ├── setup/                      # SE Assistant onboarding
    ├── troubleshooting/            # MCP diagnostics
    └── se-ntral-ops/               # SE-NTRAL integration
```

**How it works:**
- `core.mdc` loads on every interaction (~120 lines vs v9's 753-line orchestrator)
- Agent rules load only when the AI decides they're relevant (by description match)
- Glob rules auto-attach when you open merchant or task files
- Skills load progressively: SKILL.md first, then references/ on demand

## Setup

```bash
# Clone the repo
git clone git@github.com:shopify-playground/se-assistant.git "SE Assistant"
cd "SE Assistant"

# Run setup
# In Cursor, ask: "Set up SE Assistant"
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
| New merchant | "New Opportunity: Acme Corp" |

## What's Shared vs Personal

**Shared via Git (everyone gets updates):**
- `.cursor/rules/` — all rules
- `.cursor/skills/` — all skills (each skill owns its own templates in `references/`)
- `reference/` — shared reference docs and templates not owned by a single skill
- `tasks/schema.json`, `.cursorignore`, `.gitignore`

**Personal (gitignored):**
- `personal-config.md` — your Salesforce ID, calendar rules, preferences
- `merchants/` — your merchant folders and context
- `tasks/active/*.json` — your task instances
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

**v10.0.0 — Constellation** (February 9, 2026)

See [CHANGELOG.md](CHANGELOG.md) for full history.
