---
name: troubleshooting
description: Diagnose and resolve MCP connection issues, authentication failures, and configuration errors. Auto-invoked on MCP errors, "not connected", "unauthorized", "red dot" indicators.
---

# Troubleshooting Skill

---

## Back to Basics (ALWAYS Try First)

```bash
pkill -9 -f "shopify-mcp-bridge|uvx|node.*mcp|quick.*mcp"
# Quit your IDE (Cmd+Q) → Reopen → Authenticate when prompted
```

**Resolves 70%+ of issues.** Check status indicator — should turn green within 15 seconds.

---

## Deep Reset (When Back to Basics Fails)

If MCPs are still red after the basic restart, run this full token rotation sequence. Each step must run in a **fresh macOS Terminal window** (not the integrated IDE terminal):

```bash
# Step 1 — In a new Terminal window:
tec-up.sh
# Close terminal when done

# Step 2 — In another new Terminal window:
dev rotate-cloudsmith-tokens
# Complete all browser auth windows that open, then close terminal
```

Then restart your IDE. This rotates all underlying authentication tokens that `shopify-mcp-bridge` and `uvx` depend on.

**Credit:** Brandon Anderson ([#model-context-protocol](https://shopify.slack.com/archives/C066807A7/p1771630417315649))

---

## Triage (After Deep Reset)

| Frequency | Category | Quick check |
|-----------|----------|-------------|
| 60% | pkgs.shopify.io auth | `curl -s -I https://pkgs.shopify.io/basic/data/python/simple/ \| head -1` |
| 15% | Missing deps | `node --version`, `python3.11 --version` |
| 12% | npm.shopify.io auth | `npm whoami --registry=https://npm.shopify.io/node/` |
| 10% | Santa blocking | uvx exits with code 137 |

**Advanced diagnostics:** See `.cursor/skills/troubleshooting/references/mcp-doctor.md`

---

## Anti-Rabbit-Hole Rules

**DO NOT:** Create repos, install global packages, modify system files, build custom MCP servers, or bypass auth.
**DO:** Start simple, compare against templates in `.cursor/skills/troubleshooting/references/mcp-templates.md`, ask before changing config, validate one level at a time.

---

## Validation Hierarchy (stop at first failure)

**Level 1 — JSON Syntax:** `cat .mcp.json | python3 -m json.tool` (Claude Code) or `cat ~/.cursor/mcp.json | python3 -m json.tool` (Cursor). Auto-fix if broken.
**Level 2 — Required Fields:** Compare each MCP against templates in `.cursor/skills/troubleshooting/references/mcp-templates.md`. Auto-fix if missing.
**Level 3 — Authentication:** Test with simple tool call. Show issue, guide user through auth. DO NOT auto-fix.
**Level 4 — Prerequisites:** Check node, uvx, gcloud, WARP. Show missing + install instructions. DO NOT auto-fix.

---

## Status Indicators

| Color | Meaning | Action |
|-------|---------|--------|
| 🟢 Green | Connected | None |
| 🟡 Yellow | Partial | Check specific MCP in templates |
| 🔴 Red | Failed | Back to Basics first |
| ⚪ Gray | Not initialized | Enable Agent mode (Cursor) or check MCP config (Claude Code), restart |

---

## Escalation

| MCP | Channel |
|-----|---------|
| All | `#model-context-protocol` |
| revenue-mcp | `#help-revenue-funnel` |
| scout | `#help-scout` |
| gworkspace | `#gworkspace-mcp` |
| dev-mcp | `#dev-up` |
| Network/VPN | `#help-it` |

---

**Templates and diagnostics:** See `.cursor/skills/troubleshooting/references/mcp-templates.md`
