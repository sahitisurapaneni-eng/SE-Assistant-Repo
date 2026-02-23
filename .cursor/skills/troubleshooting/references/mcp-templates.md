# MCP Configuration Templates & Diagnostic Procedures

**Purpose:** Complete reference for all MCP JSON configurations and common diagnostic issues.

**Location:** `~/.cursor/mcp.json`

---

## MCP JSON Templates

### revenue-mcp

```json
{
  "mcpServers": {
    "revenue-mcp": {
      "command": "shopify-mcp-bridge",
      "args": ["revenue-mcp"],
      "env": {
        "MCP_TARGET_URL": "https://revenue-mcp.services.shopify.io",
        "MCP_MINERVA_CLIENT_ID": "your-client-id-here"
      }
    }
  }
}
```

**Required fields:** `command`, `args`, `env.MCP_TARGET_URL`, `env.MCP_MINERVA_CLIENT_ID`
**Prerequisites:** `shopify-mcp-bridge` installed, Minerva client ID configured
**Auth:** OAuth via Minerva (automatic browser flow)

---

### gworkspace-mcp

```json
{
  "mcpServers": {
    "gworkspace-mcp": {
      "command": "uvx",
      "args": ["gworkspace-mcp"],
      "env": {}
    }
  }
}
```

**Required fields:** `command`, `args`
**Prerequisites:** `uvx` installed (`brew install uv`), Google OAuth configured
**Auth:** OAuth via Google (requires client secrets - see Issue 8b)
**Note:** Client secrets must be configured separately (not in mcp.json)

---

### support-core

```json
{
  "mcpServers": {
    "support-core": {
      "command": "shopify-mcp-bridge",
      "args": ["support-core"],
      "env": {}
    }
  }
}
```

**Required fields:** `command`, `args`
**Prerequisites:** `shopify-mcp-bridge` installed
**Auth:** Automatic via bridge (no manual config)
**Note:** Prefer `stdio` over `streamable-http` for reliability

---

### vault-mcp

```json
{
  "mcpServers": {
    "vault-mcp": {
      "command": "npx",
      "args": ["-y", "@shopify/vault-mcp"],
      "env": {
        "VAULT_API_TOKEN": "your-vault-token-here"
      }
    }
  }
}
```

**Alternative (streamable-http):**
```json
{
  "mcpServers": {
    "vault-mcp": {
      "url": "https://vault-mcp.services.shopify.io",
      "headers": {
        "Authorization": "Bearer your-vault-token-here"
      }
    }
  }
}
```

**Required fields:** `command` + `args` OR `url` + `headers.Authorization`
**Prerequisites:** `npx` (Node.js) OR valid Vault API token
**Auth:** Bearer token from Vault profile → Settings → API Token
**Token location:** Vault profile → Settings → API Token

---

### dev-mcp

```json
{
  "mcpServers": {
    "dev-mcp": {
      "command": "npx",
      "args": ["-y", "@shopify/dev-mcp@latest"],
      "env": {}
    }
  }
}
```

**Alternative (internal):**
```json
{
  "mcpServers": {
    "dev-mcp": {
      "command": "/opt/dev/bin/devx",
      "args": ["mcp"],
      "env": {}
    }
  }
}
```

**Required fields:** `command`, `args`
**Prerequisites:** `npx` (Node.js) OR `/opt/dev/bin/devx` available
**Auth:** Automatic (no manual config)

---

### scout

```json
{
  "mcpServers": {
    "scout": {
      "command": "shopify-mcp-bridge",
      "args": ["scout"],
      "env": {}
    }
  }
}
```

**Required fields:** `command`, `args`
**Prerequisites:** `shopify-mcp-bridge` installed
**Auth:** Automatic via bridge

---

### data-portal-mcp

```json
{
  "mcpServers": {
    "data-portal-mcp": {
      "command": "uvx",
      "args": ["data-portal-mcp"],
      "env": {}
    }
  }
}
```

**Required fields:** `command`, `args`
**Prerequisites:** `uvx` installed, `gcloud auth application-default login` completed
**Auth:** Google Cloud Application Default Credentials (ADC)

---

### playground-slack-mcp

```json
{
  "mcpServers": {
    "playground-slack-mcp": {
      "command": "npx",
      "args": ["-y", "@shopify-internal/slack-mcp@latest"],
      "env": {
        "SLACK_TOKEN": "xoxc-your-token",
        "SLACK_COOKIE": "xoxd-your-cookie"
      }
    }
  }
}
```

**With internal registry:**
```json
{
  "mcpServers": {
    "playground-slack-mcp": {
      "command": "npx",
      "args": ["-y", "@shopify-internal/slack-mcp@latest", "--registry", "https://npm.shopify.io"],
      "env": {
        "SLACK_TOKEN": "xoxc-your-token",
        "SLACK_COOKIE": "xoxd-your-cookie"
      }
    }
  }
}
```

**Required fields:** `command`, `args`, `env.SLACK_TOKEN`, `env.SLACK_COOKIE`
**Prerequisites:** `npx` (Node.js), Slack credentials extracted from browser
**Auth:** Token + Cookie from browser DevTools (see Issue 8)
**Note:** Keep cookie URL-encoded (%2F, %2B, %3D)

---

### gumloop-mcp-tools

```json
{
  "mcpServers": {
    "gumloop-mcp-tools": {
      "command": "npx",
      "args": ["-y", "gumloop-mcp-tools"],
      "env": {
        "GUMLOOP_API_KEY": "your-api-key",
        "GUMLOOP_USER_ID": "your-user-id",
        "GUMLOOP_SAVED_ITEM_IDS": "id1,id2,id3",
        "GUMLOOP_USE_WEBHOOK_AUTH": "false"
      }
    }
  }
}
```

**Required fields:** `command`, `args`, `env.GUMLOOP_API_KEY`, `env.GUMLOOP_USER_ID`, `env.GUMLOOP_SAVED_ITEM_IDS`
**Prerequisites:** `npx` (Node.js), Gumloop account, API key, saved item IDs
**Auth:** API key + user ID (webhook auth optional)
**Note:** Set `GUMLOOP_USE_WEBHOOK_AUTH: "true"` for webhook-triggered flows

---

### se-ntral

```json
{
  "mcpServers": {
    "se-ntral": {
      "command": "quick",
      "args": ["mcp", "se-ntral"],
      "env": {}
    }
  }
}
```

**Required fields:** `command`, `args`
**Prerequisites:** `quick` CLI installed (`brew install shopify/tap/quick`)
**Auth:** Automatic (no manual config)

---

### fellow-mcp

```json
{
  "mcpServers": {
    "fellow-mcp": {
      "type": "streamable-http",
      "url": "https://fellow.app/mcp"
    }
  }
}
```

**Description:** Access meeting notes, action items, transcripts, calendar events and AI-generated summaries from Fellow

**Access Mode:** READ-ONLY (retrieves data from Fellow, does not create or modify Fellow content)

**Required fields:** `type`, `url`
**Prerequisites:** Fellow workspace access, admin approval for MCP connections
**Auth:** OAuth through Cursor (no manual token configuration needed)

**Available Tools (All Read-Only):**
- `get_action_items` - Retrieve action items from meetings
- `get_meeting_participants` - Get meeting participant details
- `get_meeting_summary` - Fetch AI-generated meeting summaries
- `get_meeting_transcript` - Access meeting transcripts
- `search_meetings` - Search across meetings

**Note:** Fellow MCP does NOT support write operations. All Fellow content is retrieved and saved to local SE-ASSISTANT files only.

**Setup Requirements:**
1. **Admin must enable first:** Fellow Workspace Settings → Security → "Allow users to create MCP connections"
2. **User setup:** Fellow User Settings → Apps and Integrations → Click Cursor tile
3. **Authorization:** Follow prompts in Cursor to authorize OAuth connection

**Permissions:** Only accesses data user already has permission to view in Fellow

**Common Issues:**
- **"Not authorized" errors:** Check admin has enabled MCP in workspace settings
- **OAuth failures:** Revoke and reconnect in Fellow User Settings → API & MCP Connections
- **No meeting data:** Verify user has access to meetings in Fellow workspace

**Management:**
- View connections: Fellow User Settings → API & MCP Connections
- Admin oversight: Fellow Workspace Settings → Security (view/delete all connections)

**Setup Guide:** https://www.fellow.app/help-center/mcp-server/

---

### observe-mcp

```json
{
  "mcpServers": {
    "observe-mcp": {
      "command": "shopify-mcp-bridge",
      "args": ["observe-mcp"],
      "env": {}
    }
  }
}
```

**Required fields:** `command`, `args`
**Prerequisites:** `shopify-mcp-bridge` installed
**Auth:** Automatic via bridge

---

### vault-set-search

```json
{
  "mcpServers": {
    "vault-set-search": {
      "command": "npx",
      "args": ["-y", "vault-set-mcp-ts", "--registry", "https://npm.shopify.io"],
      "env": {}
    }
  }
}
```

**Required fields:** `command`, `args` (with `--registry` flag)
**Prerequisites:** `npx` (Node.js), internal npm registry access
**Auth:** Automatic (no manual config)

---

## Diagnostic Issues & Solutions

### Issue 1: PII Permission Errors

**Symptoms:**
- `sdp-pii` permit errors in revenue-mcp
- "Permission denied" for PII fields
- Tool calls fail with permit-related errors

**Solution:**
1. Claim permit: Visit permit system → request `sdp-pii` permit
2. Wait 5 minutes for propagation
3. Kill MCP processes: `pkill -9 -f "shopify-mcp-bridge|uvx|node.*mcp"`
4. Restart Cursor
5. Retry tool call

**Why:** Google OAuth caches permissions. Full restart clears cache and picks up new permits.

**Time:** ~5 minutes

---

### Issue 2: Not Connected / Red Dot

**Symptoms:**
- Status indicator shows red dot
- Tool calls fail with "not connected" errors
- MCP processes not running

**Solution (Quick):**
1. Kill all MCP processes: `pkill -9 -f "shopify-mcp-bridge|uvx|node.*mcp|quick.*mcp"`
2. Quit Cursor completely (Cmd+Q)
3. Reopen Cursor
4. Wait 10-15 seconds for status indicator to turn green

**Why:** Stale processes or incomplete initialization. Clean restart resolves.

**Time:** ~30 seconds

**Solution (Deep Reset — if quick restart doesn't work):**

Run each step in a **fresh macOS Terminal window** (not inside Cursor):

1. Open a new Terminal window
2. Run `tec-up.sh`
3. Close terminal window when done
4. Open another new Terminal window
5. Run `dev rotate-cloudsmith-tokens`
6. Complete all browser authentication windows that open
7. Close terminal window when done
8. Restart Cursor

**Why:** Underlying authentication tokens used by `shopify-mcp-bridge` and `uvx` can expire or become stale. `tec-up.sh` refreshes the development environment, and `dev rotate-cloudsmith-tokens` rotates the package registry tokens that MCPs depend on for installation and updates. Fresh terminal windows ensure no stale environment variables interfere.

**Credit:** Brandon Anderson ([thread](https://shopify.slack.com/archives/C066807A7/p1771630417315649))

**Time:** ~3 minutes

---

### Issue 3: OAuth Failures

**Symptoms:**
- OAuth flow doesn't start
- Browser opens but authentication fails
- "Authorization required" errors persist

**Solution:**
1. Kill all MCP processes: `pkill -9 -f "shopify-mcp-bridge|uvx|node.*mcp"`
2. Quit Cursor completely
3. Clear browser cache for OAuth domain (optional)
4. Reopen Cursor
5. Trigger tool call that requires auth
6. Complete browser OAuth flow when prompted

**Why:** Incomplete OAuth flows leave processes in bad state. Full restart + fresh OAuth flow fixes.

**Time:** ~2 minutes

---

### Issue 4: Stale Cached Tokens

**Symptoms:**
- Tool calls succeed but return stale data
- "Token expired" errors
- OAuth flows complete but tools still fail

**Solution:**
1. Find lock files: `find ~/.cursor -name "*.lock" -o -name "*token*" -o -name "*cache*"`
2. Remove lock files: `rm ~/.cursor/**/*.lock` (be careful - verify paths first)
3. Kill MCP processes: `pkill -9 -f "shopify-mcp-bridge|uvx|node.*mcp"`
4. Restart Cursor

**Why:** Cached tokens prevent fresh authentication. Removing lock files forces re-auth.

**Time:** ~1 minute

---

### Issue 5: No Tools or Prompts Available

**Symptoms:**
- MCP status green but no tools appear
- Tool calls return "tool not found"
- Agent mode seems disabled

**Solution:**
1. Check Agent mode: Cursor Settings → Features → Enable Agent Mode
2. Verify network: Check WARP/VPN connection (see Issue 13)
3. Check mcp.json syntax: `cat ~/.cursor/mcp.json | python3 -m json.tool`
4. Restart Cursor

**Why:** Agent mode disabled, network issues, or config syntax errors prevent tool discovery.

**Time:** ~1 minute

---

### Issue 6: Gumloop 403 Errors

**Symptoms:**
- Gumloop tool calls return 403 Forbidden
- "Invalid credentials" errors
- Saved item IDs not recognized

**Solution:**
1. Verify API key: Check Gumloop Settings → API Keys
2. Verify user ID: Check Gumloop profile → User ID
3. Verify saved item IDs: Check Gumloop → Saved Items → Copy IDs
4. Check webhook auth flag: If using webhook flows, set `GUMLOOP_USE_WEBHOOK_AUTH: "true"`
5. Verify webhook body format matches Gumloop expectations

**Why:** Incorrect credentials, wrong saved item IDs, or webhook auth mismatch.

**Time:** ~2 minutes

---

### Issue 6a: Gumloop + Salesforce Auth

**Symptoms:**
- Gumloop tools work but Salesforce writes fail
- "Salesforce not connected" errors
- Gumloop can't access Salesforce workspace

**Solution:**
1. Open Gumloop → Settings → Credentials
2. Find "Salesforce workspace" section
3. Select workspace: `banff` (Shopify's Salesforce instance)
4. Complete OAuth flow if prompted
5. Test with simple Salesforce query

**Why:** Gumloop requires explicit Salesforce workspace connection. Default may not be set.

**Time:** ~3 minutes

---

### Issue 6b: Gumloop Workflow Configuration

**Symptoms:**
- Gumloop MCP works but Salesforce writes via workflow fail
- Webhook payloads rejected or not processed
- Flow ID not found or invalid
- Workflow nodes misconfigured

**What SE-ASSISTANT Controls:**
✅ MCP configuration in `~/.cursor/mcp.json` (API key, user ID, saved item IDs)
✅ Webhook payload format sent to Gumloop
✅ Flow ID references in personal-config.md

**What Gumloop Controls (External):**
❌ Workflow node configuration (Webhook Input, processors, Salesforce Write nodes)
❌ Workflow connections and data flow
❌ Salesforce connection credentials within Gumloop

**Troubleshooting Checklist:**

1. **Verify Flow ID in personal-config.md:**
   ```markdown
   ## Gumloop Configuration
   - Next Steps Flow ID: fl_abc123xyz
   - Case Notes Flow ID: fl_def456uvw
   ```

2. **Verify Flow ID in mcp.json matches saved items:**
   - Gumloop → Saved Items → Find your flow → Copy ID
   - Compare with `GUMLOOP_SAVED_ITEM_IDS` in mcp.json
   - Format: `fl_abc123xyz,fl_def456uvw` (comma-separated, no spaces)

3. **Verify Webhook Payload Structure:**
   Expected format for Salesforce writes:
   ```json
   {
     "records": [
       {
         "record_id": "0068c00000XyZaBAAV",
         "se_next_steps_value": "<p><strong>Next Steps:</strong></p><ul><li>Item 1</li><li>Item 2</li></ul>",
         "object_type": "Opportunity"
       }
     ]
   }
   ```
   **Key fields:** `record_id`, `se_next_steps_value`, `object_type`

4. **Verify Webhook Input Node in Gumloop Workflow:**
   - Open workflow in Gumloop → Check first node is "Webhook Input"
   - If missing or misconfigured: Delete node → Re-add "Webhook Input" → Reconnect workflow
   - Node must accept JSON payload (not form data)

5. **Common Node Configuration Issues:**
   - **Webhook Input missing:** Workflow won't receive MCP calls → Re-add node
   - **Wrong data format:** Node expects form data but receives JSON → Change to JSON mode
   - **Salesforce Write node disconnected:** No output despite successful webhook → Reconnect nodes
   - **Field mapping incorrect:** Updates wrong Salesforce field → Check field name mapping

6. **Test Workflow:**
   - Use Gumloop's built-in "Test" button with sample payload
   - Verify Salesforce record updates in Salesforce UI
   - Check Gumloop execution logs for errors

**External Resources:**
- **Jordan's Working Template:** (Link if available - team member with successful setup)
- **Gumloop Docs:** https://docs.gumloop.com/webhooks
- **SE-ASSISTANT Salesforce Write Protocol:** `.cursor/skills/salesforce-ops/references/salesforce-write.md`

**When to Escalate:**
- Workflow node configuration issues → Work directly in Gumloop UI (not SE-ASSISTANT problem)
- Webhook format mismatches → Check both SE-ASSISTANT payload AND Gumloop node expectations
- Flow ID not found → Verify flow exists in Gumloop and ID matches mcp.json

**Time:** ~10 minutes (workflow troubleshooting is iterative)

---

### Issue 7: Historical Field Content Lost

**Symptoms:**
- Salesforce field updates overwrite existing content
- Previous notes or data disappear
- Merge operations fail

**Solution:**
1. **ALWAYS fetch current content first:** Use `search_salesforce_tool` to get current field value
2. **Merge new content:** Append/prepend to existing content, don't replace
3. **Validate all entries preserved:** Check that old + new content both present
4. **Write merged content:** Use `update_salesforce_tool` with complete merged value

**Example:**
```python
# WRONG - overwrites existing content
update_field("SE_Next_Steps__c", "New note")

# CORRECT - preserves existing content
current = fetch_field("SE_Next_Steps__c")
merged = current + "\n\n" + "New note"
update_field("SE_Next_Steps__c", merged)
```

**Why:** Salesforce fields are overwritten, not appended. Always fetch → merge → write.

**Time:** N/A (prevention, not fix)

---

### Issue 8: Slack Cookie Encoding

**Symptoms:**
- Slack MCP connects but tool calls fail
- "Invalid cookie" errors
- Cookie contains special characters

**Solution:**
1. Extract cookie from browser DevTools (Network tab → Request Headers → Cookie)
2. **Keep URL-encoded:** Preserve `%2F`, `%2B`, `%3D` in cookie value
3. Paste directly into `mcp.json` (no decoding)
4. Restart Cursor

**Why:** Slack cookies are URL-encoded. Decoding breaks authentication.

**Time:** ~2 minutes

---

### Issue 8b: gworkspace Client Secrets Missing

**Symptoms:**
- gworkspace-mcp connects but OAuth fails
- "Client secrets not configured" errors
- Google OAuth flow doesn't start

**Solution:**
1. Check if client secrets exist: `ls ~/.config/gworkspace-mcp/` (or similar)
2. If missing, configure client secrets:
   - Google Cloud Console → APIs & Services → Credentials
   - Create OAuth 2.0 Client ID (Desktop app)
   - Download client_secret.json
   - Place in `~/.config/gworkspace-mcp/client_secret.json`
3. Restart Cursor and retry OAuth flow

**Why:** gworkspace-mcp requires client secrets file (not in mcp.json). Missing file prevents OAuth.

**Time:** ~5 minutes

---

### Issue 9: GitHub Error 128

**Symptoms:**
- GitHub MCP or git operations fail
- "fatal: could not read Username" errors
- SSH key authentication fails

**Solution:**
1. Authenticate GitHub CLI: `gh auth login`
2. Setup git credentials: `gh auth setup-git`
3. Verify SSO access: `gh auth status` → check org access
4. For SSO orgs: `gh auth refresh -h github.com -s admin:org`

**Why:** GitHub requires CLI auth + git credential helper. SSO orgs need additional scope.

**Time:** ~3 minutes

---

### Issue 10: command not found (npx/uvx)

**Symptoms:**
- "command not found: npx" errors
- "command not found: uvx" errors
- MCP servers fail to start

**Solution:**
1. **For npx:** Install Node.js: `brew install node` (macOS) or `apt install nodejs npm` (Linux)
2. **For uvx:** Install uv: `brew install uv` (macOS) or `pip install uv` (Linux)
3. Verify installation: `which npx`, `which uvx`
4. Restart Cursor

**Why:** Required package managers not installed. MCPs can't start without them.

**Time:** ~5 minutes

---

### Issue 11: ModuleNotFoundError (packaging)

**Symptoms:**
- uvx commands fail with "ModuleNotFoundError: No module named 'packaging'"
- Python package errors

**Solution:**
1. Reinstall uvx with dependencies: `uvx --reinstall gworkspace-mcp`
2. Or install packaging globally: `pip install packaging`
3. Retry MCP command

**Why:** uvx virtual environment missing dependencies. Reinstall fixes.

**Time:** ~1 minute

---

### Issue 12: Loading Tools Hangs

**Symptoms:**
- Cursor hangs on "Loading tools..."
- Status indicator stays gray/yellow
- No error messages

**Solution:**
1. Check WARP connection: `warp-cli status` (see Issue 13)
2. Check network: `ping google.com`
3. Check firewall/proxy settings
4. Kill MCP processes and restart Cursor
5. If persists, check Cursor logs: Help → Toggle Developer Tools → Console

**Why:** Network issues, WARP disconnected, or MCP processes stuck.

**Time:** ~2 minutes

---

### Issue 13: VPN Not Connected

**Symptoms:**
- MCPs fail to connect
- "Network error" or "Connection refused"
- Internal Shopify services unreachable

**Solution:**
1. **Check WARP status:** `warp-cli status`
2. **Connect WARP:** `warp-cli connect` (if disconnected)
3. **Verify mode:** Should show "Connected" and "Gateway mode: enabled"
4. **For Zero Trust:** Ensure Cloudflare Zero Trust client running
5. **Restart Cursor** after WARP connects

**Why:** Shopify internal services require WARP/VPN. Disconnected = no access.

**Time:** ~30 seconds

---

### Issue 14: shopify-mcp-bridge Install Fails

**Symptoms:**
- `uvx shopify-mcp-bridge` fails
- "Package not found" errors
- uvx index errors

**Solution:**
1. Update uv: `brew upgrade uv` or `pip install --upgrade uv`
2. Fix uv.toml index strategy:
   ```toml
   [index-strategy]
   default = "first-index"
   ```
3. Or use dev environment: `/opt/dev/bin/devx mcp` (if available)
4. Retry installation

**Why:** uv index strategy misconfigured or outdated. Update fixes package discovery.

**Time:** ~3 minutes

---

## Quick Reference Table

| Issue | Solution | Time |
|-------|----------|------|
| PII permission errors | Claim permit → wait 5min → kill → restart | 5 min |
| Not connected / Red dot | Kill processes → quit → reopen (or deep reset: tec-up.sh + dev rotate-cloudsmith-tokens) | 30s / 3min |
| OAuth failures | Kill → quit → clear cache → reopen → auth | 2 min |
| Stale cached tokens | Remove lock files → kill → restart | 1 min |
| No tools available | Check Agent mode → network → config → restart | 1 min |
| Gumloop 403 | Verify credentials → saved item IDs → webhook auth | 2 min |
| Gumloop + Salesforce | Gumloop Settings → Credentials → workspace: banff | 3 min |
| Historical content lost | Fetch → merge → validate → write (prevention) | N/A |
| Slack cookie encoding | Keep URL-encoded (%2F %2B %3D) | 2 min |
| gworkspace client secrets | Configure client_secret.json → restart | 5 min |
| GitHub Error 128 | `gh auth login` → `gh auth setup-git` → SSO refresh | 3 min |
| command not found (npx/uvx) | `brew install node/uv` → restart | 5 min |
| ModuleNotFoundError | `uvx --reinstall` or `pip install packaging` | 1 min |
| Loading tools hangs | Check WARP → network → kill → restart | 2 min |
| VPN not connected | `warp-cli connect` → verify Gateway mode | 30 sec |
| shopify-mcp-bridge install | Update uv → fix index-strategy → retry | 3 min |

---

## Shell Aliases

Add to `~/.zshrc` or `~/.bashrc`:

```bash
# MCP Reset
alias mcp-reset='pkill -9 -f "shopify-mcp-bridge|uvx|node.*mcp|quick.*mcp" && echo "✓ Killed MCP processes. Restart Cursor."'

# MCP Config Check
alias mcp-config='cat ~/.cursor/mcp.json | python3 -m json.tool > /dev/null && echo "✓ Valid JSON" || echo "✗ JSON syntax error"'

# MCP Status (requires Cursor UI, but useful for documentation)
alias mcp-status='echo "Check Cursor status indicator (green/yellow/red/gray)"'
```

---

## Escalation Channels

| MCP | Channel | Use Case |
|-----|---------|----------|
| All MCPs | `#model-context-protocol` | General MCP issues, bridge problems |
| revenue-mcp | `#help-revenue-funnel` | Salesforce, Salesloft, Copilot data access |
| scout | `#help-scout` | Scout MCP, merchant feedback queries |
| gworkspace-mcp | `#gworkspace-mcp` | Google Workspace, OAuth, client secrets |
| dev-mcp | `#dev-up` | Shopify.dev, GraphQL validation, component validation |
| IT/Infrastructure | `#help-it` | WARP, VPN, network, system access |

**Escalation format:**
```
[MCP] Issue: [brief description]
Status indicator: [color]
Error message: [exact error]
Steps attempted: [list]
mcp.json excerpt: [relevant section]
```

---

**Last Updated:** 2026-02-23
