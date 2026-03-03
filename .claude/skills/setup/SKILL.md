---
name: setup
description: SE Assistant onboarding and configuration. MCP setup, Salesforce identity auto-fetch, personal-config.md generation, validation. Triggered by "set up", "configure", "onboard", "validate my setup".
---

# Setup Skill

Execute IMMEDIATELY on trigger — no clarification questions.

**Required MCPs:** `gworkspace-mcp`, `revenue-mcp`

---

## Workflow (12 Steps)

| Step | Action | Details |
|------|--------|---------|
| 1 | Welcome | Explain what the SE Assistant does, estimated 15-20 min |
| 1.2 | IDE Settings | Verify optimal IDE configuration (see below) |
| 1.5 | MCP Setup | Backup `.mcp.json` (repo root), validate/repair all 13 MCPs against templates |
| 2 | Network Preflight | Verify Cloudflare WARP connected, test MCP connectivity |
| 3 | Salesforce ID | Auto-fetch via `revenue-mcp` `get_identity_tool`. Fallback: manual entry |
| 4 | Quarter Dates | Auto-calculate from today's date (Q1: Jan-Mar, Q2: Apr-Jun, Q3: Jul-Sep, Q4: Oct-Dec) |
| 4.5 | Email Style | Query 20-25 sent emails via Gmail, analyse tone/greeting/closing patterns |
| 5 | Preferences | Collect: Region (AMER/EMEA/APAC), Segment (enterprise/mid-market/smb/retail), AE/team names, timezone, Drive folder (conversational Q&A) |
| 5.5 | Calendar Rules | Default 9-5 rules or customise (work hours, lunch, prep blocks, thresholds) |
| 6 | Generate Config | Populate `personal-config.md` from template + collected data |
| 7 | MCP Aliases | Optional: install `mcp-refresh`, `mcp-full`, `mcp-status` to shell |
| 8 | Validate | Test Salesforce query, calendar, Drive access. Report pass/fail per MCP |
| 9 | Gumloop Setup | Optional: Copy flow templates, extract webhook credentials, test SF writes |
| 9.5 | SENTRAL | Confirm SENTRAL access (`se-ntral` MCP), confirm SE Coach agent availability |
| 10 | Complete | Summary + offer to create merchant folders from Salesforce query |

**Detailed procedures for each step:** See `.cursor/skills/setup/references/setup-workflow.md`

---

## Prerequisites

Verify before starting: Homebrew, uv/uvx, Node/npx, gcloud CLI, Quick CLI. Bootstrap script in `.cursor/skills/setup/references/setup-workflow.md`.

**Key auth steps:**
- `gcloud auth application-default login` (data-portal-mcp)
- gworkspace client secrets at `~/.gworkspace_mcp/gworkspace_mcp_client_secrets.json`
- `quick auth` (se-ntral MCP)

---

## Step 1.2: IDE Settings Check

**Claude Code users:**
- **Model:** Confirm using `claude-sonnet-4-6` or latest Claude model (check with `/model` command or status bar)
- **MCP config:** `.mcp.json` lives at the repo root — fill in your Vault key and Gumloop credentials
- **Permissions:** Auto-approve MCP tool calls to avoid repeated prompts (Settings → Permissions)

**Cursor users:**
- **Model:** `claude-4.6-opus-high` (or latest recommended high-capability model)
- **Mode:** MAX mode (expanded context and tool access)
- **Interface:** Agent mode (enables MCP tools and multi-step workflows)
- **Layout:** Editor layout (optimal for the SE workflow)
- **MCP config:** `~/.cursor/mcp.json` — validate via Cursor Settings (gear icon)

---

## Error Handling

| Symptom | Action |
|---------|--------|
| MCP not connected | Check `.mcp.json` (Claude Code) or `~/.cursor/mcp.json` (Cursor), reference troubleshooting skill |
| PII permission error | Claim `sdp-pii` CloudDo permit, wait 5 min, restart |
| GitHub Error 128 | Run `gh auth login` + `gh auth setup-git` |
| MCPs all red | Run prerequisites bootstrap, restart your IDE |
| Shell alias fails | Skip, provide manual instructions |

---

## Maintenance

**"Update my personal config":** Read existing → validate fields → test MCPs → update only missing/invalid → save.
**"Update the assistant":** Git pull → validate workspace → auto-fix → report.
**"Validate my setup":** Check IDE settings (model, MCP config) + test all MCPs + validate personal-config.md + report status.
