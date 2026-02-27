# MCP Doctor — Advanced Diagnostics

**When to use:** Back to Basics and Deep Reset failed. Use triage table in SKILL.md to identify category, then jump to the relevant section below.

**Philosophy:** Execute fixes directly. Be the mechanic who fixes the car. Backup configs before every change.

---

## Diagnostic Checklist

Run in order (stops at first failure):

```bash
# 1. pkgs.shopify.io auth (60% of issues)
curl -s -I "https://pkgs.shopify.io/basic/data/python/simple/" 2>&1 | head -1 | grep -q "200\|301" && echo "✅ Reachable" || echo "❌ AUTH ISSUE"

# 2. Dependencies (15% of issues)
node --version >/dev/null 2>&1 && echo "✅ Node $(node --version)" || echo "❌ Node.js missing"
python3.11 --version >/dev/null 2>&1 && echo "✅ $(python3.11 --version 2>&1)" || echo "❌ Python 3.11 missing"
python3 -c "import packaging" 2>/dev/null && echo "✅ packaging module" || echo "❌ packaging missing"

# 3. npm.shopify.io auth (12% of issues)
npm whoami --registry=https://npm.shopify.io/node/ 2>&1 | head -1 | grep -q "401\|need" && echo "❌ AUTH REQUIRED" || echo "✅ npm auth OK"

# 4. Santa blocking (10% of issues)
uvx --version >/dev/null 2>&1 && echo "✅ uvx available (if exit 137: Santa blocking)" || echo "❌ uvx not found"

# 5. backend-dev daemon
launchctl blame gui/$(id -u)/dev.up.backend-dev 2>&1 | head -1 | grep -q "non-ipc demand" && echo "✅ Daemon OK" || echo "❌ Daemon stuck — run: launchctl kickstart -kp gui/$(id -u)/dev.up.backend-dev"

# 6. Dev environment
ls dev.yml 2>/dev/null && echo "✅ In dev project" || echo "⚠️ Not in dev project — auth issues likely"

# 7. JSON config
jq '.' ~/.cursor/mcp.json >/dev/null 2>&1 && echo "✅ Valid JSON" || echo "❌ INVALID JSON"
```

---

## pkgs.shopify.io Authentication Failures (Python MCPs)

**Affected:** data-portal-mcp, gworkspace-mcp
**Symptoms:** HTTP 401 or 400 from pkgs.shopify.io

**NEVER manually configure pkgs.shopify.io credentials** — the `dev` daemon manages this automatically.

**Standard fix (401):**
```bash
launchctl bootout gui/$(id -u)/dev.up.backend-dev && dev setup
sleep 15
uvx --from data-portal-mcp data-portal-mcp --help  # verify
```

**If HTTP 400 persists** (corrupted token — self-service can't fix):
- Escalate to `#help-it` with: "HTTP 400 Bad Request from pkgs.shopify.io, standard fixes ineffective"

---

## macOS Upgrade — backend-dev Daemon Failure

**Symptom:** After macOS upgrade (especially Tahoe 26.x), `dev up` fails with `LaunchAgent failed to start: dev.up.backend-dev`. Causes cascading HTTP 400 from pkgs.shopify.io.

**Why `kickstart` works when `load/unload` doesn't:** macOS upgrades leave LaunchAgents in stuck states. `kickstart -kp` forces immediate start regardless of state. `dev update` makes it *worse* (tries unload/load internally).

```bash
# 1. Force restart daemon
launchctl kickstart -kp gui/$(id -u)/dev.up.backend-dev
sleep 10
launchctl blame gui/$(id -u)/dev.up.backend-dev
# Should show: "non-ipc demand"

# 2. Accept Xcode terms (required after Tahoe — upgrades Xcode CLI silently)
sudo xcodebuild -license accept

# 3. Install Node.js (use project-required major/LTS; default to latest LTS if unsure)
nvm install --lts

# 4. Retry
dev up
```

**Diagnostic:**
```bash
launchctl list | grep backend-dev  # No PID or exit != 0 = stuck
tail -50 ~/.local/logs/dev/daemon/daemon.log  # Check root cause
```

---

## npm.shopify.io Authentication Failures (Node.js MCPs)

**Affected:** playground-slack-mcp, shopify-dev-mcp
**Cause:** Classic npm tokens revoked November 2025. OIDC migration required.

**Diagnosis:**
```bash
npm whoami --registry=https://npm.shopify.io/node/
# "401 Unauthorized" or "need auth" = classic token, needs OIDC
# Shows username = working
```

**Fix:**
```bash
# 1. Archive old .npmrc (don't delete — recovery path)
[ -f ~/.npmrc ] && mv ~/.npmrc ~/.npmrc.backup.$(date +%Y%m%d_%H%M%S)

# 2. Configure registries
npm config set @shopify:registry https://npm.shopify.io/node/
npm config set @shopify-internal:registry https://npm.shopify.io/node/
npm config set @shopify-playground:registry https://npm.shopify.io/node/
npm config delete //npm.shopify.io/node/:_authToken 2>/dev/null || true

# 3. Test from dev project directory (MUST be in dev context)
cd ~/src/github.com/Shopify/world
npm whoami --registry=https://npm.shopify.io/node/
```

**If still failing:** Request Trusted Publisher configuration via `#help-eng-infrastructure`. OIDC setup requires npmjs.com admin access — can't self-service.

**Common post-Nov 2025 errors:**
- `npm ERR! 401 Unauthorized` → missing `id-token: write` in workflow
- `npm ERR! You need to authorize` → Trusted Publisher misconfigured
- `npm ERR! npm version too old` → need Node 20+ and npm 11.5.1+

---

## @shopify-internal Package Hangs (npm.shopify.io)

**Symptom:** `devx mcp add ... -- npx -y @shopify-internal/...` hangs with no error
**Cause:** Running outside dev directory = npx can't authenticate

```bash
# Fix: run from dev directory
cd ~/src/github.com/Shopify/world
devx mcp add playground-slack-mcp -- npx -y @shopify-internal/slack-mcp@latest
```

---

## Santa Blocking — Exit Code 137

**Symptom:** Python processes terminated with exit code 137
**Cause:** Shopify's Santa security blocks uvx virtual environments

```bash
# Backup first
cp ~/.cursor/mcp.json ~/.cursor/mcp.json.backup

# Switch to system Python
jq '.mcpServers."SERVER-NAME".command = "/opt/homebrew/bin/python3"' ~/.cursor/mcp.json > ~/.cursor/mcp_new.json
jq '.' ~/.cursor/mcp_new.json >/dev/null 2>&1 && mv ~/.cursor/mcp_new.json ~/.cursor/mcp.json || (rm ~/.cursor/mcp_new.json; echo "❌ JSON error")

# For UV-based MCPs: add system Python flag
jq '.mcpServers."SERVER-NAME".env.UV_SYSTEM_PYTHON = "1"' ~/.cursor/mcp.json > ~/.cursor/mcp_new.json
jq '.' ~/.cursor/mcp_new.json >/dev/null 2>&1 && mv ~/.cursor/mcp_new.json ~/.cursor/mcp.json || (rm ~/.cursor/mcp_new.json; cp ~/.cursor/mcp.json.backup ~/.cursor/mcp.json)
```

**Alternative:** Local clone pattern (bypasses uvx entirely):
```bash
cd ~/Documents
git clone https://github.com/Shopify/[mcp-name].git
cd [mcp-name]
python3.11 -m venv .venv && source .venv/bin/activate && pip install -e .
# Update mcp.json to use .venv/bin/python directly
```

---

## Works in Terminal, Fails in Cursor

**Cause:** Cursor launched from Spotlight/Dock doesn't inherit shadowenv/dev environment variables.

```bash
# Fix 1 (best): Launch Cursor from terminal
cd ~/src/github.com/Shopify/world
cursor .

# Fix 2: Switch to dev mcp commands in mcp.json
# Replace: "command": "/opt/homebrew/bin/uvx"
# With:    "command": "/opt/dev/bin/dev", "args": ["mcp", "mcp-name"]
```

---

## Red Dot: MCP Server Exits Immediately

**Symptom:** Cursor logs show `Client closed` / `Connection closed` within 1 second of start

**Step 1: Check if wrapper's target file exists**
```bash
# Find actual entry point
find ~/Documents/[mcp-name] -name "cli.js" -o -name "cli.mjs" -o -name "index.js" | grep -E "dist|build"
# If different from wrapper path: update wrapper
```

**Step 2: Check build state**
```bash
cd ~/Documents/[mcp-name]
npm run build 2>&1 | grep -i error
# Fix TypeScript errors, then rebuild
git pull origin main && npm install && npm run build
```

Common build errors: TS2305 (missing exports), TS2307 (missing modules), TS2322 (type mismatch)

---

## npm Cache Corruption (ENOTEMPTY)

**Symptom:** `npm error ENOTEMPTY: directory not empty` when starting npx-based MCPs

```bash
# Option 1: Archive npx cache only
mv ~/.npm/_npx ~/.npm/_npx.backup.$(date +%Y%m%d_%H%M%S)

# If errors continue on different modules (deeper corruption):
# Option 2: Archive entire npm cache
mv ~/.npm ~/.npm.backup.$(date +%Y%m%d_%H%M%S)
# npm auto-recreates on next use
```

---

## shopify-mcp-bridge "No Executables" Error

**Symptom:** `Package shopify-mcp-bridge does not provide any executables` (v0.1.5 known broken)
**Affected:** revenue-mcp, support-core-mcp

```bash
# Replace broken uvx config with dev mcp:
# "command": "/opt/homebrew/bin/uvx", "args": ["shopify-mcp-bridge"]
# →
# "command": "/opt/dev/bin/dev", "args": ["mcp", "revenue-mcp"]
# + "env": { "MCP_TARGET_URL": "...", "MCP_MINERVA_CLIENT_ID": "..." }

dev mcp revenue-mcp --help  # verify
```

---

## GWorkspace MCP — Full Troubleshooting

**ALWAYS use @shopify.com Google account. Never personal Gmail.**

**Symptom A: `No module named 'packaging'`**
```bash
# Add to mcp.json args: ["--with", "packaging", "gworkspace-mcp"]
# Or install globally: /opt/homebrew/bin/python3 -m pip install --user packaging
```

**Symptom B: Red dot / "No server info found"**
```bash
# 1. Verify client secrets exist
ls -la ~/.gworkspace_mcp/gworkspace_mcp_client_secrets.json
# If missing: download from vault.shopify.io/ai/mcp_servers/ → gworkspace-mcp

# 2. Create credential directories
mkdir -p ~/Library/Preferences/gworkspace-mcp
mkdir -p ~/Library/Application\ Support/gworkspace-mcp
mkdir -p ~/Library/Caches/gworkspace-mcp

# 3. Restart Cursor (Cmd+Q → Reopen)
```

**Symptom C: Empty results, browser OAuth never opens**
```bash
# Archive saved OAuth token to force re-auth
OAUTH_TOKEN=~/.gworkspace_mcp/oauth_token.dat
[ -f "$OAUTH_TOKEN" ] && mv "$OAUTH_TOKEN" "${OAUTH_TOKEN}.backup.$(date +%Y%m%d_%H%M%S)"

# If no token exists and browser still won't open: run manually in terminal first
uvx --with packaging gworkspace-mcp
# Completes OAuth in browser → saves token → restart Cursor to use saved token
```

**Symptom D: Repeated OAuth windows (auth loop)**
```bash
# Credential dirs don't exist — token saves nowhere, re-auth on every call
mkdir -p ~/Library/Preferences/gworkspace-mcp ~/Library/Application\ Support/gworkspace-mcp ~/Library/Caches/gworkspace-mcp
mkdir -p ~/Library/Preferences/dev-mcp ~/Library/Application\ Support/dev-mcp ~/Library/Caches/dev-mcp
mkdir -p ~/Library/Preferences/data-portal-mcp ~/Library/Application\ Support/data-portal-mcp ~/Library/Caches/data-portal-mcp
```

**Symptom E: 401 from pkgs.shopify.io**
Not a gworkspace problem — follow pkgs.shopify.io section above.

**Common AI misdiagnosis to ignore:**
- `~/.cursor/client_secret.json` — wrong path
- Personal Gmail suggestion — never do this
- `brew install uv` — doesn't fix auth
- "Create your own OAuth app in Google Cloud Console" — not needed

---

## ModuleNotFoundError: packaging

```bash
# Add --with packaging to mcp.json args
jq '.mcpServers."SERVER-NAME".args = ["--with", "packaging", "server-name"]' ~/.cursor/mcp.json > ~/.cursor/mcp_new.json
jq '.' ~/.cursor/mcp_new.json >/dev/null 2>&1 && mv ~/.cursor/mcp_new.json ~/.cursor/mcp.json || rm ~/.cursor/mcp_new.json
```

---

## Nix Installation Failures

**Symptom:** `failed to install nix` during `dev up` / `dev setup`
**⚠️ Determinate Nix (`dtr.mn/determinate-nix`) is NOT approved in Kepler (Shopify's software platform)**

```bash
# FIRST: ensure you're in a dev project
cd ~/src/github.com/Shopify/[project-name]

# Archive conflicting Nix config (don't delete)
[ -f /etc/nix/nix.conf ] && sudo mv /etc/nix/nix.conf "/etc/nix/nix.conf.backup.$(date +%Y%m%d_%H%M%S)" 2>/dev/null
[ -f /Library/LaunchDaemons/org.nixos.darwin-store.plist ] && sudo mv /Library/LaunchDaemons/org.nixos.darwin-store.plist "/Library/LaunchDaemons/org.nixos.darwin-store.plist.backup.$(date +%Y%m%d_%H%M%S)" 2>/dev/null
sudo sed -i.backup '/\/nix/d' /etc/fstab 2>/dev/null || true

# Restart Mac, then retry dev up
```

Escalation: `#help-it` for complete laptop reset when cleanup fails.

---

## Post-Laptop Wipe Setup (9 Steps)

**Run in order — skipping steps causes cascading failures.**

**Step 0: Xcode CLI (MUST be first)**
```bash
xcode-select --install  # Click Install in popup, then restart Mac
# After restart: xcode-select -p → /Library/Developer/CommandLineTools
# If shows Xcode.app: sudo xcode-select -s /Library/Developer/CommandLineTools
```

**Step 1: Clone World repo (exact location required)**
```bash
mkdir -p ~/world && cd ~/world
git clone git@github.com:Shopify/world.git git
# ~/world/git is where tec/windex tooling looks; ~/src/github.com/Shopify/world is the standard dev workspace — both are valid
```

**Step 2: Run tec-up.sh**
```bash
~/world/git/system/windex/assets/tec-up.sh
# OR: curl -sSfL -o /tmp/tec-up.sh https://windex.shopify-playground.workers.dev/tec-up.sh && chmod +x /tmp/tec-up.sh && /tmp/tec-up.sh
# Installs: Nix, tec, dev, shadowenv (NOT Node.js, Python 3.11, gcloud)
# After: close terminal, open new one
```

**Step 3: Install Node.js** (required for shopify-dev-mcp, slack-mcp, puppeteer-browser)
```bash
nix-env -iA nixpkgs.nodejs_25  # or: brew install node
node --version  # verify
```

**Step 4: Install Google Cloud SDK** (required for data-portal-mcp, vault-set-search)
```bash
nix-env -iA nixpkgs.google-cloud-sdk  # or: brew install --cask google-cloud-sdk
```

**Step 5: Authenticate services**
```bash
gh auth login
gcloud auth application-default login

# Archive old .npmrc, then configure registries
[ -f ~/.npmrc ] && mv ~/.npmrc ~/.npmrc.backup.$(date +%Y%m%d_%H%M%S)
npm config set @shopify:registry https://npm.shopify.io/node/
npm config set @shopify-internal:registry https://npm.shopify.io/node/
npm config set @shopify-playground:registry https://npm.shopify.io/node/

# Test npm auth from dev directory
cd ~/src/github.com/Shopify/world
npm whoami --registry=https://npm.shopify.io/node/
```

**Step 6: Clone Python MCPs locally** (Santa blocks uvx)
```bash
cd ~/Documents
for mcp in gworkspace-mcp data-portal-mcp vault-set-mcp; do
  git clone https://github.com/Shopify/$mcp.git
  cd $mcp
  python3.11 -m venv .venv && source .venv/bin/activate && pip install -e .
  cd ~/Documents
done
```

**Step 7: Check entry points before creating wrappers**
```bash
cat ~/Documents/[mcp-name]/pyproject.toml | grep -A3 "scripts"
# data-portal-mcp: data_portal.mcp:main
# gworkspace-mcp: gworkspace_mcp:main
# vault-set-mcp: vault_set_mcp:main
```

**Step 8: Configure ~/.cursor/mcp.json**
Use wrapper-based config for Python MCPs. See `mcp-templates.md` for all JSON templates.

**Step 9: Verify**
```bash
echo "Node.js:" && node --version
echo "Python 3.11:" && python3.11 --version
echo "gcloud:" && gcloud --version | head -1
echo "GitHub:" && gh auth status 2>&1 | head -1
echo "dev:" && dev --version | head -1
```

**MCP runtime requirements:**

| Server | Needs Node? | Needs Python 3.11? | Needs gcloud? |
|--------|-------------|-------------------|---------------|
| shopify-dev-mcp | ✅ | ❌ | ❌ |
| slack-mcp | ✅ | ❌ | ❌ |
| gworkspace-mcp | ❌ | ✅ | ⚠️ auth only |
| data-portal-mcp | ❌ | ✅ | ✅ |
| vault-set-search | ❌ | ✅ | ✅ |
| puppeteer-browser | ✅ | ❌ | ❌ |
| SE-internal MCPs | devx | ❌ | ❌ |

---

## Don't-Do List (Common Bad Advice)

1. **Personal Gmail for Shopify tools** — always use @shopify.com. If permissions fail, escalate to IT.
2. **Manual pkgs.shopify.io config** — let dev daemon handle it
3. **Manual npm.shopify.io tokens** — use OIDC migration
4. **Follow Verdant bot advice blindly** — frequently wrong (reinstall Nix, add "Bearer " prefix, brew install uv)
5. **Mix NPM_TOKEN with OIDC** — set `NPM_TOKEN: ''` (empty string) to force OIDC
6. **Edit .npmrc manually** — use npm config commands
7. **Hardcode tokens in shell configs** — security risk
8. **Reinstall Nix when troubleshooting** — almost never right, can break entire dev environment
9. **Install unapproved software** — Determinate Nix not approved in Kepler; escalate to IT
10. **Kill processes without checking** — `ps aux | grep mcp` first, then confirm before pkill

---

## Escalation

| Issue | Channel |
|-------|---------|
| pkgs.shopify.io 400/token corruption | `#help-it` |
| npm.shopify.io OIDC setup | `#help-eng-infrastructure` |
| revenue-mcp / shopify-mcp-bridge | `#help-revenue-funnel` |
| gworkspace-mcp | `#gworkspace-mcp` |
| Nix installation system conflicts | `#help-it` → laptop reset |
| General MCP issues | `#model-context-protocol` |
| dev environment | `#dev-environment-setup` |
