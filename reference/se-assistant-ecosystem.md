# SE Assistant Ecosystem

## What is the SE Assistant?

The SE Assistant is an AI-powered Cursor workspace used daily by Shopify's Solutions Engineering teams. It combines rules, skills, subagents, and MCP integrations to support the full SE workflow — from merchant research and call prep to drafting communications and competitive positioning.

- **Technology:** [Cursor IDE](https://cursor.com) with composable AI architecture (rules + skills + subagents)
- **Repository:** [github.com/shopify-playground/se-assistant](https://github.com/shopify-playground/se-assistant)
- **Users:** Shopify SEs globally — each user has their own Cursor instance tracking the `main` branch

## What is SE-NTRAL?

SE-NTRAL is the collaborative intelligence frontend for the SE Assistant. It's a web application hosted on [Quick](https://quick.shopify.io) (Shopify's internal deployment platform for static sites) where merchant context and user tasks are stored globally.

- **URL:** [se-ntral.quick.shopify.io](https://se-ntral.quick.shopify.io)
- **Repository:** [github.com/shopify-playground/SE-NTRAL](https://github.com/shopify-playground/SE-NTRAL)
- **Managed by:** Stephen Brook ([ste-brook](https://github.com/ste-brook)) — deployment and codebase management
- **Supported by:** Ben Homer ([BenHomerShopify](https://github.com/BenHomerShopify)) — product direction and SE-NTRAL/SE Assistant integration

**SE-NTRAL is NOT the source of truth** — it is collaborative intelligence. Authoritative sources (Salesforce, Shopify docs, merchant data) always take priority. See the Information Source Hierarchy in the core rule.

## How They Work Together

```
SE Assistant (Cursor)                    SE-NTRAL (Quick)
========================                 ====================
- Local merchant folders                 - Global merchant index
- Local task files                       - Shared task board
- AI-powered workflows                   - Collaboration layer
- Personal config                        - Cross-SE visibility
         |                                        |
         |-------- Sync (Cursor → SE-NTRAL) ----->|
         |                                        |
         |<------- Query (SE-NTRAL MCP) ----------|
```

- **Users sync** from Cursor into SE-NTRAL using the sync function at [se-ntral.quick.shopify.io/sync.html](https://se-ntral.quick.shopify.io/sync.html)
- **The SE Assistant queries** SE-NTRAL via the `se-ntral` MCP for collaborative intelligence (how other SEs handled similar situations)
- **SE-NTRAL is the collaboration layer** — reducing duplication of effort across the SE team
- **Cursor is the execution layer** — where daily work happens with AI assistance

## Update Flow

Product owners maintain the SE Assistant codebase:

1. Features are built in branches (see [CONTRIBUTING.md](../CONTRIBUTING.md))
2. PRs are reviewed and merged into `staging` for testing
3. Tested features are merged into `main` for release
4. Users update by running `git pull origin main` in their Cursor workspace

## Product Owners

- **Ben Homer** ([BenHomerShopify](https://github.com/BenHomerShopify)) — product direction, SE-NTRAL integration
- **William Bedard** ([WilliamBedard](https://github.com/WilliamBedard)) — architecture, Cursor platform optimisation

Only product owners merge into `main`.

## Recommended Cursor Settings

For the best experience with the SE Assistant:

- **Model:** `claude-4.6-opus-high` (or latest recommended high-capability model)
- **Mode:** MAX mode (expanded context and tool access)
- **Interface:** Agent mode (enables MCP tools and multi-step workflows)
- **Layout:** Editor layout (optimal for the SE workflow)

These settings are verified during the setup skill ("Set up the assistant" or "Validate my setup").

## Architecture Overview

```
.cursor/
├── rules/              # Always-on context (core, merchant-context, task-context, research-methodology)
├── agents/             # Cursor 2.4 subagents (platform-researcher, competitive-researcher, solution-designer, call-evaluator)
└── skills/             # Progressive-loading workflows (15 skills with references)

queries/                # BigQuery SQL library (48+ validated queries)
reference/              # Shared reference docs and templates
merchants/              # Personal merchant folders (gitignored)
tasks/                  # Personal task files (gitignored)
```

**How routing works:**
- `core.mdc` (alwaysApply) loads universal principles on every conversation
- `merchant-context.mdc` and `task-context.mdc` auto-attach via glob patterns when relevant files are open
- Agent rules (`.mdc`) load based on query matching their description
- Subagents (`.cursor/agents/`) execute focused tasks with model selection (fast for research, inherit for complex work)
- Skills load progressively: SKILL.md first, then `references/` on demand

## MCP Environment

**Core (required):** `gworkspace-mcp`, `revenue-mcp`, `playground-slack-mcp`, `se-ntral`
**Advanced:** `gumloop-mcp-tools`, `support-core`, `vault-mcp`, `data-portal-mcp`, `scout`, `dev-mcp`, `vault-set-search`

MCPs are configured in `~/.cursor/mcp.json`. The setup skill handles installation and validation.
