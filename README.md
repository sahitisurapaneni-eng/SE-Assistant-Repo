# SE Assistant

AI-powered research assistant for Shopify SE work. Automates context gathering from Gmail, Slack, Drive, and Salesforce to help you research faster and prioritize smarter.

**Built for SEs. Syncs to [SE-NTRAL](https://se-ntral.quick.shopify.io/) for team sharing.**

**✨ New in v8.7.0:** One-command automated setup for all users. Handles installation, updates, and merchant migration automatically.

---

## 🚀 One-Command Setup

📋 **Copy-paste this into Cursor:**

```
Set up SE Assistant. Follow the instructions in the setup workflow: https://github.com/shopify-playground/se-assistant/blob/main/workflows/core/setup-workflow.md
```

That's it! The workflow will:
- ✅ Install/update SE Assistant files (git clone or git pull)
- ✅ Migrate merchant folders to latest structure (preserves all files)
- ✅ Auto-fetch your Salesforce UserId
- ✅ Auto-detect current quarter
- ✅ Walk you through quick Q&A
- ✅ Generate your `personal-config.md`
- ✅ Optionally install MCP aliases

**Getting Updates:**
Cursor auto-syncs updates from the team repo. Look for (↓) in bottom-left status bar → click "Sync Changes".

---

### Prerequisites

**MCPs required** - These connect the AI to Shopify's internal tools:
- Revenue MCP (Salesforce, account data)
- GWorkspace MCP (Gmail, Drive, Calendar)
- Slack MCP (team conversations)
- Vault MCP (internal knowledge)

**Setup guide:** [Shopify MCP Documentation](https://vault.shopify.io/ai/mcp_servers)

**Test MCPs:** `"Get my Salesforce UserId"` (should return your ID)

**Troubleshooting:** See `troubleshooting.mdc` or Vault MCP pages for setup and diagnostics

---

## Essential Commands

**Note:** Orchestrator routes requests automatically - no @ tag needed. For specialized agents, you can optionally use `@account-manager`, `@solutions-architect`, `@se-coach`, or `@editor-shoppy` to force specific routing (useful if Cursor's auto-routing picks the wrong agent).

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
- Test MCPs: `"Get my Salesforce UserId"` (orchestrator always loaded - no @ tag needed)

**Common Issues:**
- Returns other SEs' opps → Check `personal-config.md` has correct Salesforce UserId
- MCP not working → Cursor settings → Features → Model Context Protocol → Re-auth

**Version History:** [CHANGELOG.md](CHANGELOG.md)

**Questions?** Contact @william.bedard in Slack

---

## Team Sharing

Build context locally → Sync to [SE-NTRAL](https://se-ntral.quick.shopify.io/sync.html) for team-wide knowledge sharing.

*Shoutout to @Stephen.Brook and @Ben Homer for SE-NTRAL!*
