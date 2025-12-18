# SE Assistant

AI-powered research assistant for Shopify SE work. Automates context gathering from Gmail, Slack, Drive, and Salesforce to help you research faster and prioritize smarter.

**Built for SEs. Syncs to [SE-NTRAL](https://se-ntral.quick.shopify.io/) for team sharing.**

**✨ New in v8.17.1:** Setup now (1) normalizes legacy v7 merchant folder layouts (e.g., `pre-sales/`, `post-sales/`, `.cursor/merchants/`) into `merchants/`, and (2) proactively installs/repairs required MCPs so setup can auto-fetch IDs instead of falling back to manual steps.

---

## 🚀 Setup Instructions

📋 **Open your workspace folder in Cursor, then copy-paste this:**

```
Set up SE Assistant using GitHub CLI: gh api repos/shopify-playground/se-assistant/contents/workflows/core/setup-workflow.md --jq '.content' | base64 -d
```

**That's it!** Works for:
- ✅ Brand new installations (clones files into your current workspace)
- ✅ v7 and below upgrades (migrates your merchant folders)
- ✅ v8+ updates (pulls latest changes)

**Requires GitHub CLI:**
- Install: `brew install gh` (macOS) or [platform equivalent](https://cli.github.com/)
- Authenticate: `gh auth login` (if not already done)
- Repository access: Must have access to `shopify-playground/se-assistant`
- **Note**: If you see TLS/certificate errors, simply retry the command - it usually succeeds on second attempt

**The setup workflow will:**
- ✅ Install/update SE Assistant files (git clone or git pull)
- ✅ Migrate merchant folders to latest structure (preserves all files)
- ✅ Auto-fetch your Salesforce UserId
- ✅ Auto-detect current quarter
- ✅ Walk you through quick Q&A
- ✅ Generate your `personal-config.md`
- ✅ Optionally install MCP aliases

**Getting Updates:**
Your workspace tracks the team repo automatically. When updates are available:
- Look for **(↓)** indicator in Cursor's bottom-left status bar
- Click it to pull the latest version
- Or say: `"Set up SE Assistant"` to check for updates anytime

---

### Prerequisites

**GitHub CLI required for setup:**
- Install: `brew install gh` (macOS), `winget install --id GitHub.cli` (Windows), or [other platforms](https://cli.github.com/)
- Authenticate: `gh auth login` (uses your Shopify GitHub account)
- Verify access: `gh repo view shopify-playground/se-assistant` (should show repo details)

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

**Note:** Orchestrator routes requests automatically - no @ tag needed. For specialized agents, you can optionally use `@account-manager`, `@solutions-architect`, `@se-coach`, `@competebot`, or `@editor-shoppy` to force specific routing (useful if Cursor's auto-routing picks the wrong agent).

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

**Multi-agent architecture** - SE Assistant uses specialized agents that work together:

| Agent | What It Does | When It's Used |
|-------|-------------|----------------|
| **Orchestrator** | Routes requests to specialized agents, holds core rules, orchestrates cross-agent workflows (daily briefings, priority dashboards) | Always loaded - coordinates everything. |
| **Account Manager** | Manages merchant account context, updates account data from all sources & tools (Gmail, Slack, Drive, Salesforce), creates/syncs merchant folders, executes Salesforce writes | "New opportunity", "sync merchant X", "update merchant X from all sources", "update SE Next Steps in Salesforce" |
| **Solutions Architect** | Researches Shopify capabilities, creates technical assessments, designs technical diagrams, recommends apps and integration patterns | "Design architecture", "does Shopify support X?", "create technical assessment" |
| **SE Coach** | Coaches discovery execution (Challenger), evaluates calls and demos (Demo2Win), provides SE craft guidance | "Give me feedback on this call", "coach me on discovery", "how should I approach this deal?" |
| **Competebot** | Competitive intelligence, positioning, and objection handling when other platforms are in play | Competitor mentioned, migration opportunity, competitive evaluation, "how do I position against [competitor]?" |
| **Editor Shoppy** | Drafts and edits content, ensures Shopify values alignment (merchant-obsessed, impactful), manages tone of voice | "Draft email", "edit this proposal", "review this response for values alignment" |
| **Troubleshooting** | Diagnoses MCP connection issues, validates and repairs ~/.cursor/mcp.json, provides auth troubleshooting for all MCPs | Auto-loads on MCP errors, or call explicitly with troubleshooting requests |
| **Setup Handler** | (one-time setup) Guides interactive onboarding, auto-fetches user data, creates personal-config.md, installs MCP troubleshooting aliases | "Set up SE Assistant" |

**Just ask naturally** - Orchestrator routes to the right agent automatically. You don't need to @ tag agents unless you want to be specific (then use `@account-manager`, `@se-coach`, `@solutions-architect`, `@competebot`, or `@editor-shoppy` to force specific routing).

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
├── discovery-assessment.md       # Challenger framework, discovery questions, requirements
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

**Questions?** #se-assistant

---

## Team Sharing

Build context locally → Sync to [SE-NTRAL](https://se-ntral.quick.shopify.io/sync.html) for team-wide knowledge sharing.


