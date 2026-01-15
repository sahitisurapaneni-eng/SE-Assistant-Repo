# SE Assistant Setup Workflow

**For Cursor AI:** This document contains step-by-step instructions to set up SE Assistant for a user.

---

## 📦 Version Compatibility

**This workflow handles all SE Assistant versions:**

| Version | Architecture | Merchant Structure | Handled By |
|---------|-------------|-------------------|------------|
| v7.x and earlier | Monolithic (`se-assistant.mdc`) + Quick deployment | `pre-sales/`, `post-sales/` | Step 0.5 + Step 2.5 |
| v8.0 - v8.3.0 | Multi-agent (orchestrator, etc.) | `pre-sales/`, `post-sales/` | Step 2.5 |
| v8.3.1 - v8.7.0 | Multi-agent | Core files at root, `raw-files/` | Already current ✅ |
| v8.7.1+ (current) | Multi-agent | Core files at root, `raw-files/` | Already current ✅ |

**Migration is automatic and preserves all data.**

---

## 🤖 AUTOMATION DIRECTIVE

**CRITICAL:** This is an AUTOMATED workflow. Execute all steps WITHOUT asking for permission unless explicitly stated.

**DO NOT:**
- ❌ Ask "Should I proceed?"
- ❌ List steps and wait for approval
- ❌ Request confirmation for automated actions
- ❌ Present options and wait for user choice

**DO:**
- ✅ Execute steps immediately
- ✅ Inform user of actions AFTER completion
- ✅ Only pause for actual user preferences (AE names, timezone, etc. in Step 3)

**File installation, migration, and cleanup are 100% automatic. Only Step 3 (personal preferences) requires user input.**

---

## ⚠️ GitHub CLI Error Handling

**Common Issue:** TLS certificate verification errors when fetching workflow:
```
error connecting to api.github.com
tls: failed to verify certificate: x509: OSStatus - 26276
```

**Causes:**
- Corporate VPN or proxy interfering with SSL
- System certificate trust issues
- Temporary GitHub API connectivity issues

**Automatic Retry Strategy (for Cursor AI):**

When executing the GitHub CLI fetch command, implement automatic retries:

```bash
# Retry up to 3 times with exponential backoff
for i in 1 2 3; do
  echo "Attempt $i: Fetching setup workflow from GitHub..."
  
  WORKFLOW=$(gh api repos/shopify-playground/se-assistant/contents/workflows/core/setup-workflow.md \
    --jq '.content' 2>/dev/null | base64 -d)
  
  if [ $? -eq 0 ] && [ -n "$WORKFLOW" ]; then
    echo "✅ Successfully fetched workflow"
    break
  else
    echo "⚠️  Attempt $i failed. Retrying in ${i}s..."
    sleep $i
  fi
done

if [ -z "$WORKFLOW" ]; then
  echo "❌ Failed to fetch workflow after 3 attempts"
  # Fallback: Try reading local file if it exists
  if [ -f "workflows/core/setup-workflow.md" ]; then
    echo "✅ Using local workflow file instead"
    WORKFLOW=$(cat workflows/core/setup-workflow.md)
  else
    echo "Error: Cannot proceed without workflow file"
    exit 1
  fi
fi
```

**User-Facing Error Message (if all retries fail):**
```
⚠️  GitHub CLI connection issues detected

**Quick fixes:**
1. Check VPN/proxy: Temporarily disable if possible
2. Retry the command: Often succeeds on second attempt
3. Certificate issues: Run `gh auth logout && gh auth login`
4. Use local workflow: If files already exist, setup can use local copy

**Manual workaround:**
If issues persist, you can manually clone the repository:
  git clone https://github.com/shopify-playground/se-assistant.git [workspace]

Then run setup again - it will use the local files.
```

---

## Step 0.1: Detect Scenario

**Check if personal-config.md exists:**

- **If does NOT exist:** Fresh setup → run all steps (0.5 → 4)
- **If exists:** Update validation → run steps 1, 2, 2.2, 2.1, 2.75, 2.5, 4 (skip 0.5, skip 3)

**Inform user:**
```
🔍 Running: [Fresh setup / Update validation]
```

**Note:** Update validation ensures your installation is current without recreating existing configuration.

---

## Step 0.5: Auto-Cleanup Old Installations (Automatic)

**Run this silently before checking for current files:**

1. **Detect old architecture:**
   - Check if `.cursor/rules/se-assistant.mdc` exists (pre-v8.0 monolithic agent)
   - Check if `Quick/` folder exists (old deployment system)

2. **If old files detected, clean automatically:**
   ```bash
   # Remove old monolithic agent file
   rm -f .cursor/rules/se-assistant.mdc
   
   # Remove old Quick deployment system
   rm -rf Quick/
   
   # Note: Preserve merchants/, personal-config.md, and all user data
   ```

3. **Inform user (non-blocking):**
   ```
   🧹 Detected old SE Assistant installation (v7.x or earlier)
      ✅ Removed outdated agent files
      ✅ Preserved your merchant folders and config
      → Proceeding with setup...
   ```

**Then immediately continue to Step 1.** This cleanup is automatic and requires no user action.

---

## Step 1: Check Installation Status

**Check if these files exist:**
- `.cursor/rules/orchestrator.mdc`
- `.cursor/rules/account-manager.mdc`
- `.cursor/rules/se-coach.mdc`
- `.cursor/rules/solutions-architect.mdc`
- `.cursor/rules/editor-shoppy.mdc`
- `.cursor/rules/setup-handler.mdc`
- `templates/` directory
- `workflows/` directory

**If ALL files exist:** → Continue to Step 2 (Update Check)

**If ANY files missing:** → Continue to Step 2 (Install)

---

## Step 2: Install or Update Files

**CRITICAL:** `[workspace_directory]` = The current Cursor workspace path. Do NOT assume this is Desktop or any other specific location. Use the actual workspace root from Cursor's environment.

### ✅ GitHub Authentication (Preferred: HTTPS + browser OAuth)

**Goal:** Avoid “classic token” flows. Prefer GitHub HTTPS auth that opens a browser login.

**If `git clone` / `git pull` prompts for credentials or fails (e.g., error 128):**
```bash
# Install GitHub CLI (macOS)
brew install gh

# Authenticate via browser and configure Git credential helper
gh auth login
# Choose: GitHub.com → HTTPS → Login with browser
gh auth setup-git

# Verify
gh auth status
```

**Path A: Files don't exist (New User)**

Execute git clone:
```bash
cd [workspace_directory]
git clone https://github.com/shopify-playground/se-assistant.git .
```

**IMPORTANT:** The `.` at the end is critical - it clones files INTO the current directory, not a subdirectory.

**Path B: Files exist (Existing User)**

Execute git pull to get latest:
```bash
cd [workspace_directory]
git pull origin main
```

**After completion, immediately run Step 2.2 (Configure Git Tracking).** Do not stop here.

---

## Step 2.2: Configure Git Tracking (Automatic)

**Run this immediately after Step 2 to ensure Cursor update notifications work.**

**Purpose:** Configure local branch to track `origin/main` so Cursor shows (↓) indicator when updates are available.

1. **Verify Git repository initialized:**
   ```bash
   cd [workspace_directory]
   
   # If .git doesn't exist, initialize it
   if [ ! -d .git ]; then
     git init
     git remote add origin https://github.com/shopify-playground/se-assistant.git
     git fetch origin
     git checkout -b main origin/main
   fi
   ```

2. **Configure remote tracking:**
   ```bash
   # Ensure origin remote exists and points to correct URL
   git remote set-url origin https://github.com/shopify-playground/se-assistant.git 2>/dev/null || \
     git remote add origin https://github.com/shopify-playground/se-assistant.git
   
   # Fetch latest remote state
   git fetch origin
   
   # Ensure we're on main branch
   CURRENT_BRANCH=$(git branch --show-current)
   if [ "$CURRENT_BRANCH" != "main" ]; then
     git checkout main 2>/dev/null || git checkout -b main
   fi
   
   # Set up tracking relationship (the critical step)
   git branch --set-upstream-to=origin/main main
   ```

3. **Verify tracking is configured:**
   ```bash
   # This should show tracking info like: "main ... [origin/main]"
   git branch -vv | grep "^\* main"
   ```

4. **Inform user (only if tracking was just configured):**
   ```
   ✅ Configured Git tracking
      → Cursor will show (↓) indicator when updates available
      → Look in bottom-left status bar for update notifications
   ```

**If errors occur (rare - usually permission issues):**
```
⚠️  Git tracking setup encountered issues.

Manual fix:
  1. Open terminal
  2. cd [workspace path]
  3. git remote add origin https://github.com/shopify-playground/se-assistant.git
  4. git fetch origin
  5. git branch --set-upstream-to=origin/main main
  6. Restart Cursor

Then updates will appear in Cursor's bottom-left corner.
```

**Then immediately proceed to Step 2.1 (Auto-Fix Subdirectory).** Do not stop here.

---

## Step 2.1: Auto-Fix Subdirectory Installation (Automatic)

**If user cloned without the `.` they'll have `se-assistant/` subdirectory - fix it automatically:**

1. **Detect subdirectory installation:**
   - Check if `se-assistant/.cursor/rules/orchestrator.mdc` exists
   - Check if `.cursor/rules/orchestrator.mdc` does NOT exist at workspace root

2. **If detected, move files automatically:**
   ```bash
   # Move SE Assistant files from subdirectory to workspace root
   mv se-assistant/.cursor .
   mv se-assistant/templates .
   mv se-assistant/workflows .
   mv se-assistant/README.md .
   mv se-assistant/CHANGELOG.md .
   mv se-assistant/.gitignore .
   
   # Remove empty subdirectory
   rm -rf se-assistant/
   ```

3. **Inform user (non-blocking):**
   ```
   📦 Detected SE Assistant in subdirectory
      ✅ Moved files to workspace root
      ✅ Removed empty se-assistant/ folder
      → Proceeding with setup...
   ```

**Note:** If you prefer to keep files in se-assistant/, simply change your Cursor workspace: File → Open Folder → navigate to se-assistant/ → Open.

**Then immediately proceed to Step 2.75 (Verify Agent Settings).** Do not stop here.

---

## Step 2.75: Verify Agent Settings (Silent Check)

**Run automatically - only report if issues found.**

1. Check each agent YAML frontmatter (line 2):
   - `orchestrator.mdc`: should be `alwaysApply: true`
   - All others: should be `alwaysApply: false`

2. **If any incorrect:**
   - Fix with search_replace
   - Show: `⚙️ Fixed agent settings (restart Cursor to apply)`

3. **If all correct:** Proceed silently to Step 2.5

---

## Step 2.5: Migrate Merchant Folders (Automatic - Existing Users Only)

**Run this for existing users whenever you detect ANY merchant data, even if `merchants/` doesn’t exist yet. This step is fully automatic - execute without asking permission.**

### Step 2.5.0: Normalize Merchant Folder Location (v7 → v8+)

**Goal:** Ensure all merchant folders live under `merchants/` at workspace root before doing any per-merchant structure checks.

**Correct location:**
- `merchants/` at workspace root

**Common legacy locations (especially v7.x and earlier):**
- `.cursor/merchants/`
- `pre-sales/<merchant>/` and/or `post-sales/<merchant>/` at workspace root
- Merchant folders directly at workspace root (mixed alongside `templates/`, `workflows/`, etc.)

**Rules:**
- Never move non-merchant directories like: `.cursor/`, `templates/`, `workflows/`, `tmp/`, `.git/`, `node_modules/`
- Only move directories that look like merchant folders (e.g., contain `raw-files/` OR `briefing-document.md` OR `discovery-assessment.md` OR `technical-assessment.md` OR legacy `pre-sales/`/`post-sales/` structures)
- Be idempotent: if everything is already under `merchants/`, do nothing

#### Case A: `.cursor/merchants/` exists

**If `merchants/` does not exist yet:**
```bash
mv .cursor/merchants ./merchants
```

**If both `.cursor/merchants/` and `merchants/` exist:**
```bash
rsync -a .cursor/merchants/ merchants/
rm -rf .cursor/merchants
```

#### Case B: v7-style `pre-sales/` and/or `post-sales/` exists at workspace root

**Move per-merchant folders into `merchants/<merchant>/pre-sales` and `merchants/<merchant>/post-sales`:**
```bash
mkdir -p merchants

if [ -d "pre-sales" ]; then
  find "pre-sales" -mindepth 1 -maxdepth 1 -type d -print0 | while IFS= read -r -d '' d; do
    merchant="$(basename "$d")"
    mkdir -p "merchants/$merchant"
    mv "$d" "merchants/$merchant/pre-sales"
  done
  rmdir "pre-sales" 2>/dev/null || true
fi

if [ -d "post-sales" ]; then
  find "post-sales" -mindepth 1 -maxdepth 1 -type d -print0 | while IFS= read -r -d '' d; do
    merchant="$(basename "$d")"
    mkdir -p "merchants/$merchant"
    mv "$d" "merchants/$merchant/post-sales"
  done
  rmdir "post-sales" 2>/dev/null || true
fi
```

#### Case C: Merchant folders exist directly at workspace root

**If you see merchant-looking folders at workspace root (not already under `merchants/`), move them into `merchants/`:**
```bash
mkdir -p merchants

for d in */ ; do
  # Skip known non-merchant directories
  case "$d" in
    ".cursor/"|"merchants/"|"templates/"|"workflows/"|"tmp/"|".git/"|"node_modules/" ) continue ;;
  esac

  # Treat as merchant folder only if it contains known merchant markers
  if [ -d "${d}raw-files" ] || [ -f "${d}briefing-document.md" ] || [ -f "${d}discovery-assessment.md" ] || [ -f "${d}technical-assessment.md" ]; then
    merchant="${d%/}"
    mv "$merchant" "merchants/$merchant"
  fi
done
```

**Check merchant folder location:**
- Correct: `merchants/` at workspace root
- Legacy: `.cursor/merchants/`, `pre-sales/`, `post-sales/`, or merchant folders at workspace root
- If legacy found → Normalize into `merchants/` using Step 2.5.0, then continue

**For each merchant folder, check structure:**

**New structure (v8.3.1+) - CORRECT:**
```
merchants/[merchant]/
├── briefing-document.md          # At root
├── discovery-assessment.md       # At root
├── technical-assessment.md       # At root (if exists)
└── raw-files/
```

**Old structures - NEED MIGRATION:**

**Version 1: Named folders (v8.0-v8.3.0)**
```
merchants/[merchant]/
├── pre-sales/
│   ├── briefing-document.md
│   ├── discovery-assessment.md
│   └── technical-assessment.md
├── post-sales/  # If exists
└── raw-files/
```

**Version 2: Numbered folders (v8.x variants)**
```
merchants/[merchant]/
├── 1-overview/
│   └── briefing-document.md
├── 2-meeting-notes/
│   └── discovery-assessment.md
├── 3-research/
│   └── technical-assessment.md
└── raw-files/
```

**Migration steps - CHECK EACH MERCHANT INDIVIDUALLY:**

**CRITICAL:** Users may have a mix of old and new structures. Check every merchant folder separately.

**For each merchant in merchants/ directory:**

1. **Check structure type:**
   - If `briefing-document.md` exists at root → Already v8.3.1+ ✅
   - If `pre-sales/briefing-document.md` exists → Old structure (v8.0-v8.3.0)
   - If `1-overview/briefing-document.md` exists → Old structure (numbered folders)

2. **If already v8.3.1+ (briefing-document.md at root):**
   - **Action**: Skip migration (no changes needed)
   - **Report**:
     ```
     ✅ [merchant]: Already v8.3.1+ structure (no changes)
     ```

3. **If old structure detected (briefing-document.md in subfolder):**
   
   a) **Detect old structure and preserve files:**
   ```bash
   # Create archive directory
   mkdir -p raw-files/documents/
   
   # Find and move briefing-document.md (searches all subdirs)
   find . -maxdepth 2 -name "briefing-document.md" -not -path "./raw-files/*" \
     -exec mv {} raw-files/documents/briefing-document-old.md \;
   
   # Find and move discovery-assessment.md
   find . -maxdepth 2 -name "discovery-assessment.md" -not -path "./raw-files/*" \
     -exec mv {} raw-files/documents/discovery-assessment-old.md \;
   
   # Find and move technical-assessment.md (if exists)
   find . -maxdepth 2 -name "technical-assessment.md" -not -path "./raw-files/*" \
     -exec mv {} raw-files/documents/technical-assessment-old.md \; 2>/dev/null || true
   ```
   
   b) **Trigger Account Manager sync:**
   - Call account-manager to sync merchant context
   - This creates NEW files at root from latest MCP data
   - Files: briefing-document.md, discovery-assessment.md, technical-assessment.md (at root)
   
   c) **Archive old folder structures:**
   ```bash
   # Move any old folder structures to archives (if now empty)
   [ -d "pre-sales" ] && [ -z "$(ls -A pre-sales)" ] && mv pre-sales raw-files/pre-sales-archive/
   [ -d "post-sales" ] && mv post-sales raw-files/post-sales-archive/
   [ -d "1-overview" ] && [ -z "$(ls -A 1-overview)" ] && mv 1-overview raw-files/1-overview-archive/
   [ -d "2-meeting-notes" ] && [ -z "$(ls -A 2-meeting-notes)" ] && mv 2-meeting-notes raw-files/2-meeting-notes-archive/
   [ -d "3-research" ] && [ -z "$(ls -A 3-research)" ] && mv 3-research raw-files/3-research-archive/
   ```
   
   d) **Report per merchant:**
   ```
   ✅ [merchant]: Migrated to v8.3.1+ structure
      - Preserved old files in raw-files/documents/
      - Created fresh core files from latest data
   ```

**After all merchants processed, show summary:**
```
📊 Migration Summary:
   - Total merchants: [N]
   - Already v8.3.1+: [N] ✅
   - Migrated to v8.3.1+: [N]
   - All merchant data preserved ✅

[If any migrations occurred:]
   Note: Old files archived in raw-files/documents/
         Fresh core files generated from latest MCP data
```

**Then immediately proceed to Step 3.** Do not stop here.

---

## Step 3: Run Personal Config Setup

**This step is implemented by setup-handler.mdc agent (which is executing this workflow).**

**Control returns to setup-handler agent for interactive setup (Steps 1-9):**

1. **Welcome & Context** - Explain setup process and get user confirmation
2. **Auto-Fetch Salesforce ID** - Use revenue-mcp to get User ID automatically
3. **Auto-Detect Quarter Dates** - Calculate current quarter start/end dates
3.5. **Learn Email Style Profile** - Analyze sent emails for writing patterns (automated)
4. **Collect User Preferences** - Ask for role, AE names, timezone, Drive folder
4.5. **Work Hours & Calendar Rules** - Optional: Set work hours (9-5 default), lunch, meeting thresholds
5. **Generate personal-config.md** - Create user's configuration file with all collected data
6. **Optional MCP Aliases** - Install shell shortcuts for MCP troubleshooting
7. **Validate Setup** - Test revenue-mcp connection and Salesforce queries
8. **Optional Gumloop Setup** - Configure Salesforce write operations (SE Next Steps, Launch Case Notes)
   - Includes Salesforce field formatting preferences (template-based defaults)
9. **Setup Complete** - Show comprehensive summary with next steps

**All detailed implementation and user prompts are in `.cursor/rules/setup-handler.mdc`.**

After Step 3 (Steps 1-9) completes, control returns here for Step 4 (Completion).

---

## Step 4: Completion

**Detect orchestrator.mdc version (read line 4):**
```bash
DETECTED_VERSION=$(grep "^# Orchestrator v" .cursor/rules/orchestrator.mdc | sed 's/# Orchestrator v//')
```

**Completion messaging (avoid duplication):**

**Canonical user-facing completion message lives in** `.cursor/rules/setup-handler.mdc` → **Step 10: Setup Complete!**
- Includes: celebration banner, next-step options (bulk merchant creation prompt), suggested commands, and SE‑NTRAL reminder

**In Step 4 here, ONLY show (or append) this validation summary addendum:**

```
**Validation Summary:**
- Version: v[DETECTED_VERSION] ([latest/outdated - compare with origin/main]) ✅
- Git tracking: [Configured/Already configured] to origin/main ✅
- Agent settings: [Verified/Fixed] ✅
- Merchants: [N] folders, [Already v8.3.1+: X, Migrated: Y] ✅
- Personal config: [Exists/Created] ✅

**Changes Made:** 
[If update validation mode and no changes:]
   None - your installation was already up-to-date ✅

[If any changes made:]
   - [List specific changes: Git tracking configured, agents fixed, merchants migrated, etc.]
```

**Note:** This completion message should accurately reflect what was validated vs what was changed, preventing confusion about whether setup "did anything".

---

## 🧪 Testing Scenarios

**Scenario 1: Brand new user (no SE Assistant files)**
- Step 0.1: No personal-config.md → Fresh setup mode
- Step 0.5: Skip (no old files)
- Step 1: Files missing
- Step 2: `git clone` into workspace
- Step 2.2: ✅ **Configure Git tracking (enables update notifications)**
- Step 2.1: Skip (cloned to correct location)
- Step 2.75: Verify agent settings
- Step 2.5: Skip (no merchants folder)
- Step 3: Run full setup wizard (creates personal-config.md)
- Step 4: Complete ✅

**Scenario 2: User with v7.x (se-assistant.mdc + Quick/)**
- Step 0.1: No personal-config.md → Fresh setup mode
- Step 0.5: ✅ **Remove se-assistant.mdc and Quick/**
- Step 1: Files missing (after cleanup)
- Step 2: `git clone` new agent files
- Step 2.2: ✅ **Configure Git tracking**
- Step 2.1: Auto-fix if needed
- Step 2.75: Verify agent settings
- Step 2.5: ✅ **Normalize merchant folder location into `merchants/`, then migrate structure**
- Step 3: Run setup wizard (create personal-config.md)
- Step 4: Complete ✅

**Scenario 3: User with v8.0-v8.3.0 (pre-sales/ folders)**
- Step 0.1: Check personal-config.md → May or may not exist
- Step 0.5: Skip (no old monolithic files)
- Step 1: Files exist (agent files already there)
- Step 2: `git pull` for updates
- Step 2.2: ✅ **Configure Git tracking (critical for existing users)**
- Step 2.1: Skip (no subdirectory)
- Step 2.75: Verify agent settings
- Step 2.5: ✅ **Migrate merchants to v8.3.1+ structure**
- Step 3: Run wizard if no personal-config.md, skip if exists
- Step 4: Complete ✅

**Scenario 4: User with v8.3.1+ already (current version)**
- Step 0.1: personal-config.md exists → **Update validation mode** ✅
  - Routing: Run steps 1, 2, 2.2, 2.1, 2.75, 2.5, 4 (skip 0.5, skip 3)
- Step 1: Files exist ✅
- Step 2: `git pull` → "Already up to date" ✅
- Step 2.2: ✅ **Configure Git tracking if not already set** (most existing users need this)
- Step 2.1: Skip (no subdirectory) ✅
- Step 2.75: Verify agent settings → Fix if needed, report if correct ✅
- Step 2.5: Check each merchant → Report "Already v8.3.1+" for all ✅
- Step 3: Skip (personal-config.md exists) ✅
- Step 4: Complete with validation summary (shows what was checked) ✅

**Scenario 5: User cloned to se-assistant/ subdirectory**
- Step 0.1: Check personal-config.md status
- Step 0.5: Skip
- Step 1: Files missing at root (in subdirectory)
- Step 2: Already cloned
- Step 2.2: ✅ **Configure Git tracking**
- Step 2.1: ✅ **Auto-move files from se-assistant/ to workspace root**
- Step 2.75: Verify agent settings
- Step 2.5: Migrate if needed
- Step 3: Setup wizard if needed
- Step 4: Complete ✅

**Expected Result for Current Installations:**
Running setup on an already-configured instance should:
- ✅ Enter update validation mode (Step 0.1 detects personal-config.md)
- ✅ Run steps 1, 2, 2.2, 2.1, 2.75, 2.5, 4 (proper validation workflow)
- ✅ Pull latest updates (`git pull`)
- ✅ Configure Git tracking if not already set (Step 2.2) - **enables update notifications**
- ✅ Verify/fix agent settings if needed (Step 2.75)
- ✅ Check each merchant individually and report status (Step 2.5)
- ✅ Skip personal config wizard (already exists)
- ✅ Show comprehensive completion message with validation summary
- ✅ **Make zero or minimal changes to user data**
- ✅ **Clearly communicate what was validated vs what was changed**

---

**That's it!** This workflow guides Cursor through complete setup.
