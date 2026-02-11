# SE Assistant v11.0

AI-powered assistant for Shopify Solutions Engineering (SE) teams, shared across teams via GitHub.

## Architecture

v11.0 uses **Cursor 2.4 subagent architecture** — specialized agents with parallel execution, fast model routing, and 45% context reduction:

```
.cursor/
├── always-loaded-instructions.md   # Universal rules (~50 lines)
│
├── agents/                         # 20 specialized subagents
│   ├── orchestration/
│   │   └── orchestrator.md         # Routing + multi-agent sequencing
│   ├── research/
│   │   ├── platform-researcher.md  # Shopify features, pricing, APIs
│   │   ├── competitive-researcher.md # Competitive intelligence gathering
│   │   └── api-specialist.md       # GraphQL/API validation
│   ├── design/
│   │   └── solution-designer.md    # Technical architecture design
│   ├── content/
│   │   ├── content-drafter.md      # Email/proposal drafting
│   │   ├── content-editor.md       # Content polish
│   │   └── values-guardian.md      # Strategic review
│   ├── merchant-ops/
│   │   ├── context-syncer.md       # Gmail/Slack/Drive sync
│   │   ├── salesforce-writer.md    # Salesforce field updates
│   │   └── merchant-folder-manager.md # Folder operations
│   ├── evaluation/
│   │   ├── call-evaluator.md       # Competency ratings
│   │   └── enneagram-coach.md      # Type-specific coaching
│   ├── competitive/
│   │   ├── competitive-researcher.md # Intel gathering
│   │   └── competitive-positioner.md # Strategy/objection handling
│   ├── feedback/
│   │   └── product-feedback-drafter.md # Gap documentation
│   └── background/
│       ├── merchant-context-loader.md # Auto-loads on merchant files
│       ├── task-context-loader.md     # Auto-loads on task files
│       └── research-quality-validator.md # Framework enforcement
│
├── skills/                         # Progressive-loading workflows
│   ├── daily-briefing/             # Morning + EOD + standup briefings
│   ├── merchant-sync/              # Context sync with incremental intelligence
│   ├── merchant-research/          # BigQuery-powered analysis
│   ├── call-prep/                  # Call preparation digests
│   ├── prioritization/             # Work prioritization
│   ├── setup/                      # Onboarding
│   ├── troubleshooting/            # MCP diagnostics
│   ├── se-ntral-ops/               # SE-NTRAL integration
│   ├── workspace-review/           # OODA review loop
│   └── competitive-intelligence/   # Battle cards, positioning [NEW v11.0]
│
queries/                            # BigQuery query library (48+ SQL files)
```

**How it works:**
- `always-loaded-instructions.md` loads universal principles (~50 lines, 48% reduction from v10.3)
- Subagents load automatically via description-based intelligent routing
- Background subagents auto-trigger on glob patterns (merchants/**/*.md, tasks/**)
- Skills load progressively: SKILL.md first, then references/ on demand
- **75% of operations use fast model** (2-3x speed improvement)
- **5 parallel execution pools** for simultaneous operations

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
- `.cursor/always-loaded-instructions.md` — universal principles
- `.cursor/agents/` — all 20 subagents
- `.cursor/skills/` — all skills (each skill owns its own templates in `references/`)
- `.cursor/rules/archive-v10.3/` — archived MDC files (rollback reference)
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

**v11.0.0 — Cursor 2.4 Subagent Architecture** (February 11, 2026)

Major architecture transformation: 9 MDC agents → 20 specialized subagents with 45% context reduction, 75% fast model usage, and 5 parallel execution pools.

See [CHANGELOG.md](CHANGELOG.md) for full history and [.cursor/agents/MIGRATION-SUMMARY.md](.cursor/agents/MIGRATION-SUMMARY.md) for migration details.
