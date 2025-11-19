# SE Assistant

AI-powered research assistant for Shopify SE work. Automates context gathering from Gmail, Slack, Drive, and Salesforce to help you research faster and prioritize smarter.

**Built for SEs. Syncs to [SE-NTRAL](https://se-ntral.quick.shopify.io/) for team sharing.**

**✨ New in v8.5.0:** Agent transparency indicators (`[Agent Name]` prefix) + parallel MCP queries for 2-3x faster performance on complex queries.

---

## 🚀 One-Click Setup

**New users OR existing users updating to latest version:**

📋 **Copy-paste this into Cursor:**

```
Read the setup workflow from https://github.com/shopify-playground/se-assistant/blob/main/workflows/core/setup-workflow.md and execute the setup/migration workflow as instructed. Detect if I'm a new user or existing user, then follow the appropriate path.
```

The workflow automatically:
- ✅ Detects if you're new or existing user
- ✅ Installs/updates all agents to latest version
- ✅ Migrates merchant folders to new structure (preserves all files)
- ✅ Generates `personal-config.md` (auto-fetches Salesforce UserId)
- ✅ Validates MCP connections
- ✅ Reports status and suggests next steps

**Full workflow documentation:** [GitHub - setup-workflow.md](https://github.com/shopify-playground/se-assistant/blob/main/workflows/core/setup-workflow.md) or see local: [`workflows/core/setup-workflow.md`](workflows/core/setup-workflow.md)

---

### Prerequisites

**MCPs required** - These connect the AI to Shopify's internal tools:
- Revenue MCP (Salesforce, account data)
- GWorkspace MCP (Gmail, Drive, Calendar)
- Slack MCP (team conversations)
- Vault MCP (internal knowledge)

**Setup guide:** [Shopify MCP Documentation](https://vault.shopify.io/ai/mcp_servers)

**Test MCPs:** `@se-assistant "Get my Salesforce UserId"` (should return your ID)

**Troubleshooting:** See `troubleshooting.mdc` or Vault MCP pages for setup and diagnostics

---

## Essential Commands

**Daily Work:**
- `"start my day"` - Morning briefing (calendar, Slack, priorities)
- `"end my day"` - Daily wrap-up, tomorrow preview
- `"What should I focus on?"` - Priority dashboard

**Merchant Management:**
- `"New Opportunity: [Name]"` - Create pre-sales folder + auto-context
- `"New Launch Case: [Name]"` - Create post-sales folder + Case data
- `"Sync merchant context for [Name]"` - Refresh from Gmail/Slack/Drive
- `"Update [merchant] briefing"` - Update briefing document

**Research & Prep:**
- `"Give me feedback on this call"` - Call evaluation (se-coach)
- `"Design architecture for [merchant]"` - Technical design (solutions-architect)
- `"Create technical assessment for [Name]"` - Generate technical assessment

**Priorities:**
- `"Update my priority dashboard"` - Tier 1/2/3 opportunities
- `"Show my active Launch Cases"` - Post-sales pipeline

---

## How It Works

**5-agent architecture:**
- **Orchestrator** - Core identity, universal principles, cross-agent workflows (always loaded)
- **Account Manager** - Merchant folders, Salesforce, context sync
- **SE Coach** - Discovery frameworks, demo methodology, coaching
- **Solutions Architect** - Architecture design, platform research, app recommendations
- **Editor Shoppy** - Content creation/editing, Shopify values alignment

**Just ask naturally** - Cursor's intelligence loads the right agent based on your request. Use `@account-manager`, `@se-coach`, `@solutions-architect`, or `@editor-shoppy` if you want to be explicit.

---

## 🔄 Getting Updates

Cursor auto-syncs updates from the team repo. Look for (↓) in bottom-left status bar → click "Sync Changes".

**Alternative:** `Cmd+Shift+P` → `Run Task: 🔄 Update SE Assistant`

**Your files are protected** - `merchants/*`, `personal-config.md`, and dashboards won't be overwritten.

---

## 📁 What Gets Created

When you create a merchant folder, SE Assistant automatically pulls:
- Gmail threads
- Slack conversations
- Drive documents
- Salesforce opportunity/case data
- Company research

**Current structure** (simplified, core files at root):
```
merchants/[Company Name]/
├── briefing-document.md          # Executive summary, stakeholders, timeline
├── discovery-assessment.md       # 5Cs framework, challenges, requirements
├── technical-assessment.md       # Tech stack, proposed solutions (consolidated)
└── raw-files/
    ├── config.md                 # Salesforce/Slack/Drive links
    ├── emails/                   # Gmail threads
    ├── slack.md                  # Slack conversations
    ├── meeting-notes/            # Call transcripts
    ├── documents/                # Proposals, presentations, launch plans
    ├── key-resources/            # Merchant-provided docs, RFPs
    └── additional-context/       # Competitive analysis, research
```

**Migration note:** Old `pre-sales/` and `post-sales/` folders are automatically migrated to this structure. See [`workflows/core/setup-workflow.md`](workflows/core/setup-workflow.md) for details.

---

## Where to Get Help

**Technical Issues:**
- MCP troubleshooting: See `troubleshooting.mdc` or Vault MCP pages
- Test MCPs: `@se-assistant "Get my Salesforce UserId"`

**Common Issues:**
- Returns other SEs' opps → Check `personal-config.md` has correct Salesforce UserId
- MCP not working → Cursor settings → Features → Model Context Protocol → Re-auth

**Version History:** [CHANGELOG.md](CHANGELOG.md)

**Questions?** Contact @william.bedard in Slack

---

## Team Sharing

Build context locally → Sync to [SE-NTRAL](https://se-ntral.quick.shopify.io/sync.html) for team-wide knowledge sharing.

*Shoutout to @Stephen.Brook and @Ben Homer for SE-NTRAL!*
