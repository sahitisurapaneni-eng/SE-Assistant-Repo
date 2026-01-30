# SE Assistant

It's a cult. A movement. A following of devoted believers who have seen the light and refuse to go back to the dark ages of manual research and context gathering.

Just joking...

The SE Assistant is a Cursor-based AI assistant specifically designed for Solutions Engineers. It's been described as "the best f* resource I've ever had for my work" – and for good reason.

Built to understand the unique challenges of SE work, it helps you research merchants, prepare for calls, analyze technical requirements, and craft solutions faster than ever before. Think of it as your tireless research partner who never sleeps and always has the answers ready.

SE Assistant features a multi-agent architecture with specialized AI agents working together seamlessly. The Orchestrator automatically routes your requests to specialized agents – Account Manager handles merchant context, Solutions Architect designs technical solutions, SE Coach provides discovery guidance, and Editor Shoppy crafts perfect messaging. Just ask naturally, no @ tags needed!

**Built for SEs. Syncs to [SE-NTRAL](https://se-ntral.quick.shopify.io/) ⚡️ for team sharing.**

---

## 🚀 Setup Instructions

1. Claim a clouddo permit (required for the revenue-mcp): [Clouddo Permit](https://clouddo.shopify.io/permits?claim=sdp-pii)
   - If you’ve already claimed the permit and it hasn’t been released yet, you don’t need to re-claim it — just wait for it to become active.
   - Once you click the link, you're done. The UI doesn't give you feedback, but if you scroll down, you'll see the required sdp-pii permit has been claimed.
2. Request access to Github - Shopify Playground via Okta: [Okta](https://shopify.okta.com/app/UserHome)
3. Install Cursor on Desktop via Okta: [Okta](https://shopify.okta.com/app/UserHome)
   - You will need to navigate to the Cursor homepage to get the download link. Alternatively you can access via [Kepler](https://kepler.shopifycloud.com/services/cursor).
4. In Cursor, login, open a new window, then open a Project, create a new folder, call it "SE Assistant". You can place it wherever you like, this is where your SE Assistant files will save.
5. In Cursor, open a new chat window, Be sure the view is set to Editor, chat mode is set to Agent, turn off 'Auto', toggle and MAX mode and choose claude-opus-4.5-high.
6. Now the fun bit: **Open your workspace folder in Cursor, then copy-paste this to begin the automated setup flow.** Follow the prompts and instructions as required.
```
Set up SE Assistant using GitHub CLI: gh api repos/shopify-playground/se-assistant/contents/workflows/core/setup-workflow.md --jq '.content' | base64 -d
```
7. Join us on Slack: [#se-assistant](https://shopify.enterprise.slack.com/archives/C09A6RQ218X)
8. Sync to [SE-NTRAL](https://se-ntral.quick.shopify.io/index.html)

**That's it!** Works for:
- ✅ Brand new installations (clones files into your current workspace)
- ✅ v7 and below upgrades (migrates your merchant folders)
- ✅ v8+ updates (pulls latest changes)

**The setup workflow will:**
- ✅ Install/update SE Assistant files (git clone or git pull)
- ✅ Migrate merchant folders to latest structure (preserves all files)
- ✅ Auto-fetch your Salesforce UserId
- ✅ Auto-detect current quarter
- ✅ Walk you through quick Q&A
- ✅ Generate your `personal-config.md`
- ✅ Optionally install MCP aliases

---

## Google Workspace (gworkspace-mcp) client secrets

`gworkspace-mcp` requires a one-time client secrets JSON file at:
- `~/.gworkspace_mcp/gworkspace_mcp_client_secrets.json`

**Download link + official instructions:**
- [gworkspace-mcp setup guide](https://vault.shopify.io/ai/mcp_servers/7-gworkspace-mcp)

**After downloading, move the file into place (Terminal):**
```bash
mkdir -p ~/.gworkspace_mcp
# Replace the filename below with the one you downloaded
mv ~/Downloads/gworkspace_mcp_client_secrets.json ~/.gworkspace_mcp/gworkspace_mcp_client_secrets.json
```

---

## Data Platform (data-portal-mcp) prerequisites (gcloud)

`data-portal-mcp` requires Google Cloud authentication via `gcloud`.

**Install Google Cloud SDK (macOS):**
```bash
brew install --cask google-cloud-sdk
```

**Authenticate (required):**
```bash
gcloud auth application-default login
```

**Getting Updates:**
Your workspace tracks the team repo automatically. When updates are available:
- Look for **(↓)** indicator in Cursor's bottom-left status bar
- Click it to pull the latest version
- Or say: `"Set up SE Assistant"` to check for updates anytime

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
- Drive documents (PDFs auto-converted to markdown for Cursor Chat analysis)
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

**Questions?** [#se-assistant](https://shopify.enterprise.slack.com/archives/C09A6RQ218X)

**Built by SEs** [William Bedard](https://shopify.enterprise.slack.com/archives/D05QHHQRV34), [Stephen Brook](https://shopify.enterprise.slack.com/archives/D03P0FG3NGJ) and [Ben Homer](https://shopify.enterprise.slack.com/archives/D03NGJUMM19) **for SEs.**

---



