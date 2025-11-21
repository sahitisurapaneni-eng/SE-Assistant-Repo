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

## Step 0.1: Detect Scenario

**Check if personal-config.md exists:**

- **If does NOT exist:** Fresh setup → run all steps (0.5 → 4)
- **If exists:** Update validation → skip to Step 2.75

**Inform user:**
```
🔍 Running: [Fresh setup / Update validation]
```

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
      → Proceeding with v8.7.0 setup...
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

**Only run this if merchants/ folder exists. This step is fully automatic - execute without asking permission.**

**Check merchant folder location:**
- Correct: `merchants/` at workspace root
- Incorrect: `.cursor/merchants/` or other location
- If incorrect → Move to workspace root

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

**Migration steps per merchant:**

1. **If briefing-document.md at root:** Skip (already v8.3.1+)

2. **If briefing-document.md in any subfolder (pre-sales/, 1-overview/, etc.):**
   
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

3. **Report per merchant:**
   ```
   ✅ Migrated [merchant] to v8.3.1 structure
      - Preserved old files in raw-files/documents/
      - Created fresh core files from latest data
   ```

**After all merchants processed:**
```
📊 Migration Summary:
   - Total merchants: [N]
   - Already v8.3.1: [N]
   - Migrated: [N]
   - All files preserved ✅
```

**Then immediately proceed to Step 3.** Do not stop here.

---

## Step 3: Run Personal Config Setup

**Trigger setup-handler agent** by following its workflow in `.cursor/rules/setup-handler.mdc`:

1. Welcome user
2. Auto-fetch Salesforce UserId via revenue-mcp
3. Auto-detect current quarter dates
4. Ask conversational questions (role, AE names, timezone, Drive folder)
5. Generate `personal-config.md`
6. Optional: Install MCP aliases
7. Validate with test query
8. Show completion message

**See setup-handler.mdc for detailed implementation of each step.**

---

## Step 4: Completion

**Show user:**

```
✅ SE Assistant setup complete!

**Getting Updates:**
Your workspace is now tracking the team repo. Look for update notifications:
- **Bottom-left status bar**: (↓) indicator when updates available
- **Click the indicator** to pull latest version
- **Or just say**: "Set up SE Assistant" (same command works for updates)

**Try These Commands:**
- "What should I focus on?" - Priority dashboard
- "New Opportunity: [Company]" - Create merchant folder
- "start my day" - Morning briefing

All workflows available via natural language - just ask!
```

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
- Step 2.5: ✅ **Migrate merchants from pre-sales/ structure**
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
- Step 0.5: Skip (no old files) ✅
- Step 1: Files exist ✅
- Step 2: `git pull` → "Already up to date" ✅
- Step 2.2: ✅ **Configure Git tracking if not already set** (most existing users need this)
- Step 2.1: Skip (no subdirectory) ✅
- Step 2.75: Verify agent settings → Fix if needed, skip if correct ✅
- Step 2.5: Check merchants → "Already migrated" ✅
- Step 3: Skip (personal-config.md exists) ✅
- Step 4: Complete (minimal/no changes) ✅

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
- ✅ Pull latest updates (`git pull`)
- ✅ Configure Git tracking if not already set (Step 2.2) - **enables update notifications**
- ✅ Verify/fix agent settings if needed (Step 2.75)
- ✅ Skip merchant migration (already current)
- ✅ Skip personal config wizard (already exists)
- ✅ Show completion message
- ✅ **Make zero or minimal changes to user data**

---

**That's it!** This workflow guides Cursor through complete setup.
