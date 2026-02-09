---
name: setup
description: Shopify Field Assistant onboarding and configuration. MCP setup, role selection, Salesforce identity auto-fetch, personal-config.md generation, validation. Triggered by "set up", "configure", "onboard", "validate my setup".
---

# Setup Skill

Execute IMMEDIATELY on trigger — no clarification questions.

**Required MCPs:** `gworkspace-mcp`, `revenue-mcp`

---

## Workflow (11 Steps)

| Step | Action | Details |
|------|--------|---------|
| 1 | Welcome | Explain what the Field Assistant does, estimated 15-20 min |
| 1.5 | MCP Setup | Backup `~/.cursor/mcp.json`, validate/repair all 12 MCPs against templates |
| 2 | Network Preflight | Verify Cloudflare WARP connected, test MCP connectivity |
| 2.5 | **Role Selection** | **Ask: "What is your role? (SE = Solutions Engineering, PS = Professional Services)"** |
| 3 | Salesforce ID | Auto-fetch via `revenue-mcp` `get_identity_tool`. Fallback: manual entry |
| 4 | Quarter Dates | Auto-calculate from today's date (Q1: Jan-Mar, Q2: Apr-Jun, Q3: Jul-Sep, Q4: Oct-Dec) |
| 4.5 | Email Style | Query 20-25 sent emails via Gmail, analyse tone/greeting/closing patterns |
| 5 | Preferences | Collect: AE/team names, timezone, Drive folder (conversational Q&A) |
| 5.5 | Calendar Rules | Default 9-5 rules or customise (work hours, lunch, prep blocks, thresholds) |
| 6 | Generate Config | Populate `personal-config.md` from template + collected data (including role-specific fields) |
| 7 | MCP Aliases | Optional: install `mcp-refresh`, `mcp-full`, `mcp-status` to shell |
| 8 | Validate | Test Salesforce query, calendar, Drive access. Report pass/fail per MCP |
| 9 | Gumloop Setup | Optional: Copy flow templates, extract webhook credentials, test SF writes |
| 9.5 | **Role-Specific Init** | **SE: Confirm SE-NTRAL access. PS: Initialize `tasks/time-records.jsonl`, confirm engagement workflow** |
| 10 | Complete | Summary + offer to create merchant folders from Salesforce query |

**Detailed procedures for each step:** See `references/setup-workflow.md`

---

## Role Selection (Step 2.5)

**Critical step** — determines agent routing, skill availability, and Salesforce field mappings for the entire workspace.

Ask: "What is your role?"
- **SE** (Solutions Engineering): Pre-sales focus, technical demos, competitive positioning, deal support
- **PS** (Professional Services): Paid engagements, advisory, diagnostics, proposals, time tracking

Based on selection, configure `personal-config.md` with:

| Config Field | SE Value | PS Value |
|---|---|---|
| `role` | SE | PS |
| `salesforce_role_field` | Primary SE | Product Consultant |
| `next_steps_field` | SE Next Steps | PC Notes |

---

## Role-Specific Initialization (Step 9.5)

**For SE users:**
- Verify SE-NTRAL access (`se-ntral` MCP)
- Confirm SE Coach agent availability
- Skip time tracking setup

**For PS users:**
- Create `tasks/time-records.jsonl` (empty, ready for time tracking)
- Explain calendar labeling convention: `[Client Name] | [Task Description]`
- Confirm PS Consultant agent availability
- Explain proposal-drafting and time-tracking skills

---

## Prerequisites

Verify before starting: Homebrew, uv/uvx, Node/npx, gcloud CLI, Quick CLI. Bootstrap script in `references/setup-workflow.md`.

**Key auth steps:**
- `gcloud auth application-default login` (data-portal-mcp)
- gworkspace client secrets at `~/.gworkspace_mcp/gworkspace_mcp_client_secrets.json`
- `quick auth` (se-ntral MCP)

---

## Error Handling

| Symptom | Action |
|---------|--------|
| MCP not connected | Check `~/.cursor/mcp.json`, reference troubleshooting skill |
| PII permission error | Claim `sdp-pii` CloudDo permit, wait 5 min, restart |
| GitHub Error 128 | Run `gh auth login` + `gh auth setup-git` |
| MCPs all red | Run prerequisites bootstrap, restart Cursor |
| Shell alias fails | Skip, provide manual instructions |

---

## Maintenance

**"Update my personal config":** Read existing → validate fields → test MCPs → update only missing/invalid → save.
**"Update the assistant":** Git pull → validate workspace → auto-fix → report.
