# SE Assistant

AI-powered research assistant for Shopify SE work. Automates context gathering from Gmail, Slack, Drive, and Salesforce to help you research faster and prioritize smarter.

**Built for SEs. Syncs to [SE-NTRAL](https://se-ntral.quick.shopify.io/) for team sharing.**

---

## 🚀 Quick Setup (5 minutes)

### Prerequisites

**MCPs required** - These connect the AI to Shopify's internal tools:
- Revenue MCP (Salesforce, account data)
- GWorkspace MCP (Gmail, Drive, Calendar)
- Slack MCP (team conversations)
- Vault MCP (internal knowledge)

**Setup guide:** [Shopify MCP Documentation](https://vault.shopify.io/ai/mcp_servers)

**Test MCPs:** `@se-assistant "Get my Salesforce UserId"` (should return your ID)

**Troubleshooting:** See `workflows/reference/mcp-troubleshooting.md` for common issues

---

### Setup Steps

1. **Clone repo:**
   ```bash
   cd ~/Documents
   git clone https://github.com/shopify-playground/se-assistant.git
   cd se-assistant
   ```

2. **Open in Cursor** (auto-loads agents)

3. **Create personal config:**
   ```bash
   @se-assistant "Set up SE Assistant for me"
   ```
   Creates `personal-config.md` with your Salesforce UserId and quarter dates (gitignored)

4. **Test with first merchant:**
   ```bash
   @se-assistant "New Opportunity: [Company Name]"
   ```

Done! 🎉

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

**4-agent architecture:**
- **Orchestrator** - Routes requests automatically (always loaded)
- **Account Manager** - Merchant folders, Salesforce, context sync
- **SE Coach** - Discovery frameworks, demo methodology, coaching
- **Solutions Architect** - Architecture design, platform research

**You don't need to know which agent handles what** - just ask naturally. Use `@account-manager`, `@se-coach`, or `@solutions-architect` to override routing.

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

Organized structure:
```
merchants/[Company Name]/
├── pre-sales/           # Briefing, discovery, technical assessment
├── post-sales/          # Launch plan
└── raw-files/           # Emails, Slack, meeting notes, docs
```

---

## Where to Get Help

**Technical Issues:**
- MCP troubleshooting: `workflows/reference/mcp-troubleshooting.md`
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
