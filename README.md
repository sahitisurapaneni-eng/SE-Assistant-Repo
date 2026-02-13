# SE Assistant

**v11.0 — Cursor 2.4 Subagent Architecture**

AI-powered assistant for Shopify Solutions Engineering teams. Complete architectural transformation from monolithic rules to hybrid composable system with 80% context reduction.

## Architecture

Hybrid composable stack — rules (identity/routing), subagents (focused execution), skills (workflows), glob rules (context):

```
.cursor/
├── rules/                          # Always-on context + agent routing
│   ├── core.mdc                    # Universal principles (alwaysApply)
│   ├── account-manager.mdc         # Merchant lifecycle + sync routing
│   ├── solutions-architect.mdc     # Platform expertise routing
│   ├── editor-shoppy.mdc           # Drafting + values routing
│   ├── competebot.mdc              # Competitive intel routing
│   ├── se-coach.mdc                # Coaching + evaluation routing
│   ├── research-methodology.mdc    # Data analysis framework
│   ├── merchant-context.mdc        # Glob: merchants/**/*.md
│   └── task-context.mdc            # Glob: tasks/**
│
├── agents/                         # Cursor 2.4 subagents (context-isolated)
│   ├── platform-researcher.md      # Fast model — platform lookups
│   ├── competitive-researcher.md   # Fast model — competitive research
│   ├── solution-designer.md        # Architecture + solution design
│   └── call-evaluator.md           # Competency ratings + coaching
│
├── skills/                         # Progressive-loading workflows (15 skills)
│   ├── call-prep/                  # Call preparation digests
│   ├── competitive-intelligence/   # Battle cards, S.T.A.R. positioning
│   ├── daily-briefing/             # Morning + EOD + standup briefings
│   ├── editor-shoppy/              # Drafting, editing, values guardian
│   ├── merchant-research/          # BigQuery-powered analysis
│   ├── merchant-sync/              # Context sync (Gmail/Slack/Drive/SF)
│   ├── prioritization/             # Work prioritisation dashboard
│   ├── product-feedback/           # Product gap documentation
│   ├── salesforce-ops/             # SF writes + merchant folder lifecycle
│   ├── se-coach/                   # Challenger, Demo2Win, Enneagram
│   ├── se-ntral-ops/               # SE-NTRAL integration
│   ├── setup/                      # Onboarding + configuration
│   ├── solutions-architect/        # Platform expertise + API research
│   ├── troubleshooting/            # MCP diagnostics
│   └── workspace-review/           # OODA review loop
│
queries/                            # BigQuery query library (48+ SQL files)
reference/                          # Shared reference docs + templates
```

**How it works (v11.0 improvements):**
- **80% context reduction:** ~500 lines typical load vs ~7,900 in v9
- **Core rule:** `core.mdc` loads universal principles on every conversation (~120 lines, replaces 753-line orchestrator)
- **Lean routing:** Agent rules (~30-100 lines) load when query matches description
- **Subagents:** `.cursor/agents/` execute focused tasks with model selection (`fast` for research, `inherit` for complex work)
- **Glob rules:** Auto-attach when you open merchant or task files
- **Progressive skills:** SKILL.md loads first (~50-100 lines), then `references/` on demand (200-700 lines per reference)

## Setup

```bash
# Clone the repo
git clone git@github.com:shopify-playground/se-assistant.git "SE Assistant"
cd "SE Assistant"

# In Cursor, ask: "Set up the assistant"
```

The setup skill walks you through personal-config.md creation, MCP installation, Cursor settings verification, and Salesforce identity auto-fetch.

**Recommended Cursor settings:** `claude-4.6-opus-high` model, MAX mode, Agent mode, Editor layout.

## Quick Start

Just ask naturally — routing is automatic:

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
| Validate setup | "Validate my setup" |

## What's Shared vs Personal

**Shared via Git (everyone gets updates):**
- `.cursor/rules/` — 8 lean routing rules (30-150 lines each)
- `.cursor/agents/` — 4 Cursor 2.4 subagents with model selection
- `.cursor/skills/` — 15 workflow skills (each skill owns its own templates in `references/`)
- `queries/` — 48+ BigQuery SQL query library
- `reference/` — shared reference docs and templates
- `VERSION`, `CHANGELOG.md`, `CONTRIBUTING.md`, `tasks/schema.json`, `.cursorignore`, `.gitignore`

**Personal (gitignored):**
- `personal-config.md` — your role, Salesforce ID, calendar rules, preferences
- `merchants/` — your merchant folders and context
- `tasks/active/*.json` — your task instances

## MCP Requirements

**Core (required):** `gworkspace-mcp`, `revenue-mcp`, `playground-slack-mcp`, `se-ntral`
**Advanced:** `gumloop-mcp-tools`, `support-core`, `vault-mcp`, `vault-set-search`, `data-portal-mcp`, `scout`, `dev-mcp`, `fellow-mcp` (meeting notes enrichment)

MCPs are configured in `~/.cursor/mcp.json`. The setup skill handles installation and validation.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for branch naming, PR workflow, and SE-NTRAL impact guidelines.

**Product owners:** Ben Homer ([BenHomerShopify](https://github.com/BenHomerShopify)), William Bedard ([WilliamBedard](https://github.com/WilliamBedard))

## Updating

```bash
cd "SE Assistant"
git pull origin main
```

## Version

See [VERSION](VERSION) for current version. See [CHANGELOG.md](CHANGELOG.md) for full history.
